//
//  PrismRingView.swift
//  LoopCE
//
//  The Prism theme: a clear glass dish with all the colors of the rainbow caught in its edge.
//  The colors spill out as light toward the direction, where a white gleam sits.
//  Center or maximize: the gleam goes all around, the colors spin and waves of light spread out.
//

import Combine
import SwiftUI

struct PrismRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat
    let isLive: Bool

    @Environment(\.themeIsStill) private var isStill

    @State private var hue: Double = 0
    @State private var gleam: Double = -90
    @State private var reach: Double = 0
    @State private var full: Double = 0
    @State private var time: Double = 0

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat, isLive: Bool) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
        self.isLive = isLive
    }

    // Starts and ends with the same color, so that there is no seam
    private static let rainbow: [Color] = [
        Color(red: 1.00, green: 0.55, blue: 0.90),
        Color(red: 0.55, green: 0.55, blue: 1.00),
        Color(red: 0.35, green: 0.90, blue: 1.00),
        Color(red: 0.35, green: 0.95, blue: 0.60),
        Color(red: 1.00, green: 0.93, blue: 0.35),
        Color(red: 1.00, green: 0.50, blue: 0.30),
        Color(red: 1.00, green: 0.55, blue: 0.62),
        Color(red: 1.00, green: 0.55, blue: 0.90)
    ]

    var body: some View {
        ZStack {
            spill
            ripples
            dish
            inside
            rim
            shine
        }
        .frame(width: 140, height: 140)
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        let frame: Double = ThemeAnimation.frameTime
        time += frame

        let isCentered: Bool = embraces && aim == nil
        hue += (isCentered ? 110 : 18) * frame

        var target: Double = gleam + 40 * frame
        if let aim = aim {
            target = aim
        }
        gleam += ThemeAnimation.turn(from: gleam, to: target) * (aim == nil ? 1 : ThemeAnimation.ease)

        let reachTarget: Double = aim == nil ? 0 : 1
        reach += (reachTarget - reach) * ThemeAnimation.ease
        let fullTarget: Double = isCentered ? 1 : 0
        full += (fullTarget - full) * ThemeAnimation.ease
    }

    // The colors turn inside circles that stay put. Turning a blurred view makes it shake on Catalina.
    private var colors: AngularGradient {
        let start: Double = hue.truncatingRemainder(dividingBy: 360)
        return AngularGradient(
            gradient: Gradient(colors: PrismRingView.rainbow),
            center: .center,
            startAngle: .degrees(start),
            endAngle: .degrees(start + 360)
        )
    }

    private func band(_ diameter: CGFloat, _ width: CGFloat) -> some View {
        Circle()
            .stroke(colors, lineWidth: width)
            .frame(width: diameter, height: diameter)
    }

    /// The colored light on the table below, which leans toward the direction
    private var spill: some View {
        let radians: Double = gleam * Double.pi / 180
        let lean: Double = 11 * reach
        let rest: Double = 9 * (1 - reach) * (1 - full)
        let x = CGFloat(cos(radians) * lean)
        let y = CGFloat(sin(radians) * lean + rest)

        return band(100, 16)
            .blur(radius: 12)
            .opacity(0.8)
            .offset(x: x, y: y)
    }

    private var ripples: some View {
        let progress: Double = (time / 1.3).truncatingRemainder(dividingBy: 1)
        let side = CGFloat(106 + progress * 30)

        return band(side, 2)
            .opacity((1 - progress) * full)
    }

    private var dish: some View {
        Circle()
            .fill(Color.white.opacity(isLive ? 0.20 : 0.55))
            .frame(width: 106, height: 106)
    }

    /// The soft colored light along the inside of the edge
    private var inside: some View {
        let width: CGFloat = max(thickness * 0.6, 6)

        return band(94 - width / 2, width)
            .blur(radius: 6)
            .frame(width: 96, height: 96)
            .clipShape(Circle())
    }

    private var rim: some View {
        ZStack {
            band(105, 2.5)
            band(98, 1.5)
            Circle()
                .stroke(Color.white.opacity(0.9), lineWidth: 1)
                .frame(width: 101.5, height: 101.5)
            Circle()
                .stroke(Color.white.opacity(0.7), lineWidth: 0.8)
                .frame(width: 95, height: 95)
        }
    }

    private var shine: some View {
        let arc: Double = 60 + full * 299

        return ZStack {
            gleamArc(length: arc, diameter: 100, width: 9)
                .blur(radius: 4)
            gleamArc(length: arc * 0.6, diameter: 101.5, width: 3)
        }
        .opacity(0.45 + 0.55 * max(reach, full))
    }

    private func gleamArc(length: Double, diameter: CGFloat, width: CGFloat) -> some View {
        GleamArc(center: gleam, length: length)
            .stroke(Color.white, style: StrokeStyle(lineWidth: width, lineCap: .round))
            .frame(width: diameter, height: diameter)
    }
}

/// An arc drawn at its angle, so that the view itself never has to be turned
private struct GleamArc: Shape {
    let center: Double
    let length: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: rect.width / 2,
            startAngle: .degrees(center - length / 2),
            endAngle: .degrees(center + length / 2),
            clockwise: false
        )
        return path
    }
}
