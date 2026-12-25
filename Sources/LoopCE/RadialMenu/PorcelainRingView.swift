//
//  PorcelainRingView.swift
//  LoopCE
//
//  The Porcelain theme: a white disc with a thin colored arc and a knob that rides on it.
//  Nothing chosen: the knob swings gently over the top. A direction: it glides there, and the soft light
//  falls on the opposite side. Center or maximize: the arc closes into a full circle and the light breathes.
//

import Combine
import SwiftUI

struct PorcelainRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var knobAngle: Double = -90
    @State private var arcLength: Double = 140
    @State private var time: Double = 0

    private static let teal = Color(red: 0.36, green: 0.72, blue: 0.72)
    private static let lime = Color(red: 0.77, green: 0.80, blue: 0.36)
    private static let coral = Color(red: 0.93, green: 0.52, blue: 0.42)
    private static let paper = Color(red: 0.96, green: 0.96, blue: 0.965)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    var body: some View {
        ZStack {
            light
            disc
            wedge
            arc
            knob
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime
        let ease: Double = ThemeAnimation.ease

        var targetAngle: Double = -90
        var targetLength: Double = 140

        if let aim = aim {
            targetAngle = aim
            targetLength = 100
        } else if embraces {
            targetLength = 360
        } else {
            // One swing every five seconds
            let swing: Double = sin(time * 2 * Double.pi / 5)
            targetAngle = -90 + swing * 40
        }

        knobAngle += ThemeAnimation.turn(from: knobAngle, to: targetAngle) * ease
        arcLength += (targetLength - arcLength) * ease
    }

    private var light: some View {
        let radians: Double = (knobAngle + 180) * Double.pi / 180
        let distance: Double = embraces ? 0 : 14
        let x = CGFloat(cos(radians) * distance)
        let y = CGFloat(sin(radians) * distance)
        let breath: Double = embraces ? sin(time * 2 * Double.pi / 1.8) * 0.06 : 0
        // Cooler when pointing right, since the light is then on the left
        let coolness: Double = aim == nil ? 0 : max(cos(knobAngle * Double.pi / 180), 0)

        return ZStack {
            spot(PorcelainRingView.coral).opacity(1 - coolness)
            spot(PorcelainRingView.teal).opacity(coolness)
        }
        .scaleEffect(CGFloat(1 + breath))
        .offset(x: x, y: y)
    }

    private func spot(_ color: Color) -> some View {
        Circle()
            .fill(RadialGradient(
                gradient: Gradient(colors: [color.opacity(0.75), color.opacity(0)]),
                center: .center,
                startRadius: 36,
                endRadius: 64
            ))
            .frame(width: 128, height: 128)
    }

    private var disc: some View {
        Circle()
            .fill(PorcelainRingView.paper)
            .frame(width: 100, height: 100)
            .shadow(color: Color.black.opacity(0.18), radius: 9, x: 0, y: 6)
    }

    /// A faint tint where the pointer is
    private var wedge: some View {
        DirectionSelectorCircleSegment(angle: knobAngle, radialMenuSize: 100)
            .fill(PorcelainRingView.coral.opacity(0.22))
            .frame(width: 100, height: 100)
            .mask(Circle().strokeBorder(Color.black, lineWidth: thickness))
            .opacity(aim == nil ? 0 : 1)
    }

    private var arc: some View {
        ThemeArc(
            center: knobAngle,
            length: arcLength,
            diameter: 116,
            width: 2.5,
            colors: [
                PorcelainRingView.teal.opacity(embraces ? 1 : 0),
                PorcelainRingView.teal,
                PorcelainRingView.lime,
                PorcelainRingView.coral,
                PorcelainRingView.coral.opacity(embraces ? 1 : 0)
            ]
        )
    }

    private var knob: some View {
        ZStack {
            Circle()
                .fill(Color.white)
                .frame(width: 16, height: 16)
                .shadow(color: Color.black.opacity(0.25), radius: 3, x: 0, y: 2)
            Circle()
                .stroke(Color.gray.opacity(0.6), lineWidth: 1.5)
                .frame(width: 5, height: 5)
        }
        .offset(x: 58)
        .rotationEffect(.degrees(knobAngle))
    }
}
