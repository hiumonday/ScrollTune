import AppKit
@preconcurrency import ApplicationServices
import ScrollCore
import ServiceManagement

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let defaults = UserDefaults.standard
    let menu = NSMenu()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var worker: TapWorker?
    private var retry: Task<Void, Never>?
    private var permissionCheck: Task<Void, Never>?
    private var revision = 0
    private var paused = false
    private var config = ScrollConfig()

    private enum Status: String {
        case permission = "Accessibility access needed"
        case paused = "Paused"
        case off = "Both directions off"
        case starting = "Connecting…"
        case running = "Active"
        case recovering = "Reconnecting…"
        case failed = "Unable to connect"
    }

    private var status: Status = .starting {
        didSet { refreshStatus() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        defaults.register(defaults: ["vertical": true, "horizontal": false])
        config = ScrollConfig(vertical: defaults.bool(forKey: "vertical"),
                              horizontal: defaults.bool(forKey: "horizontal"))
        menu.delegate = self
        menu.autoenablesItems = false
        menuNeedsUpdate(menu)
        item.menu = menu
        refreshStatus()
        let center = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didWakeNotification, NSWorkspace.sessionDidBecomeActiveNotification] {
            center.addObserver(self, selector: #selector(wake), name: name, object: nil)
        }
        TapWorker.start { [weak self] worker in
            self?.worker = worker
            self?.sync()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        retry?.cancel()
        permissionCheck?.cancel()
        worker?.stop()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        item.button?.performClick(nil)
        return true
    }

    @objc private func wake() { sync() }

    // Each configuration change supersedes earlier callbacks and scheduled retries.
    private func sync(attempt: Int = 0) {
        revision += 1
        let current = revision
        retry?.cancel()
        retry = nil
        let trusted = AXIsProcessTrusted()
        if trusted { permissionCheck?.cancel() }
        if paused || !config.enabled || !trusted {
            status = paused ? .paused : (!config.enabled ? .off : .permission)
            worker?.update(nil) { _ in }
            return
        }
        guard let worker else { return }
        if status != .running { status = attempt == 0 ? .starting : .recovering }
        worker.update(config) { [weak self] connected in
            guard let self, current == self.revision else { return }
            if connected {
                self.status = .running
            } else {
                self.recover(attempt: self.status == .running ? 0 : attempt)
            }
        }
    }

    private func recover(attempt: Int) {
        let delays = [0, 250, 1000, 3000]
        guard attempt < delays.count else {
            status = .failed
            return
        }
        status = .recovering
        retry?.cancel()
        retry = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(delays[attempt]))
            guard !Task.isCancelled else { return }
            self?.sync(attempt: attempt + 1)
        }
    }

    private func refreshStatus() {
        let symbol = switch status {
        case .running: "computermouse.fill"
        case .permission, .failed: "exclamationmark.circle"
        case .paused: "pause.circle"
        default: "computermouse"
        }
        let description = "ScrollTune · \(status.rawValue)"
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: description)
        item.button?.toolTip = description
        menu.items.first?.title = description
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        if status != .failed || !AXIsProcessTrusted() { sync() }
        menu.removeAllItems()
        add("ScrollTune · \(status.rawValue)").isEnabled = false
        if !AXIsProcessTrusted() {
            add("Allow Accessibility Access…", #selector(grantAccess))
        } else if status == .failed {
            add("Retry Connection", #selector(wake))
        }
        menu.addItem(.separator())
        add("Reverse Vertical", #selector(vertical)).state = config.vertical ? .on : .off
        add("Reverse Horizontal", #selector(horizontal)).state = config.horizontal ? .on : .off
        menu.addItem(.separator())
        add(paused ? "Resume ScrollTune" : "Pause ScrollTune", #selector(pause))
        let login = SMAppService.mainApp.status
        if login == .requiresApproval {
            add("Approve Launch at Login…", #selector(loginSettings))
        }
        add("Launch at Login", #selector(toggleLogin)).state =
            login == .requiresApproval ? .mixed : (login == .enabled ? .on : .off)
        menu.addItem(.separator())
        add("Quit ScrollTune", #selector(quit)).keyEquivalent = "q"
    }

    @discardableResult
    private func add(_ title: String, _ action: Selector? = nil) -> NSMenuItem {
        let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
        entry.target = self
        menu.addItem(entry)
        return entry
    }

    @objc private func vertical() {
        config.vertical.toggle()
        defaults.set(config.vertical, forKey: "vertical")
        sync()
    }

    @objc private func horizontal() {
        config.horizontal.toggle()
        defaults.set(config.horizontal, forKey: "horizontal")
        sync()
    }

    @objc private func pause() {
        paused.toggle()
        sync()
    }

    @objc private func grantAccess() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        if AXIsProcessTrustedWithOptions(options as CFDictionary) {
            sync()
            return
        }
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
        permissionCheck?.cancel()
        permissionCheck = Task { [weak self] in
            for _ in 0..<60 {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                if AXIsProcessTrusted() {
                    self?.sync()
                    return
                }
            }
        }
    }

    @objc private func loginSettings() { SMAppService.openSystemSettingsLoginItems() }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled || service.status == .requiresApproval {
                try service.unregister()
            } else {
                try service.register()
                if service.status == .requiresApproval { loginSettings() }
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
