import CoreGraphics
import Foundation
import ScrollCore

// Only the immutable run-loop handle crosses threads. All mutable state,
// including the unmanaged callback context, belongs to the tap thread.
final class TapWorker: @unchecked Sendable {
    private let loop = CFRunLoopGetCurrent()!
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var config = ScrollConfig()
    private var report: (@MainActor @Sendable (Bool) -> Void)?

    private init() {}

    static func start(_ ready: @escaping @MainActor @Sendable (TapWorker) -> Void) {
        let thread = Thread {
            let worker = TapWorker()
            // Keep the loop asleep but available while paused or awaiting access.
            let port = Port()
            RunLoop.current.add(port, forMode: .default)
            DispatchQueue.main.async { ready(worker) }
            CFRunLoopRun()
            worker.detach()
            port.invalidate()
        }
        thread.name = "ScrollTune.EventTap"
        thread.qualityOfService = .userInteractive
        thread.start()
    }

    func update(_ config: ScrollConfig?, report: @escaping @MainActor @Sendable (Bool) -> Void) {
        enqueue {
            self.report = nil
            guard let config, config.enabled else {
                self.detach()
                return
            }
            self.config = config
            self.report = report
            let active = self.ensureTap()
            DispatchQueue.main.async { report(active) }
        }
    }

    func stop() {
        enqueue { CFRunLoopStop(self.loop) }
    }

    private func enqueue(_ body: @escaping @Sendable () -> Void) {
        CFRunLoopPerformBlock(loop, CFRunLoopMode.defaultMode.rawValue, body)
        CFRunLoopWakeUp(loop)
    }

    private func ensureTap() -> Bool {
        if let tap, CFMachPortIsValid(tap) {
            if !CGEvent.tapIsEnabled(tap: tap) {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            if CGEvent.tapIsEnabled(tap: tap) { return true }
        }
        detach()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .tailAppendEventTap, options: .defaultTap,
            eventsOfInterest: CGEventMask(1) << CGEventType.scrollWheel.rawValue,
            callback: { _, type, event, context in
                if let context {
                    let owner = Unmanaged<TapWorker>.fromOpaque(context).takeUnretainedValue()
                    switch type {
                    case .scrollWheel:
                        ScrollEngine.apply(owner.config, to: event)
                    case .tapDisabledByTimeout, .tapDisabledByUserInput:
                        // Let the callback return before attempting to rebuild the tap.
                        if let report = owner.report {
                            DispatchQueue.main.async { report(false) }
                        }
                    default: break
                    }
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        guard let source = CFMachPortCreateRunLoopSource(nil, tap, 0) else {
            CFMachPortInvalidate(tap)
            return false
        }
        self.tap = tap
        self.source = source
        CFRunLoopAddSource(loop, source, .defaultMode)
        CGEvent.tapEnable(tap: tap, enable: true)
        guard CGEvent.tapIsEnabled(tap: tap) else {
            detach()
            return false
        }
        return true
    }

    private func detach() {
        if let source { CFRunLoopRemoveSource(loop, source, .defaultMode) }
        if let tap { CFMachPortInvalidate(tap) }
        source = nil
        tap = nil
    }
}
