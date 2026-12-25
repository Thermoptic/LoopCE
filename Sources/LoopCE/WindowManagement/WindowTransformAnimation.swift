//
//  WindowTransformAnimation.swift
//  Loop
//
//  Created by Kai Azim on 2023-09-02.
//  Changed for LoopCE: runs on the main thread, one animation per window.
//

import Cocoa

// Animate a window's resize!
class WindowTransformAnimation: NSAnimation {
    private let targetFrame: CGRect
    private let originalFrame: CGRect
    private let window: Window
    private let bounds: CGRect
    private let completionHandler: () -> ()

    private var lastWindowFrame: CGRect

    /// Keeps running animations alive, and lets a new one replace the old one for the same window.
    private static var running: [CGWindowID: WindowTransformAnimation] = [:]

    init(_ newRect: CGRect, window: Window, bounds: CGRect, completionHandler: @escaping () -> ()) {
        let currentFrame = window.frame
        self.targetFrame = newRect
        self.originalFrame = currentFrame
        self.lastWindowFrame = currentFrame
        self.window = window
        self.bounds = bounds
        self.completionHandler = completionHandler
        super.init(duration: 0.3, animationCurve: .easeOut)
        frameRate = 60.0
        animationBlockingMode = .nonblocking
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func run() {
        WindowTransformAnimation.running[window.cgWindowID]?.stop()
        WindowTransformAnimation.running[window.cgWindowID] = self
        start()
    }

    override var currentProgress: NSAnimation.Progress {
        didSet {
            let value = CGFloat(1.0 - pow(1.0 - Double(currentValue), 3))

            var newFrame = CGRect(
                x: originalFrame.origin.x + value * (targetFrame.origin.x - originalFrame.origin.x),
                y: originalFrame.origin.y + value * (targetFrame.origin.y - originalFrame.origin.y),
                width: originalFrame.size.width + value * (targetFrame.size.width - originalFrame.size.width),
                height: originalFrame.size.height + value * (targetFrame.size.height - originalFrame.size.height)
            )

            // Keep the window inside the bounds
            if bounds != .zero {
                let xDiff = lastWindowFrame.width - newFrame.width
                if newFrame.maxX + xDiff > lastWindowFrame.maxX || currentValue >= 0.5,
                   newFrame.maxX + xDiff > bounds.maxX {
                    newFrame.origin.x = bounds.maxX - lastWindowFrame.width
                }

                let yDiff = lastWindowFrame.height - newFrame.height
                if newFrame.maxY + yDiff > lastWindowFrame.maxY || currentValue >= 0.5,
                   newFrame.maxY + yDiff > bounds.maxY {
                    newFrame.origin.y = bounds.maxY - lastWindowFrame.height
                }
            }

            window.position = newFrame.origin
            window.size = newFrame.size
            lastWindowFrame = window.frame

            if currentProgress >= 1.0 {
                if WindowTransformAnimation.running[window.cgWindowID] === self {
                    // Released later, since this is still running inside the animation
                    let id = window.cgWindowID
                    DispatchQueue.main.async { [self] in
                        if WindowTransformAnimation.running[id] === self {
                            WindowTransformAnimation.running[id] = nil
                        }
                    }
                }
                completionHandler()
            }
        }
    }
}
