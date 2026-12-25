//
//  ThemeSupport.swift
//  LoopCE
//
//  What the themes share. Types are stated everywhere, because Swift 5.4 gives up on longer expressions.
//

import Combine
import SwiftUI

enum Theme: Int, Codable, CaseIterable, Identifiable {
    case standard = 0
    case dusk = 1
    case porcelain = 2
    case ember = 3

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .standard: return "Standard"
        case .dusk: return "Dusk"
        case .porcelain: return "Porcelain"
        case .ember: return "Ember"
        }
    }

    /// The first color of the preview's border and of the center icons
    var primary: NSColor {
        switch self {
        case .standard: return NSColor.controlAccentColor
        case .dusk: return ThemeColor.make(0.45, 0.84, 0.98)
        case .porcelain: return ThemeColor.make(0.36, 0.72, 0.72)
        case .ember: return ThemeColor.make(0.97, 0.77, 0.25)
        }
    }

    var secondary: NSColor {
        switch self {
        case .standard: return NSColor.controlAccentColor
        case .dusk: return ThemeColor.make(0.91, 0.44, 0.25)
        case .porcelain: return ThemeColor.make(0.93, 0.52, 0.42)
        case .ember: return ThemeColor.make(0.90, 0.30, 0.24)
        }
    }

    /// Laid faintly over the blur of the preview window
    var previewWash: NSColor {
        switch self {
        case .standard: return NSColor.clear
        case .dusk: return ThemeColor.make(0.47, 0.20, 0.30).withAlphaComponent(0.22)
        case .porcelain: return NSColor.white.withAlphaComponent(0.20)
        case .ember: return ThemeColor.make(0.17, 0.18, 0.21).withAlphaComponent(0.40)
        }
    }

    /// The center dot of the radial menu
    var dotColor: Color {
        switch self {
        case .standard: return Color.blue
        case .dusk: return DuskColors.blue
        case .porcelain: return Color(red: 0.93, green: 0.52, blue: 0.42)
        case .ember: return Color(red: 0.95, green: 0.55, blue: 0.22)
        }
    }
}

enum ThemeColor {
    static func make(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> NSColor {
        NSColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }
}

enum ThemeAnimation {
    static let frameTime: Double = 1.0 / 60.0

    /// Only runs while a view that listens to it is on screen
    static let frames = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    /// The part of the remaining way to cover in one frame: most of it in a quarter of a second
    static let ease: Double = 1 - exp(-12.0 / 60.0)

    /// The shortest way around, between -180 and 180 degrees
    static func turn(from: Double, to: Double) -> Double {
        let difference: Double = (to - from).truncatingRemainder(dividingBy: 360)
        if difference > 180 { return difference - 360 }
        if difference < -180 { return difference + 360 }
        return difference
    }
}

/// An arc with round ends around a point, with its colors following along it
struct ThemeArc: View {
    let center: Double
    let length: Double
    let diameter: CGFloat
    let width: CGFloat
    let colors: [Color]

    var body: some View {
        Circle()
            .trim(from: 0, to: CGFloat(length / 360))
            .stroke(
                AngularGradient(
                    gradient: Gradient(colors: colors),
                    center: .center,
                    startAngle: .degrees(0),
                    endAngle: .degrees(length)
                ),
                style: StrokeStyle(lineWidth: width, lineCap: .round)
            )
            .frame(width: diameter, height: diameter)
            .rotationEffect(.degrees(center - length / 2))
    }
}
