//
//  ThemesSettingsView.swift
//  LoopCE
//
//  Every theme side by side. A click chooses one.
//

import SwiftUI

struct ThemesSettingsView: View {
    @Default(.theme) private var theme
    @State private var hovered: Theme?

    private static let columns = 4

    var body: some View {
        SettingsPage {
            HintText("Click a theme to use it. Point at one to see it move.")
            VStack(alignment: .leading, spacing: 12) {
                ForEach(0 ..< rows.count, id: \.self) { row in
                    HStack(spacing: 12) {
                        ForEach(self.rows[row]) { item in
                            self.tile(item)
                        }
                    }
                }
            }
        }
    }

    private var rows: [[Theme]] {
        let all: [Theme] = Theme.allCases
        return stride(from: 0, to: all.count, by: ThemesSettingsView.columns).map { (start: Int) -> [Theme] in
            Array(all[start ..< min(start + ThemesSettingsView.columns, all.count)])
        }
    }

    private func tile(_ item: Theme) -> some View {
        let isChosen: Bool = item == theme
        let fill: Color = isChosen ? Color.accentColor.opacity(0.16) : Color(Palette.card)
        let line: Color = isChosen ? Color.accentColor : Color(Palette.border)

        return Button(action: {
            self.theme = item
        }, label: {
            VStack(spacing: 6) {
                picture(of: item)
                    .frame(width: 112, height: 112)
                    .environment(\.themeIsStill, !isChosen && hovered != item)
                Text(item.name)
                    .font(.system(size: 12, weight: isChosen ? Font.Weight.semibold : Font.Weight.regular))
            }
            .padding(.vertical, 8)
            .frame(width: 124)
            .background(RoundedRectangle(cornerRadius: 10).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(line, lineWidth: isChosen ? 2 : 1))
            .contentShape(Rectangle())
        })
        .buttonStyle(PlainButtonStyle())
        .onHover { (inside: Bool) in
            if inside {
                self.hovered = item
            } else if self.hovered == item {
                self.hovered = nil
            }
        }
    }

    private func picture(of item: Theme) -> some View {
        // The themed drawings are larger than the standard one, and are shrunk to the same tile.
        // The standard one is left as it is, since its blur is an AppKit view that can't be scaled.
        let scale: CGFloat = item == .standard ? 1 : 0.7

        return RadialMenuView(window: nil, startingAction: WindowAction(.rightHalf), isExample: true, shownTheme: item)
            .scaleEffect(scale)
    }
}
