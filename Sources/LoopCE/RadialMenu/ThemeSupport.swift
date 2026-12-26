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
    case mint = 4
    case sunset = 5
    case tangerine = 6
    case frost = 7
    case wheel = 8
    case orb = 9
    case prism = 10

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .standard: return "Standard"
        case .dusk: return "Dusk"
        case .porcelain: return "Porcelain"
        case .ember: return "Ember"
        case .mint: return "Mint"
        case .sunset: return "Sunset"
        case .tangerine: return "Tangerine"
        case .frost: return "Frost"
        case .wheel: return "Wheel"
        case .orb: return "Orb"
        case .prism: return "Prism"
        }
    }

    /// The first color of the preview's border and of the center icons
    var primary: NSColor {
        switch self {
        case .standard: return NSColor.controlAccentColor
        case .dusk: return ThemeColor.make(0.45, 0.84, 0.98)
        case .porcelain: return ThemeColor.make(0.36, 0.72, 0.72)
        case .ember: return ThemeColor.make(0.97, 0.77, 0.25)
        case .mint: return ThemeColor.make(0.68, 0.83, 0.78)
        case .sunset: return ThemeColor.make(0.95, 0.64, 0.50)
        case .tangerine: return ThemeColor.make(0.95, 0.57, 0.27)
        case .frost: return ThemeColor.make(0.94, 0.955, 0.96)
        case .wheel: return ThemeColor.make(0.55, 0.32, 0.92)
        case .orb: return ThemeColor.make(0.60, 0.80, 0.90)
        case .prism: return ThemeColor.make(0.45, 0.80, 1.00)
        }
    }

    var secondary: NSColor {
        switch self {
        case .standard: return NSColor.controlAccentColor
        case .dusk: return ThemeColor.make(0.91, 0.44, 0.25)
        case .porcelain: return ThemeColor.make(0.93, 0.52, 0.42)
        case .ember: return ThemeColor.make(0.90, 0.30, 0.24)
        case .mint: return ThemeColor.make(0.35, 0.64, 0.55)
        case .sunset: return ThemeColor.make(0.91, 0.28, 0.60)
        case .tangerine: return ThemeColor.make(0.84, 0.33, 0.17)
        case .frost: return ThemeColor.make(0.62, 0.70, 0.73)
        case .wheel: return ThemeColor.make(0.89, 0.45, 0.29)
        case .orb: return ThemeColor.make(0.96, 0.52, 0.22)
        case .prism: return ThemeColor.make(1.00, 0.55, 0.90)
        }
    }

    /// Laid faintly over the blur of the preview window
    var previewWash: NSColor {
        switch self {
        case .standard: return NSColor.clear
        case .dusk: return ThemeColor.make(0.47, 0.20, 0.30).withAlphaComponent(0.22)
        case .porcelain: return NSColor.white.withAlphaComponent(0.20)
        case .ember: return ThemeColor.make(0.17, 0.18, 0.21).withAlphaComponent(0.40)
        case .mint: return ThemeColor.make(0.68, 0.83, 0.78).withAlphaComponent(0.20)
        case .sunset: return ThemeColor.make(0.93, 0.45, 0.52).withAlphaComponent(0.22)
        case .tangerine: return ThemeColor.make(0.95, 0.55, 0.25).withAlphaComponent(0.18)
        case .frost: return NSColor.white.withAlphaComponent(0.25)
        case .wheel: return ThemeColor.make(0.24, 0.25, 0.28).withAlphaComponent(0.40)
        case .orb: return ThemeColor.make(0.85, 0.50, 0.68).withAlphaComponent(0.20)
        case .prism: return ThemeColor.make(0.75, 0.78, 1.00).withAlphaComponent(0.18)
        }
    }

    /// The center dot of the radial menu
    var dotColor: Color {
        switch self {
        case .standard: return Color(LoopAccent.primary(for: .standard))
        case .dusk: return DuskColors.blue
        case .porcelain: return Color(red: 0.93, green: 0.52, blue: 0.42)
        case .ember: return Color(red: 0.95, green: 0.55, blue: 0.22)
        case .mint: return Color(red: 0.16, green: 0.42, blue: 0.33)
        case .sunset: return Color.white
        case .tangerine: return Color(red: 0.90, green: 0.43, blue: 0.20)
        case .frost: return Color(red: 0.36, green: 0.40, blue: 0.42)
        case .wheel: return Color.white
        case .orb: return Color.white
        case .prism: return Color(red: 0.55, green: 0.45, blue: 0.95)
        }
    }
}

/// Set for the theme tiles that shouldn't move
private struct ThemeIsStillKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var themeIsStill: Bool {
        get { self[ThemeIsStillKey.self] }
        set { self[ThemeIsStillKey.self] = newValue }
    }
}

enum ThemeColor {
    static func make(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> NSColor {
        NSColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }
}

enum ThemeAnimation {
    static let frameTime: Double = 1.0 / 60.0

    /// Only runs while a view that listens to it is on screen.
    /// Every listener gets a timer of its own: on Catalina a shared one may not start again after it has stopped.
    static let frames: AnyPublisher<Date, Never> = Deferred { () -> Publishers.Autoconnect<Timer.TimerPublisher> in
        Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()
    }
    .eraseToAnyPublisher()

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
