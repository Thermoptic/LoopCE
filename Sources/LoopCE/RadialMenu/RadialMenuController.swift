//
//  RadialMenuController.swift
//  Loop
//
//  Created by Kai Azim on 2023-01-23.
//

import SwiftUI

class RadialMenuController {
    private var panel: NSPanel?

    func open(position: CGPoint, frontmostWindow: Window?) {
        if let panel = panel {
            panel.orderFrontRegardless()
            return
        }

        let size = RadialMenuView.canvasSize
        let panel = NSPanel(
            contentRect: NSRect(x: position.x - size / 2, y: position.y - size / 2, width: size, height: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.backgroundColor = .clear
        panel.level = .screenSaver
        panel.contentView = NSHostingView(rootView: RadialMenuView(window: frontmostWindow))
        panel.alphaValue = 0
        panel.orderFrontRegardless()

        self.panel = panel

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.15
            panel.animator().alphaValue = 1
        }
    }

    func close() {
        guard let panel = panel else { return }
        self.panel = nil

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.15
            panel.animator().alphaValue = 0
        }, completionHandler: {
            panel.close()
        })
    }
}
