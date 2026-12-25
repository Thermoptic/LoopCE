//
//  StandardRingView.swift
//  LoopCE
//
//  The Standard theme: a glossy band in the accent color of macOS, in a white rim, around a white disc.
//  A white light in the band shows the direction. With nothing chosen, a soft shine goes around.
//

import Combine
import SwiftUI

struct StandardRingView: View {
    let angle: Double
    let showsSegment: Bool
    let fills: Bool
    let cornerRadius: CGFloat
    let isCircle: Bool
    let thickness: CGFloat

    @Environment(\.themeIsStill) private var isStill

    @State private var shine: Double = -90
    // Raised when the accent color is changed in System Preferences, to draw again
    @State private var revision: Int = 0

    private static let rim: CGFloat = 5.5
    private static let white = Color(red: 0.99, green: 0.99, blue: 0.99)
    private static let pearl = Color(red: 0.95, green: 0.95, blue: 0.95)

    // Written out, because the generated one would be private
    init(angle: Double, showsSegment: Bool, fills: Bool, cornerRadius: CGFloat, isCircle: Bool, thickness: CGFloat) {
        self.angle = angle
        self.showsSegment = showsSegment
        self.fills = fills
        self.cornerRadius = cornerRadius
        self.isCircle = isCircle
        self.thickness = thickness
    }

    private var innerRadius: CGFloat { max(cornerRadius - thickness, 0) }
    private var discSize: CGFloat { max(100 - 2 * thickness, 0) }

    private var colors: [Color] {
        let accent: NSColor = LoopAccent.primary(for: .standard)
        let base: NSColor = accent.usingColorSpace(.sRGB) ?? accent
        let light: NSColor = base.blended(withFraction: 0.25, of: .white) ?? base
        var dark: NSColor = base.blended(withFraction: 0.22, of: .black) ?? base
        if !Defaults[.useSystemAccentColor] && Defaults[.useGradient] {
            dark = Defaults[.gradientColor].nsColor
        }
        return [Color(light), Color(dark)]
    }

    var body: some View {
        ZStack {
            rim
            band
            glint
            light
            disc
        }
        .id(revision)
        .onReceive(NotificationCenter.default.publisher(for: NSColor.systemColorsDidChangeNotification)) { _ in
            self.revision += 1
        }
        .onReceive(ThemeAnimation.frames) { _ in
            if !self.isStill && !self.showsSegment && !self.fills {
                self.shine += 120 * ThemeAnimation.frameTime
            }
        }
    }

    private var rim: some View {
        RoundedRectangle(cornerRadius: cornerRadius + StandardRingView.rim)
            .fill(LinearGradient(
                gradient: Gradient(colors: [StandardRingView.white, StandardRingView.pearl]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: 100 + 2 * StandardRingView.rim, height: 100 + 2 * StandardRingView.rim)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius + StandardRingView.rim)
                    .strokeBorder(Color.black.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.22), radius: 6, x: 0, y: 3)
    }

    private var band: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(LinearGradient(gradient: Gradient(colors: colors), startPoint: .top, endPoint: .bottom))
            .frame(width: 100, height: 100)
            // The shadow that the rim casts into the band
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.black.opacity(0.35), lineWidth: 4)
                    .blur(radius: 3)
                    .offset(y: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }

    private var glint: some View {
        AngularGradient(
            gradient: Gradient(colors: [Color.white.opacity(0), Color.white.opacity(0.45), Color.white.opacity(0)]),
            center: .center,
            startAngle: .degrees(0),
            endAngle: .degrees(360)
        )
        .frame(width: 100, height: 100)
        .rotationEffect(.degrees(shine))
        .mask(innerBand)
        .opacity(showsSegment || fills ? 0 : 1)
    }

    private var light: some View {
        ZStack {
            Rectangle()
                .fill(Color.white)
                .opacity(fills ? 0.55 : 0)

            segment
                .opacity(showsSegment && !fills ? 0.92 : 0)
        }
        .frame(width: 100, height: 100)
        .mask(innerBand)
    }

    private var segment: some View {
        ZStack {
            if isCircle {
                DirectionSelectorCircleSegment(angle: angle, radialMenuSize: 100)
                    .fill(Color.white)
            } else {
                DirectionSelectorSquareSegment(
                    angle: angle,
                    radialMenuCornerRadius: cornerRadius,
                    radialMenuThickness: thickness
                )
            }
        }
    }

    /// The part of the band that lights up, leaving a colored edge on both sides
    private var innerBand: some View {
        RoundedRectangle(cornerRadius: max(cornerRadius - 4, 0))
            .strokeBorder(Color.black, lineWidth: max(thickness - 8, 4))
            .padding(4)
            .frame(width: 100, height: 100)
    }

    private var disc: some View {
        RoundedRectangle(cornerRadius: innerRadius)
            .fill(LinearGradient(
                gradient: Gradient(colors: [StandardRingView.white, StandardRingView.pearl]),
                startPoint: .top,
                endPoint: .bottom
            ))
            .frame(width: discSize, height: discSize)
            .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)
    }
}
