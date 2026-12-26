//
//  OrbRingView.swift
//  LoopCE
//
//  The Orb theme: a glowing ball of color, and a curved pane of frosted glass in front of it.
//  The glass and the warm light behind it move to the direction, so the color shines through.
//  Center or maximize: the glass closes into a whole ring and the light breathes.
//

import Combine
import SwiftUI

struct OrbRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat
    let blurs: Bool

    @Environment(\.themeIsStill) private var isStill

    @State private var glass: Double = 180
    @State private var light: Double = 30
    @State private var length: Double = 180
    @State private var time: Double = 0

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat, blurs: Bool) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
        self.blurs = blurs
    }

    private static let sky = Color(red: 0.60, green: 0.80, blue: 0.90)
    private static let lilac = Color(red: 0.76, green: 0.62, blue: 0.82)
    private static let pink = Color(red: 0.85, green: 0.50, blue: 0.68)
    private static let orange = Color(red: 0.96, green: 0.52, blue: 0.22)
    private static let flame = Color(red: 0.93, green: 0.32, blue: 0.14)
    private static let cream = Color(red: 0.99, green: 0.90, blue: 0.72)

    var body: some View {
        ZStack {
            backdrop
            glow
            orb
            pane
        }
        .frame(width: 140, height: 140)
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime

        var glassTarget: Double = 180 + sin(time * 2 * Double.pi / 7) * 30
        var lightTarget: Double = 30 + sin(time * 2 * Double.pi / 5) * 25
        var lengthTarget: Double = 180
        if let aim = aim {
            glassTarget = aim
            lightTarget = aim
            lengthTarget = 120
        } else if embraces {
            glassTarget = glass
            lightTarget = light + 2
            lengthTarget = 359.9
        }

        glass += ThemeAnimation.turn(from: glass, to: glassTarget) * ThemeAnimation.ease
        // The light follows a little behind the glass
        light += ThemeAnimation.turn(from: light, to: lightTarget) * ThemeAnimation.ease * 0.6
        length += (lengthTarget - length) * ThemeAnimation.ease * 0.7
    }

    private var backdrop: some View {
        ZStack {
            if blurs {
                GlassDisc(diameter: 112, isDark: false, strength: 0.75)
                    .frame(width: 112, height: 112)
            }
        }
    }

    private var glow: some View {
        let radians: Double = light * Double.pi / 180
        let x = CGFloat(cos(radians) * 17)
        let y = CGFloat(sin(radians) * 17)
        let breath: Double = embraces && aim == nil ? sin(time * 2 * Double.pi / 1.6) * 0.09 : 0

        return Circle()
            .fill(OrbRingView.flame.opacity(0.85))
            .frame(width: 92, height: 92)
            .scaleEffect(CGFloat(1.02 + breath))
            .blur(radius: 13)
            .offset(x: x, y: y)
    }

    private var orb: some View {
        Circle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [OrbRingView.sky, OrbRingView.lilac, OrbRingView.pink, OrbRingView.orange]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: 90, height: 90)
            .opacity(0.88)
            .overlay(
                Circle()
                    .stroke(OrbRingView.cream.opacity(0.9), lineWidth: 5)
                    .blur(radius: 4)
                    .clipShape(Circle())
            )
    }

    private var pane: some View {
        let outer: CGFloat = 58
        let inner: CGFloat = max(outer - thickness - 3, 8)
        let sector = RingSector(center: glass, length: length, inner: inner, outer: outer)

        return ZStack {
            sector
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.white.opacity(0.62), Color.white.opacity(0.22)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
            sector
                .stroke(Color.white.opacity(0.75), lineWidth: 1)
        }
        .frame(width: 2 * outer, height: 2 * outer)
        .shadow(color: Color.black.opacity(0.16), radius: 6, x: 0, y: 3)
    }
}
