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
        DuskRingView.canvasSize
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
        .scaleEffect(shrinks ? 0.85 : 1)
        .frame(width: RadialMenuView.canvasSize, height: RadialMenuView.canvasSize)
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

    // The blur of the glass themes is an AppKit view, which would stay behind if the drawing shrank
    private var shrinks: Bool {
        let isGlass: Bool = theme == .wheel || theme == .orb || theme == .prism
        return currentAction.direction == .maximize && !isGlass
    }

    /// The dot never covers the ring
    private var dotSize: CGFloat {
        2 * min(dotRadius, max(RadialMenuView.size / 2 - thickness, 0))
    }

    /// The theme that was asked for, or else the one the user has chosen
    private var theme: Theme {
        shownTheme ?? chosenTheme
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
            glassRings(for: theme)
        }
    }

    private func glassRings(for theme: Theme) -> some View {
        ZStack {
            if theme == .wheel {
                WheelRingView(aim: aim, embraces: embraces, thickness: thickness, blurs: !isExample)
            }
            if theme == .orb {
                OrbRingView(aim: aim, embraces: embraces, thickness: thickness, blurs: !isExample)
            }
            if theme == .prism {
                PrismRingView(aim: aim, embraces: embraces, thickness: thickness, blurs: !isExample)
            }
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
        StandardRingView(
            angle: angle,
            showsSegment: showsSegment && !(isExample && shownTheme != nil),
            fills: currentAction.direction.shouldFillRadialMenu,
            cornerRadius: outerRadius,
            isCircle: isCircle,
            thickness: thickness
        )
    }

    private var isLive: Bool {
        window != nil || showsWarning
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
        // Minimize, hide and others have no place on the screen, so the ring shows where the cursor is instead
        if target == nil, action.direction != .noAction, let slotAngle = LoopManager.mouseSlotAngle {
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
