//
//  EmberRingView.swift
//  LoopCE
//
//  The Ember theme: a charcoal plate with a glowing yellow to red arc, and eight small lights around it.
//  Nothing chosen: the arc spins and stretches. A direction: it settles there and the nearest light
//  grows. Center or maximize: the ring charges all the way round and every light comes on.
//

import Combine
import SwiftUI

struct EmberRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var head: Double = -90
    @State private var arcLength: Double = 90
    @State private var time: Double = 0

    private static let yellow = Color(red: 0.97, green: 0.77, blue: 0.25)
    private static let orange = Color(red: 0.95, green: 0.55, blue: 0.22)
    private static let red = Color(red: 0.90, green: 0.30, blue: 0.24)
    private static let plateColor = Color(red: 0.17, green: 0.18, blue: 0.21)
    private static let trackColor = Color(red: 0.33, green: 0.35, blue: 0.39)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    private var trackWidth: CGFloat {
        min(max(thickness * 0.6, 8), 20)
    }

    var body: some View {
        ZStack {
            plate
            track
            arc
            lights
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime
        let ease: Double = ThemeAnimation.ease

        if let aim = aim {
            head += ThemeAnimation.turn(from: head, to: aim) * ease
            arcLength += (90 - arcLength) * ease
        } else if embraces {
            arcLength += (360 - arcLength) * ease
        } else {
            // One lap every four seconds
            head += 90 * ThemeAnimation.frameTime
            let stretch: Double = sin(time * 2 * Double.pi / 2.4)
            let target: Double = 90 + stretch * 50
            arcLength += (target - arcLength) * ease
        }
    }

    private var plate: some View {
        Circle()
            .fill(EmberRingView.plateColor)
            .frame(width: 128, height: 128)
            .overlay(Circle().stroke(Color.white.opacity(0.07), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.45), radius: 9, x: 0, y: 6)
    }

    private var track: some View {
        ZStack {
            Circle()
                .strokeBorder(EmberRingView.trackColor, lineWidth: trackWidth)
                .frame(width: 100, height: 100)
            Circle()
                .fill(EmberRingView.plateColor)
                .frame(width: 100 - 2 * trackWidth, height: 100 - 2 * trackWidth)
                .shadow(color: Color.black.opacity(0.5), radius: 4, x: 0, y: 2)
        }
    }

    private var arc: some View {
        ThemeArc(
            center: head,
            length: arcLength,
            diameter: 100 - trackWidth,
            width: trackWidth,
            colors: [EmberRingView.yellow, EmberRingView.orange, EmberRingView.red]
        )
        .shadow(color: EmberRingView.orange.opacity(0.7), radius: 6)
    }

    private var lights: some View {
        ZStack {
            ForEach(0 ..< 8, id: \.self) { index in
                self.light(at: Double(index) * 45)
            }
        }
    }

    private func light(at angle: Double) -> some View {
        let away: Double = abs(ThemeAnimation.turn(from: head, to: angle))
        let strength: Double = embraces && aim == nil ? 1 : max(1 - away / 45, 0)
        let side = CGFloat(3.5 + strength * 3.5)

        return ZStack {
            Circle().fill(EmberRingView.trackColor)
            Circle()
                .fill(EmberRingView.orange)
                .opacity(strength)
                .shadow(color: EmberRingView.orange, radius: 4)
        }
        .frame(width: side, height: side)
        .offset(x: 58)
        .rotationEffect(.degrees(angle))
    }
}
