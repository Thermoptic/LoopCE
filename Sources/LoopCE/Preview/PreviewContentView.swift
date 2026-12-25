//
//  PreviewContentView.swift
//  LoopCE
//
//  AppKit version of upstream's SwiftUI PreviewView: a blurred, rounded panel with a gradient border.
//  AppKit's own maskImage is the supported way to round a behind-window blur on Catalina.
//

import Cocoa

class PreviewContentView: NSView {
    private let effectView = NSVisualEffectView()
    private let borderView = NSView()
    private let gradientLayer = CAGradientLayer()
    private let borderMask = CAShapeLayer()

    init() {
        super.init(frame: .zero)
        wantsLayer = true

        effectView.material = .hudWindow
        effectView.blendingMode = .behindWindow
        effectView.state = .active
        effectView.maskImage = PreviewContentView.roundedMask(radius: Defaults[.previewCornerRadius])
        addSubview(effectView)

        gradientLayer.colors = [LoopAccent.primary.cgColor, LoopAccent.secondary.cgColor]
        // Layer coordinates start at the bottom, so this runs from the top left to the bottom right
        gradientLayer.startPoint = CGPoint(x: 0, y: 1)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0)
        borderMask.fillColor = nil
        borderMask.strokeColor = NSColor.black.cgColor
        gradientLayer.mask = borderMask
        borderView.wantsLayer = true
        borderView.layer?.addSublayer(gradientLayer)
        addSubview(borderView)

        if Defaults[.theme] == .dusk {
            // A faint wash of plum over the blur, and a glow around the border
            effectView.wantsLayer = true
            let wash = NSView()
            wash.wantsLayer = true
            wash.layer?.backgroundColor = NSColor(srgbRed: 0.47, green: 0.20, blue: 0.30, alpha: 0.22).cgColor
            wash.layer?.cornerRadius = Defaults[.previewCornerRadius]
            wash.autoresizingMask = [.width, .height]
            wash.frame = effectView.bounds
            effectView.addSubview(wash)

            // Set on the view, since AppKit overwrites a shadow set on its layer
            let glow = NSShadow()
            glow.shadowColor = DuskColors.previewBlue.withAlphaComponent(0.9)
            glow.shadowBlurRadius = 10
            glow.shadowOffset = .zero
            borderView.shadow = glow
        }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        updateFrames()
    }

    private func updateFrames() {
        let lineWidth = Defaults[.previewBorderThickness]
        let inset = Defaults[.previewPadding] + lineWidth / 2

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }

        guard bounds.width > inset * 2 + 1, bounds.height > inset * 2 + 1 else {
            effectView.isHidden = true
            borderView.isHidden = true
            return
        }
        effectView.isHidden = false
        borderView.isHidden = lineWidth <= 0

        let content = bounds.insetBy(dx: inset, dy: inset)
        effectView.frame = content
        borderView.frame = bounds
        gradientLayer.frame = borderView.bounds
        borderMask.frame = borderView.bounds

        // A CGPath asserts if the corners are larger than the rectangle
        let radius = min(Defaults[.previewCornerRadius], content.width / 2, content.height / 2)
        borderMask.path = CGPath(roundedRect: content, cornerWidth: radius, cornerHeight: radius, transform: nil)
        borderMask.lineWidth = lineWidth
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}
