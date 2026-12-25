//
//  AppDelegate.swift
//  LoopCE
//
//  Based on Loop's AppDelegate by Kai Azim.
//

import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    static let loopManager = LoopManager()
    static let windowDragManager = WindowDragManager()

    private let menuBarController = MenuBarController()
    private let reservedAreaKeeper = ReservedAreaKeeper()
    private var accessibilityTimer: Timer?

    func applicationDidFinishLaunching(_: Notification) {
        if let index = CommandLine.arguments.firstIndex(of: "--snapshot"), index + 1 < CommandLine.arguments.count {
            Snapshots.run(directory: CommandLine.arguments[index + 1])
            return
        }

        NSApp.setActivationPolicy(Defaults[.showDockIcon] ? .regular : .accessory)
        NSApp.mainMenu = MainMenu.make()
        menuBarController.refresh()
        LoginItem.refreshPath()

        Notification.Name.settingChanged.onReceive { [weak self] notification in
            guard let name = notification.object as? String else { return }
            if name == Defaults.Keys.hideMenuBarIcon.name {
                self?.menuBarController.refresh()
            } else if name == Defaults.Keys.showDockIcon.name {
                NSApp.setActivationPolicy(Defaults[.showDockIcon] ? .regular : .accessory)
                // Changing the policy sends the app to the back, so bring the settings window forward again
                DispatchQueue.main.async { SettingsWindowController.shared.show() }
            }
        }

        if !LoginItem.wasLaunchedAtLogin {
            SettingsWindowController.shared.show()
        }

        startWhenTrusted()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        SettingsWindowController.shared.show()
        return true
    }

    /// Event taps and global monitors created before the Accessibility permission is granted stay dead,
    /// so wait for the permission instead of asking the user to restart the app.
    private func startWhenTrusted() {
        if AccessibilityManager.getStatus() {
            startManagers()
            return
        }

        AccessibilityManager.requestAccess()

        accessibilityTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            guard AccessibilityManager.getStatus() else { return }
            timer.invalidate()
            self?.accessibilityTimer = nil
            self?.startManagers()
        }
    }

    private func startManagers() {
        AppDelegate.loopManager.start()
        AppDelegate.windowDragManager.addObservers()
        reservedAreaKeeper.start()
        AccessibilityManager.shared.refresh()
        print("LoopCE is ready")
    }
}
