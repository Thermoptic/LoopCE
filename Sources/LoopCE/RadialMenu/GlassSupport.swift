//
//  GlassSupport.swift
//  LoopCE
//
//  What the glass themes share: a real blur of what is behind the menu, and a piece of a ring.
//

import SwiftUI

/// A round pane of frosted glass. Only for the live menu: an AppKit view can't be scaled into a theme tile.
struct GlassDisc: NSViewRepresentable {
    let diameter: CGFloat
    let isDark: Bool
    let strength: CGFloat

    func makeNSView(context _: Context) -> NSVisualEffectView {
        let view = GlassEffectView()
        view.material = isDark ? .hudWindow : .popover
        view.appearance = NSAppearance(named: isDark ? .darkAqua : .aqua)
        view.blendingMode = .behindWindow
        view.state = .active
        view.alphaValue = strength
        view.maskImage = mask()
        return view
    }

    func updateNSView(_: NSVisualEffectView, context _: Context) {}

    private func mask() -> NSImage {
        let size = NSSize(width: diameter, height: diameter)
        return NSImage(size: size, flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(ovalIn: rect).fill()
            return true
        }
    }
}

/// Lets clicks through
private class GlassEffectView: NSVisualEffectView {
    override func hitTest(_: NSPoint) -> NSView? {
        nil
    }
}

/// Part of a ring with straight cut ends, around the middle of its frame. Angles are clockwise from the right.
struct RingSector: Shape {
    let center: Double
    let length: Double
    let inner: CGFloat
    let outer: CGFloat

    func path(in rect: CGRect) -> Path {
        let middle = CGPoint(x: rect.midX, y: rect.midY)
        let start = Angle(degrees: center - length / 2)
        let end = Angle(degrees: center + length / 2)

        var path = Path()
        path.addArc(center: middle, radius: outer, startAngle: start, endAngle: end, clockwise: false)
        path.addArc(center: middle, radius: inner, startAngle: end, endAngle: start, clockwise: true)
        path.closeSubpath()
        return path
    }
}
