//
//  DuskRingView.swift
//  LoopCE
//
//  The radial menu in the Dusk theme: a smoky plum ring around a light disc, with orange and blue
//  arcs and a soft glow around it. The ring is as large as the standard one, so it is aimed the same way.
//

import SwiftUI

enum Theme: Int, Codable, CaseIterable, Identifiable {
    case standard = 0
    case dusk = 1

    var id: Int { rawValue }

    var name: String {
        switch self {
        case .standard: return "Standard"
        case .dusk: return "Dusk"
        }
    }
}

enum DuskColors {
    static let blue = Color(red: 0.45, green: 0.84, blue: 0.98)
    static let violet = Color(red: 0.44, green: 0.45, blue: 0.68)
    static let orange = Color(red: 0.91, green: 0.44, blue: 0.25)
    static let apricot = Color(red: 0.92, green: 0.56, blue: 0.34)
    static let smoke = Color(red: 0.39, green: 0.39, blue: 0.41)
    static let plum = Color(red: 0.47, green: 0.20, blue: 0.30)
    static let paper = Color(red: 0.96, green: 0.96, blue: 0.97)
    static let mist = Color(red: 0.87, green: 0.88, blue: 0.92)

    // The same blue and orange for AppKit, used by the preview window
    static let previewBlue = NSColor(srgbRed: 0.45, green: 0.84, blue: 0.98, alpha: 1)
    static let previewOrange = NSColor(srgbRed: 0.91, green: 0.44, blue: 0.25, alpha: 1)
}

struct DuskRingView: View {
    let angle: Double
    let showsSegment: Bool
    let fills: Bool
    let centerChosen: Bool
    let isExample: Bool
    let thickness: CGFloat

    /// Room for the arcs, the glow and the shadows around the ring
    static let canvasSize: CGFloat = 160

    private var size: CGFloat { RadialMenuView.size }
    private var discSize: CGFloat { max(size - 2 * thickness, 0) }

    var body: some View {
        ZStack {
            glow
            arcs
            ring
            highlight
            knob
            disc
        }
    }

    private var glow: some View {
        ZStack {
            spot(DuskColors.orange).offset(x: -22, y: 26)
            spot(DuskColors.blue).offset(x: 28, y: 18)
        }
    }

    private func spot(_ color: Color) -> some View {
        Circle()
            .fill(RadialGradient(
                gradient: Gradient(colors: [color.opacity(0.55), color.opacity(0)]),
                center: .center,
                startRadius: 0,
                endRadius: 40
            ))
            .frame(width: 80, height: 80)
    }

    private var arcs: some View {
        ZStack {
            // The pale track, open at the top and bottom
            arc(from: 0.255, to: 0.745, color: Color.white.opacity(0.4))
            arc(from: 0, to: 0.49, color: Color.white.opacity(0.4))
                .rotationEffect(.degrees(-88))

            DuskArcsView(aim: aim, embraces: embraces)
        }
    }

    /// Where the arcs point. The picture in Settings has nothing to aim at, and shows them circling.
    private var aim: Double? {
        !isExample && showsSegment && !fills ? angle : nil
    }

    private var embraces: Bool {
        !isExample && (fills || centerChosen)
    }

    private func arc(from start: CGFloat, to end: CGFloat, color: Color) -> some View {
        Circle()
            .trim(from: start, to: end)
            .stroke(color, style: StrokeStyle(lineWidth: 4, lineCap: .round))
            .frame(width: 124, height: 124)
    }

    private var ring: some View {
        Circle()
            .strokeBorder(
                LinearGradient(
                    gradient: Gradient(colors: [DuskColors.smoke, DuskColors.plum]),
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: thickness
            )
            .frame(width: size, height: size)
            .opacity(0.93)
            .shadow(color: Color.black.opacity(0.35), radius: 9, x: 0, y: 6)
    }

    private var highlight: some View {
        LinearGradient(
            gradient: Gradient(colors: [DuskColors.blue, DuskColors.violet, DuskColors.orange]),
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )
        .frame(width: size, height: size)
        .mask(
            ZStack {
                Rectangle().opacity(fills ? 1 : 0)
                DirectionSelectorCircleSegment(angle: angle, radialMenuSize: size)
                    .opacity(showsSegment ? 1 : 0)
            }
        )
        .mask(Circle().strokeBorder(Color.black, lineWidth: thickness))
        .shadow(color: DuskColors.blue.opacity(0.6), radius: 6)
    }

    /// The small white dot that shows where the ring is pointing
    private var knob: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 6, height: 6)
            .shadow(color: Color.white, radius: 3)
            .offset(x: size / 2 - thickness / 2)
            .rotationEffect(.degrees(angle))
            .opacity(showsSegment && !fills ? 1 : 0)
    }

    private var disc: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: DuskColors.paper, location: 0),
                        .init(color: DuskColors.paper, location: 0.5),
                        .init(color: DuskColors.mist, location: 0.5),
                        .init(color: DuskColors.mist, location: 1)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .opacity(0.96)
                .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 2)

            Circle()
                .fill(DuskColors.paper)
                .frame(width: discSize * 0.5, height: discSize * 0.5)
                .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 3)

            if discSize >= 30 {
                Chevron()
                    .stroke(Color.gray.opacity(0.45), lineWidth: 1.5)
                    .frame(width: 12, height: 4)
                    .offset(y: -discSize * 0.37)
                Chevron()
                    .stroke(Color.white, lineWidth: 1.5)
                    .frame(width: 12, height: 4)
                    .rotationEffect(.degrees(180))
                    .offset(y: discSize * 0.37)
            }
        }
        .frame(width: discSize, height: discSize)
    }
}

private struct Chevron: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}
