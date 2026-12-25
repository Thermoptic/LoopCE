//
//  FrostRingView.swift
//  LoopCE
//
//  The Frost theme: a frosted white ring in eight pieces, one for each direction.
//  Nothing chosen: a slow wave lifts the pieces in turn. A direction: that piece slides out.
//  Center or maximize: they all move out and breathe.
//

import Combine
import SwiftUI

struct FrostRingView: View {
    let aim: Double?
    let embraces: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    /// How far out each piece is, starting to the right and going clockwise
    @State private var lifts: [Double] = Array(repeating: 0, count: 8)
    @State private var time: Double = 0

    private static let snow = Color(red: 0.94, green: 0.955, blue: 0.96)
    private static let ice = Color(red: 0.80, green: 0.84, blue: 0.85)
    private static let slate = Color(red: 0.62, green: 0.70, blue: 0.73)

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool, thickness: CGFloat) {
        self.aim = aim
        self.embraces = embraces
        self.thickness = thickness
    }

    var body: some View {
        ZStack {
            backdrop
            pieces
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill { self.step() }
        }
    }

    private func step() {
        time += ThemeAnimation.frameTime

        var next: [Double] = lifts
        for index in 0 ..< next.count {
            let angle: Double = Double(index) * 45
            var target: Double = 0

            if let aim = aim {
                let away: Double = abs(ThemeAnimation.turn(from: aim, to: angle))
                target = away < 22.5 ? 8 : 0
            } else if embraces {
                let breath: Double = sin(time * 2 * Double.pi / 1.8)
                target = 5 + breath * 2
            } else {
                // The wave goes round once every three seconds
                let phase: Double = time * 2 * Double.pi / 3 - angle * Double.pi / 180
                target = max(sin(phase), 0) * 3.5
            }

            next[index] += (target - next[index]) * ThemeAnimation.ease
        }
        lifts = next
    }

    private var backdrop: some View {
        Circle()
            .fill(LinearGradient(
                gradient: Gradient(colors: [FrostRingView.ice, FrostRingView.snow]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: max(100 - 2 * thickness, 0) + 6, height: max(100 - 2 * thickness, 0) + 6)
            .shadow(color: Color.black.opacity(0.18), radius: 5, x: 0, y: 3)
    }

    private var pieces: some View {
        ZStack {
            ForEach(0 ..< 8, id: \.self) { index in
                self.piece(index)
            }
        }
    }

    private func piece(_ index: Int) -> some View {
        let angle: Double = Double(index) * 45
        let lift: Double = lifts[index]
        let radians: Double = angle * Double.pi / 180
        let x = CGFloat(cos(radians) * lift)
        let y = CGFloat(sin(radians) * lift)
        // How much of the way out it is, which makes it whiter and throws a longer shadow
        let raised: Double = min(lift / 8, 1)

        return RingPiece(angle: angle, width: 42.5, innerRadius: max(50 - thickness, 6), outerRadius: 56)
            .fill(LinearGradient(
                gradient: Gradient(colors: [FrostRingView.snow, FrostRingView.ice]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .overlay(
                RingPiece(angle: angle, width: 42.5, innerRadius: max(50 - thickness, 6), outerRadius: 56)
                    .fill(Color.white.opacity(raised * 0.7))
            )
            .shadow(color: FrostRingView.slate.opacity(0.8), radius: CGFloat(3 + raised * 5), x: 0, y: CGFloat(2 + raised * 4))
            .offset(x: x, y: y)
    }
}

private struct RingPiece: Shape {
    let angle: Double
    let width: Double
    let innerRadius: CGFloat
    let outerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        let middle = CGPoint(x: rect.midX, y: rect.midY)
        let start = Angle(degrees: angle - width / 2)
        let end = Angle(degrees: angle + width / 2)

        var path = Path()
        path.addArc(center: middle, radius: outerRadius, startAngle: start, endAngle: end, clockwise: false)
        path.addArc(center: middle, radius: innerRadius, startAngle: end, endAngle: start, clockwise: true)
        path.closeSubpath()
        return path
    }
}
