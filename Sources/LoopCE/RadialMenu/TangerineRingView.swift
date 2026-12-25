//
//  TangerineRingView.swift
//  LoopCE
//
//  The Tangerine theme: an orange dial around a cream button, in a pale halo.
//  The dial has weight: its white dot swings past the direction and settles, and the halo trails behind.
//  Center or maximize: the button is pressed in and rings spread out from it.
//

import Combine
import SwiftUI

struct TangerineRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var dot: Double = -20
    @State private var speed: Double = 0
    @State private var trail: Double = 90
    @State private var press: Double = 0
    @State private var time: Double = 0

    private static let light = Color(red: 0.95, green: 0.57, blue: 0.27)
    private static let dark = Color(red: 0.84, green: 0.33, blue: 0.17)
    private static let cream = Color(red: 0.94, green: 0.93, blue: 0.91)
    private static let sand = Color(red: 0.86, green: 0.83, blue: 0.80)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    private var discSize: CGFloat { max(100 - 2 * thickness, 0) }

    var body: some View {
        ZStack {
            halo
            ripples
            dial
            button
            marker
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        let frame: Double = ThemeAnimation.frameTime
        time += frame

        var target: Double = -20
        if let aim = aim {
            target = aim
        } else if !embraces {
            let nudge: Double = sin(time * 2 * Double.pi / 4)
            target = -20 + nudge * 18
        }

        // A spring that is damped a little too weakly, so that the dot overshoots once
        let pull: Double = ThemeAnimation.turn(from: dot, to: target) * 180
        let drag: Double = speed * 14
        speed += (pull - drag) * frame
        dot += speed * frame

        if aim == nil && !embraces {
            trail += 30 * frame
        } else {
            trail += ThemeAnimation.turn(from: trail, to: dot) * ThemeAnimation.ease * 0.35
        }

        let pressTarget: Double = embraces && aim == nil ? 1 : 0
        press += (pressTarget - press) * ThemeAnimation.ease
    }

    private var halo: some View {
        ZStack {
            Circle()
                .fill(TangerineRingView.cream.opacity(0.92))
                .frame(width: 134, height: 134)
                .shadow(color: Color.black.opacity(0.18), radius: 8, x: 0, y: 4)
            ThemeArc(center: trail, length: 200, diameter: 122, width: 8, colors: [
                Color.white.opacity(0.1), Color.white, TangerineRingView.sand
            ])
        }
    }

    private var ripples: some View {
        let first: Double = (time / 1.2).truncatingRemainder(dividingBy: 1)
        let second: Double = (time / 1.2 + 0.5).truncatingRemainder(dividingBy: 1)

        return ZStack {
            ripple(first)
            ripple(second)
        }
        .opacity(press)
    }

    private func ripple(_ progress: Double) -> some View {
        let side = CGFloat(100 + progress * 40)
        return Circle()
            .stroke(TangerineRingView.light.opacity(1 - progress), lineWidth: 2)
            .frame(width: side, height: side)
    }

    private var dial: some View {
        Circle()
            .strokeBorder(
                LinearGradient(
                    gradient: Gradient(colors: [TangerineRingView.light, TangerineRingView.dark]),
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: thickness
            )
            .frame(width: 104, height: 104)
            .shadow(color: TangerineRingView.dark.opacity(0.5), radius: 7, x: 0, y: 6)
    }

    private var button: some View {
        Circle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [TangerineRingView.cream, TangerineRingView.sand]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: discSize + 4, height: discSize + 4)
            .overlay(Circle().stroke(Color.black.opacity(0.35), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.25 * (1 - press)), radius: 3, x: 0, y: 3)
            .scaleEffect(CGFloat(1 - press * 0.06))
    }

    private var marker: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 7, height: 7)
            .shadow(color: Color.white.opacity(0.9), radius: 3)
            .offset(x: 52 - thickness / 2)
            .rotationEffect(.degrees(dot))
    }
}
