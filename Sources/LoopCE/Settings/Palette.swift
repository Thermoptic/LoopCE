//
//  Palette.swift
//  LoopCE
//
//  The colors of the settings window: warm light grays, and the matching grays in dark mode.
//

import SwiftUI

enum Palette {
    static let window: NSColor = dynamic(light: 0xEDEAE9, dark: 0x2A2827)
    static let sidebar: NSColor = dynamic(light: 0xE9E6E5, dark: 0x252322)
    static let card: NSColor = dynamic(light: 0xF7F6F5, dark: 0x34312F)
    static let border: NSColor = dynamic(light: 0xE1DEDD, dark: 0x45413F)
    static let selected: NSColor = dynamic(light: 0xFFFFFF, dark: 0x494543)

    private static func dynamic(light: Int, dark: Int) -> NSColor {
        NSColor(name: nil) { (appearance: NSAppearance) -> NSColor in
            let isDark: Bool = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return make(isDark ? dark : light)
        }
    }

    private static func make(_ hex: Int) -> NSColor {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        return NSColor(srgbRed: red, green: green, blue: blue, alpha: 1)
    }
}
