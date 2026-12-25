//
//  MintRingView.swift
//  LoopCE
//
//  The Mint theme: a pale dial with a glassy green ring and three beads, a little like a clock.
//  Nothing chosen: the outer bead ticks round like a second hand. A direction: the beads glide there, the
//  inner one last, and the glass lights up. Center or maximize: they line up at the top, the whole ring lit.
//

import Combine
import SwiftUI

struct MintRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var middle: Double = -120
    @State private var inner: Double = 180
    @State private var outer: Double = -90
    @State private var shine: Double = 60
    @State private var time: Double = 0

    private static let mintLight = Color(red: 0.82, green: 0.91, blue: 0.88)
    private static let mint = Color(red: 0.68, green: 0.83, blue: 0.78)
    private static let deep = Color(red: 0.16, green: 0.42, blue: 0.33)
    private static let shell = Color(red: 0.93, green: 0.93, blue: 0.935)
    private static let stone = Color(red: 0.82, green: 0.825, blue: 0.83)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    private var discSize: CGFloat { max(100 - 2 * thickness, 0) }

    var body: some View {
        ZStack {
            plate
            glass
            light
            recess
            beads
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime
        let ease: Double = ThemeAnimation.ease

        var middleTarget: Double = -120
        var innerTarget: Double = 180
        var outerTarget: Double = -90
        var shineTarget: Double = 60

        if let aim = aim {
            middleTarget = aim
            innerTarget = aim
            outerTarget = aim
            shineTarget = 70
        } else if embraces {
            middleTarget = -90
            innerTarget = -90
            shineTarget = 360
        } else {
            // The second hand moves in ticks, ten to a lap of five seconds
            let ticks: Double = (time * 2).rounded(.down)
            outerTarget = -90 + ticks * 36
            let drift: Double = sin(time * 2 * Double.pi / 6)
            middleTarget = -120 + drift * 25
        }

        middle += ThemeAnimation.turn(from: middle, to: middleTarget) * ease
        // The inner bead is slower, so that the three arrive one after the other
        inner += ThemeAnimation.turn(from: inner, to: innerTarget) * ease * 0.45
        outer += ThemeAnimation.turn(from: outer, to: outerTarget) * ease
        shine += (shineTarget - shine) * ease
    }

    private var plate: some View {
        Circle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [Color.white, MintRingView.stone]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: 130, height: 130)
            .overlay(Circle().stroke(Color.white.opacity(0.8), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 5)
    }

    private var glass: some View {
        Circle()
            .strokeBorder(
                LinearGradient(
                    gradient: Gradient(colors: [MintRingView.mintLight, MintRingView.mint]),
                    startPoint: .topTrailing,
                    endPoint: .bottomLeading
                ),
                lineWidth: thickness
            )
            .frame(width: 100, height: 100)
            .opacity(0.94)
            .shadow(color: Color.black.opacity(0.22), radius: 5, x: 0, y: 3)
    }

    /// The reflection in the glass, which follows the middle bead
    private var light: some View {
        Circle()
            .trim(from: 0, to: CGFloat(shine / 360))
            .stroke(Color.white.opacity(0.45), lineWidth: thickness)
            .frame(width: 100 - thickness, height: 100 - thickness)
            .rotationEffect(.degrees(middle - shine / 2))
    }

    private var recess: some View {
        Circle()
            .fill(MintRingView.stone)
            .frame(width: discSize, height: discSize)
            .overlay(
                Circle().strokeBorder(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black.opacity(0.18), Color.white]),
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 2
                )
            )
    }

    private var beads: some View {
        ZStack {
            bead(size: 7, color: Color.gray)
                .offset(x: 58)
                .rotationEffect(.degrees(outer))
            bead(size: 11, color: MintRingView.mint)
                .offset(x: 50 - thickness / 2)
                .rotationEffect(.degrees(middle))
            bead(size: 12, color: MintRingView.deep)
                .offset(x: max(discSize / 2 - 8, 0))
                .rotationEffect(.degrees(inner))
        }
    }

    private func bead(size: CGFloat, color: Color) -> some View {
        ZStack {
            Circle()
                .fill(MintRingView.shell)
                .shadow(color: Color.black.opacity(0.2), radius: 2, x: 0, y: 1)
            Circle()
                .fill(color)
                .frame(width: size * 0.4, height: size * 0.4)
        }
        .frame(width: size, height: size)
    }
}
