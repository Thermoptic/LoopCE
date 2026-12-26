//
//  WheelRingView.swift
//  LoopCE
//
//  The Wheel theme: a ring of bright slices on smoked glass. A purple slice lifts out of it and points.
//  With nothing chosen the slice drifts around. Center or maximize: the slices come apart and turn.
//

import Combine
import SwiftUI

struct WheelRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat
    let blurs: Bool

    @Environment(\.themeIsStill) private var isStill

    @State private var pointer: Double = -66
    @State private var speed: Double = 0
    @State private var spread: Double = 0
    @State private var turn: Double = 0

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat, blurs: Bool) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
        self.blurs = blurs
    }

    private static func color(_ red: Double, _ green: Double, _ blue: Double) -> Color {
        Color(red: red, green: green, blue: blue)
    }

    var body: some View {
        ZStack {
            backdrop
            slices
            lifted
        }
        .frame(width: 140, height: 140)
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        let frame: Double = ThemeAnimation.frameTime
        let isCentered: Bool = embraces && aim == nil

        var target: Double = pointer + 1
        if let aim = aim {
            target = aim
        } else if embraces {
            target = pointer
        }

        // A lively spring, so that the slice snaps into place
        let pull: Double = ThemeAnimation.turn(from: pointer, to: target) * 220
        let drag: Double = speed * 20
        speed += (pull - drag) * frame
        pointer += speed * frame
        if aim == nil && !embraces {
            pointer += 24 * frame
        }

        let spreadTarget: Double = isCentered ? 1 : 0
        spread += (spreadTarget - spread) * ThemeAnimation.ease
        if isCentered {
            turn += 45 * frame
        } else {
            turn += ThemeAnimation.turn(from: turn, to: 0) * ThemeAnimation.ease
        }
    }

    private var backdrop: some View {
        ZStack {
            if blurs {
                GlassDisc(diameter: 124, isDark: true, strength: 0.85)
                    .frame(width: 124, height: 124)
            }
            Circle()
                .fill(WheelRingView.color(0.24, 0.25, 0.28).opacity(blurs ? 0.45 : 0.92))
                .frame(width: 124, height: 124)
                .overlay(Circle().stroke(Color.white.opacity(0.10), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
        }
    }

    private var slices: some View {
        ZStack {
            slice(231, 78, WheelRingView.color(0.91, 0.42, 0.53), WheelRingView.color(0.80, 0.21, 0.43))
            slice(3, 90, WheelRingView.color(0.16, 0.31, 0.62), WheelRingView.color(0.36, 0.82, 0.70))
            slice(120, 144, WheelRingView.color(0.95, 0.84, 0.54), WheelRingView.color(0.89, 0.45, 0.29))
            slice(294, 48, WheelRingView.color(0.55, 0.38, 0.86), WheelRingView.color(0.38, 0.20, 0.90))
        }
        .rotationEffect(.degrees(turn))
    }

    private func slice(_ center: Double, _ length: Double, _ first: Color, _ second: Color) -> some View {
        let outer = CGFloat(50 + spread * 6)
        let inner: CGFloat = max(50 - thickness - CGFloat(spread * 3), 4)

        return RingSector(center: center, length: length - spread * 9, inner: inner, outer: outer)
            .fill(LinearGradient(
                gradient: Gradient(colors: [first, second]),
                startPoint: .top,
                endPoint: .bottom
            ))
    }

    private var lifted: some View {
        let inner: CGFloat = max(50 - thickness - 9, 4)

        return RingSector(center: pointer, length: 48, inner: inner, outer: 62)
            .fill(LinearGradient(
                gradient: Gradient(colors: [
                    WheelRingView.color(0.70, 0.45, 0.85),
                    WheelRingView.color(0.37, 0.16, 0.93)
                ]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .shadow(color: Color.black.opacity(0.55), radius: 7, x: 2, y: 4)
            .opacity(1 - spread)
    }
}
