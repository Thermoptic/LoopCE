//
//  DuskArcsView.swift
//  LoopCE
//
//  The moving blue and orange arcs of the Dusk theme. What they do tells what is chosen:
//  nothing: they circle slowly, always opposite each other,
//  a direction: blue points at it and a shorter orange one balances on the other side,
//  the center or maximize: they close around the menu from both sides, and breathe.
//

import Combine
import SwiftUI

/// Where the arcs are, in degrees clockwise from three o'clock.
private struct ArcMotion {
    var blue: Double = 30
    var orange: Double = 210
    var blueLength: Double = 80
    var orangeLength: Double = 80
    var time: Double = 0

    mutating func step(by seconds: Double, aim: Double?, embraces: Bool) {
        time += seconds

        // Covers most of the remaining way in a quarter of a second, whatever the distance
        let ease: Double = 1 - exp(-seconds * 12)

        if let aim = aim {
            blue += ArcMotion.turn(from: blue, to: aim) * ease
            orange += ArcMotion.turn(from: orange, to: aim + 180) * ease
            blueLength += (90 - blueLength) * ease
            orangeLength += (45 - orangeLength) * ease
        } else if embraces {
            // One breath every 1.6 seconds
            let breath: Double = sin(time * 2 * Double.pi / 1.6) * 8
            blue += ArcMotion.turn(from: blue, to: 0) * ease
            orange += ArcMotion.turn(from: orange, to: 180) * ease
            blueLength += (150 + breath - blueLength) * ease
            orangeLength += (150 + breath - orangeLength) * ease
        } else {
            // One lap every 8 seconds
            blue += 45 * seconds
            orange += ArcMotion.turn(from: orange, to: blue + 180) * ease
            blueLength += (80 - blueLength) * ease
            orangeLength += (80 - orangeLength) * ease
        }
    }

    /// The shortest way around, between -180 and 180 degrees
    private static func turn(from: Double, to: Double) -> Double {
        let difference: Double = (to - from).truncatingRemainder(dividingBy: 360)
        if difference > 180 { return difference - 360 }
        if difference < -180 { return difference + 360 }
        return difference
    }
}

struct DuskArcsView: View {
    /// The direction being aimed at, if any
    let aim: Double?
    let embraces: Bool

    @State private var motion = ArcMotion()

    // Only runs while a menu that uses it is on screen
    private static let frameTime: Double = 1.0 / 60.0
    private static let frames = Timer.publish(every: frameTime, on: .main, in: .common).autoconnect()

    // Written out, because the generated one would be private
    init(aim: Double?, embraces: Bool) {
        self.aim = aim
        self.embraces = embraces
    }

    var body: some View {
        ZStack {
            arc(at: motion.orange, length: motion.orangeLength, color: DuskColors.orange)
                .shadow(color: DuskColors.apricot.opacity(0.9), radius: 5)

            arc(at: motion.blue, length: motion.blueLength, color: DuskColors.blue)
                .shadow(color: DuskColors.blue.opacity(0.9), radius: 5)
        }
        .onReceive(DuskArcsView.frames) { _ in
            self.motion.step(by: DuskArcsView.frameTime, aim: self.aim, embraces: self.embraces)
        }
    }

    private func arc(at center: Double, length: Double, color: Color) -> some View {
        Circle()
            .trim(from: 0, to: CGFloat(length / 360))
            .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 124, height: 124)
            .rotationEffect(.degrees(center - length / 2))
    }
}
