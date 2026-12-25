//
//  RadialMenuView.swift
//  Loop
//
//  Created by Kai Azim on 2023-01-24.
//  Rewritten for LoopCE with the SwiftUI that exists on macOS 10.15.
//

import SwiftUI

struct RadialMenuView: View {
    static let size: CGFloat = 100

    @State private var currentAction: WindowAction
    @State private var angle: Double
    @State private var showsSegment: Bool
    @State private var showsCenterDot: Bool

    private let window: Window?
    private let showsWarning: Bool
    private let isExample: Bool

    @Default(.radialMenuCornerRadius) private var cornerRadius
    @Default(.radialMenuThickness) private var thickness
    @Default(.radialMenuDotRadius) private var dotRadius
    @Default(.theme) private var chosenTheme
    private let shownTheme: Theme?
    @Default(.animationConfiguration) private var animationConfiguration

    /// - Parameter isExample: a still picture for the settings window
    init(window: Window?, startingAction: WindowAction = WindowAction(.noAction), isExample: Bool = false, shownTheme: Theme? = nil) {
        self.window = window
        self.isExample = isExample
        self.shownTheme = shownTheme
        self.showsWarning = window == nil && !isExample
        self._currentAction = State(initialValue: startingAction)
        let startingAngle = startingAction.radialMenuAngle(window: window)
        self._angle = State(initialValue: startingAngle?.degrees ?? 0)
        self._showsSegment = State(initialValue: startingAngle != nil)
        self._showsCenterDot = State(initialValue: shownTheme == nil && (isExample || LoopManager.mouseInCenter))
    }

    private var isCircle: Bool {
        cornerRadius >= RadialMenuView.size / 2 - 2
    }

    // A circle is just the largest possible corner radius
    private var outerRadius: CGFloat {
        isCircle ? RadialMenuView.size / 2 : cornerRadius
    }

    /// The size of the whole drawing. The themes need room around the ring for glow and shadows.
    static var canvasSize: CGFloat {
        Defaults[.theme] == .standard ? size : DuskRingView.canvasSize
    }

    var body: some View {
        ZStack {
            themedRing(for: theme)

            if showsCenterDot {
                Circle()
                    .fill(theme.dotColor)
                    .frame(width: dotSize, height: dotSize)
                    .shadow(color: theme == .standard ? Color.clear : theme.dotColor, radius: 5)
            }

            centerImage
        }
        .frame(width: RadialMenuView.size, height: RadialMenuView.size)
        .scaleEffect(currentAction.direction == .maximize ? 0.85 : 1)
        .frame(width: canvas, height: canvas)
        .onReceive(NotificationCenter.default.publisher(for: .radialMenuCenterChanged)) { _ in
            if self.isLive {
                self.showsCenterDot = LoopManager.mouseInCenter
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .updateUIDirection)) { notification in
            if self.isLive, let action = notification.userInfo?["action"] as? WindowAction {
                self.update(to: action)
            }
        }
    }

    /// The dot never covers the ring
    private var dotSize: CGFloat {
        2 * min(dotRadius, max(RadialMenuView.size / 2 - thickness, 0))
    }

    /// The theme that was asked for, or else the one the user has chosen
    private var theme: Theme {
        shownTheme ?? chosenTheme
    }

    private var canvas: CGFloat {
        theme == .standard ? RadialMenuView.size : DuskRingView.canvasSize
    }

    /// Where a themed ring points. The picture in Settings has nothing to aim at.
    private var aim: Double? {
        if isExample || !showsSegment || currentAction.direction.shouldFillRadialMenu { return nil }
        return angle
    }

    private var embraces: Bool {
        !isExample && (currentAction.direction.shouldFillRadialMenu || showsCenterDot)
    }

