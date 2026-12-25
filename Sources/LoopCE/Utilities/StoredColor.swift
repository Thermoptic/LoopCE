//
//  StoredColor.swift
//  LoopCE
//

import SwiftUI

/// SwiftUI's Color can't be saved or read back on Catalina.
struct StoredColor: Codable, Equatable {
    var red: Double
    var green: Double
    var blue: Double

    init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    init(_ color: NSColor) {
        let rgb = color.usingColorSpace(.sRGB) ?? NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
        self.init(red: Double(rgb.redComponent), green: Double(rgb.greenComponent), blue: Double(rgb.blueComponent))
    }

    var nsColor: NSColor {
        NSColor(srgbRed: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: 1)
    }
}

enum LoopAccent {
    static var primary: NSColor {
        primary(for: Defaults[.theme])
    }

    static var secondary: NSColor {
        secondary(for: Defaults[.theme])
    }

    static func primary(for theme: Theme) -> NSColor {
        if theme != .standard { return theme.primary }
        return Defaults[.useSystemAccentColor] ? NSColor.controlAccentColor : Defaults[.customAccentColor].nsColor
    }

    static func secondary(for theme: Theme) -> NSColor {
        if theme != .standard { return theme.secondary }
        guard Defaults[.useGradient] else { return primary(for: theme) }
        if Defaults[.useSystemAccentColor] {
            return NSColor.controlAccentColor.blended(withFraction: 0.5, of: .black) ?? NSColor.controlAccentColor
        }
        return Defaults[.gradientColor].nsColor
    }
}
