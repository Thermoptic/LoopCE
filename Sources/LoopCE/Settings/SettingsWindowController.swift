//
//  SettingsWindowController.swift
//  LoopCE
//

import SwiftUI

class SettingsWindowController: NSObject, NSWindowDelegate {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    func show() {
        AccessibilityManager.shared.refresh()

        if window == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 800, height: 660),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = "LoopCE Settings"
            window.titlebarAppearsTransparent = true
            window.backgroundColor = Palette.window
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: SettingsView())
            window.contentMinSize = NSSize(width: 760, height: 480)
            window.delegate = self
            window.center()
            self.window = window
        }

        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func windowDidBecomeKey(_: Notification) {
        AccessibilityManager.shared.refresh()
    }

    func windowDidResignKey(_: Notification) {
        KeyRecorder.shared.cancel()
    }

    func windowWillClose(_: Notification) {
        KeyRecorder.shared.cancel()
    }
}