    private func themedRing(for theme: Theme) -> some View {
        ZStack {
            if theme == .standard {
                standardRing
            }
            if theme == .dusk {
                DuskRingView(
                    angle: angle,
                    showsSegment: showsSegment,
                    fills: currentAction.direction.shouldFillRadialMenu,
                    centerChosen: showsCenterDot,
                    isExample: isExample,
                    thickness: thickness
                )
            }
            if theme == .porcelain {
                PorcelainRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
            if theme == .ember {
                EmberRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
            moreRings(for: theme)
        }
    }

    // In two parts, since one long list takes older compilers very long to work out
    private func moreRings(for theme: Theme) -> some View {
        ZStack {
            if theme == .mint {
                MintRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
            if theme == .sunset {
                SunsetRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
            if theme == .tangerine {
                TangerineRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
            if theme == .frost {
                FrostRingView(aim: aim, embraces: embraces, thickness: thickness)
            }
        }
    }

    private var standardRing: some View {
        ZStack {
            RingEffectView(cornerRadius: outerRadius, thickness: thickness)

            LinearGradient(
                gradient: Gradient(colors: [Color(LoopAccent.primary(for: theme)), Color(LoopAccent.secondary(for: theme))]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .mask(selection)
            .mask(ring)

            RoundedRectangle(cornerRadius: outerRadius)
                .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1)

            RoundedRectangle(cornerRadius: max(outerRadius - thickness, 0))
                .strokeBorder(Color.primary.opacity(0.15), lineWidth: 1)
                .padding(thickness - 1)
        }
    }

    private var isLive: Bool {
        window != nil || showsWarning
    }

    private var ring: some View {
        RoundedRectangle(cornerRadius: outerRadius)
            .strokeBorder(Color.black, lineWidth: thickness)
    }

    private var selection: some View {
        let direction = currentAction.direction

        return ZStack {
            Rectangle()
                .fill(Color.black)
                .opacity(direction.shouldFillRadialMenu ? 1 : 0)

            segment
                .opacity(showsSegment ? 1 : 0)
        }
    }

    private var segment: some View {
        ZStack {
            if isCircle {
                DirectionSelectorCircleSegment(angle: angle, radialMenuSize: RadialMenuView.size)
            } else {
                DirectionSelectorSquareSegment(
                    angle: angle,
                    radialMenuCornerRadius: cornerRadius,
                    radialMenuThickness: thickness
                )
            }
        }
    }

    private var centerImage: some View {
        ZStack {
            if imageName != nil {
                Image(nsImage: NSImage(named: imageName!) ?? NSImage())
                    .renderingMode(showsWarning ? .original : .template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 22, height: 22)
                    .foregroundColor(Color(LoopAccent.primary))
            }
        }
    }

    // Images built into AppKit, since SF Symbols need macOS 11
    private var imageName: NSImage.Name? {
        if showsWarning { return NSImage.cautionName }
        switch currentAction.direction {
        case .hide: return NSImage.quickLookTemplateName
        case .minimize: return NSImage.exitFullScreenTemplateName
        default: return nil
        }
    }

    private func update(to action: WindowAction) {
        let wasShown = showsSegment
        var target = action.radialMenuAngle(window: window)
        if target == nil, action.direction == .custom, let slotAngle = LoopManager.mouseSlotAngle {
            target = Angle(degrees: slotAngle)
        }

        withAnimation(animationConfiguration.radialMenuSize) {
            currentAction = action
            showsSegment = target != nil
        }

        guard let newAngle = target else { return }
        let difference = Angle(degrees: angle).angleDifference(to: newAngle).degrees
        let animate = wasShown && abs(difference) < 179

        withAnimation(animate ? animationConfiguration.radialMenuAngle : nil) {
            angle += difference
        }
    }
}

/// The blurred ring behind the menu. NSVisualEffectView's maskImage is used instead of a SwiftUI mask,
/// which doesn't reliably clip a behind-window blur on Catalina.
struct RingEffectView: NSViewRepresentable {
    let cornerRadius: CGFloat
    let thickness: CGFloat

    func makeNSView(context _: Context) -> NSVisualEffectView {
        let view = ClickThroughEffectView()
        view.material = .hudWindow
        view.blendingMode = .behindWindow
        view.state = .active
        view.maskImage = mask()
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context _: Context) {
        view.maskImage = mask()
    }

    private func mask() -> NSImage {
        let radius = cornerRadius
        let thickness = self.thickness
        let size = NSSize(width: RadialMenuView.size, height: RadialMenuView.size)

        return NSImage(size: size, flipped: false) { rect in
            let innerRadius = max(radius - thickness, 0)
            let path = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
            path.append(NSBezierPath(
                roundedRect: rect.insetBy(dx: thickness, dy: thickness),
                xRadius: innerRadius,
                yRadius: innerRadius
            ))
            path.windingRule = .evenOdd
            NSColor.black.setFill()
            path.fill()
            return true
        }
    }
}

/// Lets clicks through to the button behind, for the theme tiles in Settings
private class ClickThroughEffectView: NSVisualEffectView {
    override func hitTest(_: NSPoint) -> NSView? {
        nil
    }
}
