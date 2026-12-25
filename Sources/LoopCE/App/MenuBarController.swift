//
//  MenuBarController.swift
//  LoopCE
//
//  NSStatusItem replacement for upstream's MenuBarExtra (macOS 13).
//

import Cocoa

class MenuBarController: NSObject {
    private var statusItem: NSStatusItem?

    func refresh() {
        if Defaults[.hideMenuBarIcon] {
            if let statusItem = statusItem {
                NSStatusBar.system.removeStatusItem(statusItem)
            }
            statusItem = nil
            return
        }

        guard statusItem == nil else { return }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = MenuBarController.icon()
        item.button?.toolTip = Bundle.main.appName

        let menu = NSMenu()
        let settings = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        settings.target = self
        menu.addItem(settings)
        let source = NSMenuItem(title: "LoopCE on GitHub", action: #selector(openSource), keyEquivalent: "")
        source.target = self
        menu.addItem(source)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit LoopCE", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu

        statusItem = item
    }

    private static func icon() -> NSImage {
        let image: NSImage
        if let path = Bundle.main.path(forResource: "menubarIconx2", ofType: "png"), let file = NSImage(contentsOfFile: path) {
            image = file
        } else {
            // Running the bare binary, without a bundle
            image = NSImage(size: NSSize(width: 16, height: 16), flipped: false) { rect in
                let ring = NSBezierPath(ovalIn: rect.insetBy(dx: 3, dy: 3))
                ring.lineWidth = 3
                ring.stroke()
                return true
            }
        }
        image.size = NSSize(width: 16, height: 16)
        image.isTemplate = true
        return image
    }

    @objc private func openSettings() {
        SettingsWindowController.shared.show()
    }

    @objc private func openSource() {
        NSWorkspace.shared.open(Links.source)
    }
}

enum Links {
    static let source = URL(string: "https://github.com/Thermoptic/LoopCE")!
    static let upstream = URL(string: "https://github.com/MrKai77/Loop")!
    static let rectangle = URL(string: "https://github.com/rxhanson/Rectangle")!
}

/// Needed for Cmd+W, Cmd+Q, copy and paste in the settings window, since there is no storyboard.
enum MainMenu {
    static func make() -> NSMenu {
        let main = NSMenu()

        let appMenu = NSMenu()
        appMenu.addItem(NSMenuItem(title: "Hide LoopCE", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h"))
        appMenu.addItem(.separator())
        appMenu.addItem(NSMenuItem(title: "Quit LoopCE", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        add(appMenu, to: main)

        let edit = NSMenu(title: "Edit")
        edit.addItem(NSMenuItem(title: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x"))
        edit.addItem(NSMenuItem(title: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c"))
        edit.addItem(NSMenuItem(title: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v"))
        edit.addItem(NSMenuItem(title: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a"))
        add(edit, to: main)

        let window = NSMenu(title: "Window")
        window.addItem(NSMenuItem(title: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"))
        window.addItem(NSMenuItem(title: "Minimize", action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m"))
        add(window, to: main)

        return main
    }

    private static func add(_ submenu: NSMenu, to menu: NSMenu) {
        let item = NSMenuItem()
        item.submenu = submenu
        menu.addItem(item)
    }
}
