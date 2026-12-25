//
//  SunsetRingView.swift
//  LoopCE
//
//  The Sunset theme: a peach to magenta ring with a frosted white band over it and a warm shadow.
//  Nothing chosen: the band travels round while it grows and shrinks. A direction: it gathers there.
//  Center or maximize: it covers the whole ring and pulses.
//

import Combine
import SwiftUI

struct SunsetRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var center: Double = 30
    @State private var length: Double = 180
    @State private var time: Double = 0

    private static let peach = Color(red: 0.95, green: 0.64, blue: 0.50)
    private static let magenta = Color(red: 0.91, green: 0.28, blue: 0.60)
    private static let amber = Color(red: 0.93, green: 0.57, blue: 0.29)
    private static let rust = Color(red: 0.82, green: 0.36, blue: 0.19)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    private var discSize: CGFloat { max(100 - 2 * thickness, 0) }

    var body: some View {
        ZStack {
            base
            hollow
            band
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime
        let ease: Double = ThemeAnimation.ease

        if let aim = aim {
            center += ThemeAnimation.turn(from: center, to: aim) * ease
            length += (80 - length) * ease
        } else if embraces {
            length += (360 - length) * ease
        } else {
            // One lap every six seconds
            center += 60 * ThemeAnimation.frameTime
            let wave: Double = sin(time * 2 * Double.pi / 3.5)
            let target: Double = 160 + wave * 70
            length += (target - length) * ease
        }
    }

    private var base: some View {
        Circle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [SunsetRingView.peach, SunsetRingView.magenta]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .frame(width: 128, height: 128)
            .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1.5))
            .shadow(color: SunsetRingView.rust.opacity(0.7), radius: 12, x: 4, y: 8)
    }

    private var hollow: some View {
        Circle()
            .fill(RadialGradient(
                gradient: Gradient(colors: [SunsetRingView.amber, SunsetRingView.rust]),
                center: .bottomTrailing,
                startRadius: 0,
                endRadius: discSize
            ))
            .frame(width: discSize, height: discSize)
            .overlay(Circle().strokeBorder(Color.white.opacity(0.3), lineWidth: 1))
    }

    private var band: some View {
        let pulse: Double = embraces && aim == nil ? sin(time * 2 * Double.pi / 1.4) * 0.12 : 0

        return Circle()
            .trim(from: 0, to: CGFloat(length / 360))
            .stroke(Color.white.opacity(0.68 + pulse), lineWidth: thickness)
            .frame(width: 100 - thickness, height: 100 - thickness)
            .rotationEffect(.degrees(center - length / 2))
            .shadow(color: Color.black.opacity(0.22), radius: 6, x: 2, y: 4)
    }
}
