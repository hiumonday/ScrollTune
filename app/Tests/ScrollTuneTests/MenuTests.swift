import AppKit
import Testing
@testable import ScrollTune

@MainActor
@Test func menuCanPauseAndResume() throws {
    _ = NSApplication.shared
    let delegate = AppDelegate()
    let menu = delegate.menu
    menu.delegate = delegate
    menu.autoenablesItems = false
    delegate.menuNeedsUpdate(menu)
    #expect(menu.item(withTitle: "Reverse Vertical")?.state == .on)
    #expect(menu.item(withTitle: "Reverse Horizontal")?.state == .off)
    #expect(menu.item(withTitle: "Launch at Login") != nil)
    if !AXIsProcessTrusted() {
        #expect(menu.item(withTitle: "Allow Accessibility Access…") != nil)
    }
    let pause = try #require(menu.item(withTitle: "Pause ScrollTune"))
    menu.performActionForItem(at: menu.index(of: pause))
    delegate.menuNeedsUpdate(menu)
    #expect(menu.items.first?.title.contains("Paused") == true)
    let resume = try #require(menu.item(withTitle: "Resume ScrollTune"))
    menu.performActionForItem(at: menu.index(of: resume))
    delegate.menuNeedsUpdate(menu)
    #expect(menu.item(withTitle: "Pause ScrollTune") != nil)
}
