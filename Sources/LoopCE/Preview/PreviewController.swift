//
//  PreviewController.swift
//  Loop
//
//  Created by Kai Azim on 2023-01-24.
//

import Cocoa

class PreviewController {
    private var panel: NSPanel?
    private var screen: NSScreen?
    private var window: Window?

    init() {
        Notification.Name.updateUIDirection.onReceive { [weak self] notification in
            if let action = notification.userInfo?["action"] as? WindowAction {
                self?.setAction(to: action)
            }
        }
    }

    func open(screen: NSScreen, window: Window? = nil) {
        if let panel = panel {
            panel.orderFrontRegardless()
            return
        }

        let panel = NSPanel(
            contentRect: NSRect(origin: screen.visibleFrame.center, size: CGSize(width: 1, height: 1)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.alphaValue = 0
        panel.isOpaque = false
        panel.hasShadow = false
        panel.backgroundColor = .clear
        // This ensures that this is below the radial menu
        panel.level = NSWindow.Level(NSWindow.Level.screenSaver.rawValue - 1)
        panel.contentView = PreviewContentView()
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.ignoresMouseEvents = true
        panel.orderFrontRegardless()

        self.panel = panel
        self.screen = screen
        self.window = window
    }

    func close() {
        guard let panel = panel else { return }
        self.panel = nil

        NSAnimationContext.runAnimationGroup({ _ in
            panel.animator().alphaValue = 0
        }, completionHandler: {
            panel.close()
        })
    }

    func setScreen(to newScreen: NSScreen) {
        guard
            panel != nil, // Ensures that the preview window is open
            screen != newScreen
        else {
            return
        }

        close()
        open(screen: newScreen, window: window)
    }

    private func setAction(to action: WindowAction) {
        guard
            let panel = panel,
            let screen = screen,
            !action.direction.willChangeScreen,
            action.direction != .cycle
        else {
            return
        }

        let targetWindowFrame = action.getFrame(
            window: window,
            bounds: screen.safeScreenFrame,
            screen: screen,
            isPreview: true
        )
        .flipY(maxY: NSScreen.screens[0].frame.maxY)

        let alpha: CGFloat = targetWindowFrame.size.area == 0 ? 0 : 1

        if let timing = Defaults[.animationConfiguration].previewTimingFunction {
            NSAnimationContext.runAnimationGroup { context in
                context.timingFunction = timing
                panel.animator().setFrame(targetWindowFrame, display: true)
                panel.animator().alphaValue = alpha
            }
        } else {
            panel.setFrame(targetWindowFrame, display: true)
            panel.alphaValue = alpha
        }
    }
}
