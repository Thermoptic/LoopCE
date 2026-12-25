//
//  Snapshots.swift
//  LoopCE
//
//  `LoopCE --snapshot <folder>` checks the window math and draws every settings page to a PNG, then quits.
//  Used by the GitHub build, so that a broken layout shows up without a Catalina Mac at hand.
//

import SwiftUI

enum Snapshots {
    static func run(directory: String) {
        checkFrames()

        let folder = URL(fileURLWithPath: directory, isDirectory: true)
        let names = ["keybinds", "placements", "behavior", "appearance", "themes", "advanced", "about"]
        for (index, name) in names.enumerated() {
            draw(NSHostingView(rootView: SettingsView(tab: index)), size: NSSize(width: 800, height: 860), to: folder, name: name)
        }

        let radial = RadialMenuView(window: nil, startingAction: WindowAction(.topRightQuarter), isExample: true)
        draw(NSHostingView(rootView: radial), size: NSSize(width: 100, height: 100), to: folder, name: "radial")
        let theme = Defaults[.theme]
        for themed in Theme.allCases where themed != .standard {
            Defaults[.theme] = themed
            let menu = RadialMenuView(window: nil, startingAction: WindowAction(.topRightQuarter), isExample: true)
            let canvas = DuskRingView.canvasSize
            let name = "radial-\(themed.name.lowercased())"
            draw(NSHostingView(rootView: menu), size: NSSize(width: canvas, height: canvas), to: folder, name: name)
        }
        Defaults[.theme] = theme

        draw(PreviewContentView(), size: NSSize(width: 400, height: 300), to: folder, name: "preview")

        print("Snapshots finished")
        exit(0)
    }

    private static func checkFrames() {
        let bounds = CGRect(x: 0, y: 0, width: 1200, height: 900)
        let expected: [(WindowDirection, CGRect)] = [
            (.maximize, bounds),
            (.leftHalf, CGRect(x: 0, y: 0, width: 600, height: 900)),
            (.bottomRightQuarter, CGRect(x: 600, y: 450, width: 600, height: 450)),
            (.rightThird, CGRect(x: 800, y: 0, width: 400, height: 900))
        ]
        for (direction, frame) in expected {
            let result = WindowAction(direction).getFrame(window: nil, bounds: bounds, disablePadding: true)
            guard result.approximatelyEqual(to: frame, tolerance: 0.5) else {
                print("FAILED: \(direction) gave \(result), expected \(frame)")
                exit(1)
            }
        }

        // Exact placements must not be changed by padding, and stay on the screen
        let hadPadding = Defaults[.enablePadding]
        Defaults[.enablePadding] = true
        defer { Defaults[.enablePadding] = hadPadding }
        let area = CGRect(x: 100, y: 25, width: 1200, height: 900)
        let exact = WindowAction.placement(name: "Test", frame: CGRect(x: 40, y: 60, width: 801, height: 603))
        let offScreen = WindowAction.placement(name: "Test", frame: CGRect(x: 1000, y: 60, width: 800, height: 600))
        guard
            exact.getFrame(window: nil, bounds: area) == CGRect(x: 140, y: 85, width: 801, height: 603),
            offScreen.getFrame(window: nil, bounds: area) == CGRect(x: 500, y: 85, width: 800, height: 600)
        else {
            print("FAILED: exact placements are off")
            exit(1)
        }

        // Reserved strips: windows move or shrink out of them, and free edges are left alone
        let free = CGRect(x: 0, y: 25, width: 1200, height: 900)
        let strips = ReservedArea(top: 100, bottom: 0, left: 50, right: 0)
        let kept: [(CGRect, CGRect)] = [
            (free, CGRect(x: 50, y: 125, width: 1150, height: 800)),
            (CGRect(x: 10, y: 30, width: 400, height: 300), CGRect(x: 50, y: 125, width: 400, height: 300)),
            (CGRect(x: 900, y: 700, width: 600, height: 400), CGRect(x: 900, y: 700, width: 600, height: 400))
        ]
        for (window, frame) in kept {
            let result = strips.frame(keepingOut: window, of: free)
            guard result == frame else {
                print("FAILED: reserved area moved \(window) to \(result), expected \(frame)")
                exit(1)
            }
        }
        let below = ReservedArea(top: 0, bottom: 80, left: 0, right: 40)
        guard below.frame(keepingOut: free, of: free) == CGRect(x: 0, y: 25, width: 1160, height: 820) else {
            print("FAILED: reserved area at the bottom and right is off")
            exit(1)
        }

        // Free space: the largest rectangle beside the other windows
        let screen = CGRect(x: 0, y: 0, width: 1200, height: 900)
        let leftWindow = CGRect(x: 0, y: 0, width: 500, height: 900)
        let topRight = CGRect(x: 500, y: 0, width: 700, height: 300)
        guard
            FreeSpace.largest(in: screen, avoiding: []) == screen,
            FreeSpace.largest(in: screen, avoiding: [screen]) == screen,
            FreeSpace.largest(in: screen, avoiding: [leftWindow, topRight])
            == CGRect(x: 500, y: 300, width: 700, height: 600),
            FreeSpace.largest(in: screen, avoiding: [leftWindow, CGRect(x: 500, y: 0, width: 700, height: 900)]) == nil
        else {
            print("FAILED: free space is off")
            exit(1)
        }

        // Settings must survive being saved and read back
        let keybinds = Defaults[.keybinds]
        guard
            let data = try? JSONEncoder().encode([keybinds]),
            let decoded = try? JSONDecoder().decode([[WindowAction]].self, from: data),
            decoded.first == keybinds
        else {
            print("FAILED: keybinds can't be saved")
            exit(1)
        }
    }

    private static func draw(_ view: NSView, size: NSSize, to folder: URL, name: String) {
        let window = NSWindow(
            contentRect: NSRect(origin: NSPoint(x: 50, y: 50), size: size),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = view
        window.orderFrontRegardless()
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 1))

        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
            print("FAILED: couldn't draw \(name)")
            exit(1)
        }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let file = folder.appendingPathComponent(name + ".png")
        do {
            try bitmap.representation(using: .png, properties: [:])?.write(to: file)
        } catch {
            print("FAILED: \(error.localizedDescription)")
            exit(1)
        }
        window.close()
    }
}
