//
//  SettingsView.swift
//  LoopCE
//
//  Replaces upstream's settings window, which is built on Luminare (macOS 13).
//

import SwiftUI

/// A page of the settings window, as listed in the sidebar
private struct SettingsTab: Identifiable {
    let id: Int
    let title: String
    let symbol: String
    let color: Color

    static let all: [SettingsTab] = [
        SettingsTab(id: 0, title: "Keybinds", symbol: "⌘", color: Color(red: 0.25, green: 0.52, blue: 0.96)),
        SettingsTab(id: 1, title: "Placements", symbol: "▦", color: Color(red: 0.20, green: 0.68, blue: 0.52)),
        SettingsTab(id: 2, title: "Behavior", symbol: "✦", color: Color(red: 0.95, green: 0.55, blue: 0.22)),
        SettingsTab(id: 3, title: "Appearance", symbol: "◐", color: Color(red: 0.66, green: 0.38, blue: 0.86)),
        SettingsTab(id: 4, title: "Themes", symbol: "✿", color: Color(red: 0.18, green: 0.66, blue: 0.80)),
        SettingsTab(id: 5, title: "Advanced", symbol: "≡", color: Color(red: 0.48, green: 0.51, blue: 0.56)),
        SettingsTab(id: 6, title: "About", symbol: "i", color: Color(red: 0.90, green: 0.33, blue: 0.45))
    ]
}

struct SettingsView: View {
    @State private var tab: Int
    @ObservedObject private var accessibility = AccessibilityManager.shared

    init(tab: Int = 0) {
        _tab = State(initialValue: tab)
    }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            detail
        }
        .frame(minWidth: 760, maxWidth: .infinity, minHeight: 480, maxHeight: .infinity)
        .background(Color(Palette.window))
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(SettingsTab.all) { item in
                self.sidebarButton(item)
            }
            Spacer()
            Text("LoopCE \(Bundle.main.appVersion ?? "dev")")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.leading, 8)
        }
        .padding(10)
        .frame(width: 176)
        .frame(maxHeight: .infinity)
        .background(Color(Palette.sidebar))
    }

    private func sidebarButton(_ item: SettingsTab) -> some View {
        let isSelected = item.id == tab

        return Button(action: {
            KeyRecorder.shared.cancel()
            self.tab = item.id
        }, label: {
            HStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 6).fill(item.color)
                    Text(item.symbol)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 22, height: 22)

                Text(item.title)
                    .foregroundColor(Color.primary)
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(RoundedRectangle(cornerRadius: 7).fill(isSelected ? Color(Palette.selected) : Color.clear))
            .contentShape(Rectangle())
        })
        .buttonStyle(PlainButtonStyle())
    }

    private var detail: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(SettingsTab.all[tab].title)
                .font(.system(size: 22, weight: .bold))
                .padding(.top, 18)
                .padding(.horizontal, 24)

            if !accessibility.isTrusted {
                HStack {
                    Text("LoopCE needs the Accessibility permission to move windows.")
                    Spacer()
                    Button("Open System Preferences") { AccessibilityManager.openSystemPreferences() }
                }
                .padding(12)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.orange.opacity(0.25)))
                .padding(.horizontal, 24)
            }

            page
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .toggleStyle(SwitchRowStyle())
    }

    private var page: some View {
        ZStack {
            if tab == 0 { KeybindsSettingsView() }
            if tab == 1 { PlacementsSettingsView() }
            if tab == 2 { BehaviorSettingsView() }
            if tab == 3 { AppearanceSettingsView() }
            if tab == 4 { ThemesSettingsView() }
            if tab == 5 { AdvancedSettingsView() }
            if tab == 6 { AboutSettingsView() }
        }
    }
}

struct BehaviorSettingsView: View {
    @State private var launchAtLogin = LoginItem.isEnabled
    @Default(.hideMenuBarIcon) private var hideMenuBarIcon
    @Default(.showDockIcon) private var showDockIcon
    @Default(.animationConfiguration) private var animationConfiguration
    @Default(.windowSnapping) private var windowSnapping
    @Default(.restoreWindowFrameOnDrag) private var restoreWindowFrameOnDrag
    @Default(.useScreenWithCursor) private var useScreenWithCursor
    @Default(.moveCursorWithWindow) private var moveCursorWithWindow
    @Default(.resizeWindowUnderCursor) private var resizeWindowUnderCursor
    @Default(.focusWindowOnResize) private var focusWindowOnResize
    @Default(.enablePadding) private var enablePadding
    @Default(.maximizeFillsFreeSpace) private var maximizeFillsFreeSpace
    @Default(.padding) private var padding

    var body: some View {
        SettingsPage {
            SettingsSection("General") {
                Toggle("Launch at login", isOn: Binding(
                    get: { self.launchAtLogin },
                    set: {
                        LoginItem.setEnabled($0)
                        self.launchAtLogin = LoginItem.isEnabled
                    }
                ))
                Toggle("Show icon in the Dock", isOn: $showDockIcon)
                Toggle("Hide menu bar icon", isOn: $hideMenuBarIcon)
                if hideMenuBarIcon {
                    HintText("Open LoopCE again from Finder or Launchpad to get back to this window.")
                }
                Picker("Animation speed", selection: $animationConfiguration) {
                    ForEach(AnimationConfiguration.allCases) { Text($0.name).tag($0) }
                }
                .pickerStyle(SegmentedPickerStyle())
                .frame(width: 340)
            }

            SettingsSection("Windows") {
                Toggle("Snap windows dragged to a screen edge", isOn: $windowSnapping)
                Toggle("Restore the window's original size when it is dragged", isOn: $restoreWindowFrameOnDrag)
                Toggle("Maximize only fills the free space", isOn: $maximizeFillsFreeSpace)
                HintText("Maximize takes the largest area that no other window covers. Without one it fills the screen.")
            }

            SettingsSection("Cursor") {
                Toggle("Use the screen the cursor is on", isOn: $useScreenWithCursor)
                Toggle("Resize the window under the cursor", isOn: $resizeWindowUnderCursor)
                Toggle("Focus the window when it is resized", isOn: $focusWindowOnResize)
                Toggle("Move the cursor with the window", isOn: $moveCursorWithWindow)
            }

            SettingsSection("Padding") {
                Toggle("Leave a gap around windows", isOn: $enablePadding)
                if enablePadding {
                    SliderRow(title: "All at once", value: allPadding, range: 0 ... 100)
                    Divider()
                    SliderRow(title: "Between windows", value: $padding.window, range: 0 ... 100)
                    SliderRow(title: "Top", value: $padding.top, range: 0 ... 200)
                    SliderRow(title: "Bottom", value: $padding.bottom, range: 0 ... 200)
                    SliderRow(title: "Left", value: $padding.left, range: 0 ... 200)
                    SliderRow(title: "Right", value: $padding.right, range: 0 ... 200)
                }
            }
        }
    }
}

extension BehaviorSettingsView {
    /// One slider for all the padding values. It shows the top one when they differ.
    private var allPadding: Binding<CGFloat> {
        let current = $padding
        return Binding(
            get: { current.wrappedValue.top },
            set: { value in
                var changed = current.wrappedValue
                guard value != changed.top else { return }
                changed.window = value
                changed.top = value
                changed.bottom = value
                changed.left = value
                changed.right = value
                current.wrappedValue = changed
            }
        )
    }
}

struct AppearanceSettingsView: View {
    @Default(.theme) private var theme
    @Default(.useSystemAccentColor) private var useSystemAccentColor
    @Default(.customAccentColor) private var customAccentColor
    @Default(.useGradient) private var useGradient
    @Default(.gradientColor) private var gradientColor
    @Default(.radialMenuVisibility) private var radialMenuVisibility
    @Default(.radialMenuCornerRadius) private var radialMenuCornerRadius
    @Default(.radialMenuThickness) private var radialMenuThickness
    @Default(.radialMenuDotRadius) private var radialMenuDotRadius
    @Default(.previewVisibility) private var previewVisibility
    @Default(.previewPadding) private var previewPadding
    @Default(.previewCornerRadius) private var previewCornerRadius
    @Default(.previewBorderThickness) private var previewBorderThickness

    var body: some View {
        SettingsPage {
            if theme != .standard {
                HintText("The colors and the round shape come from the theme chosen under Themes.")
            }

            if theme == .standard {
                SettingsSection("Accent color") {
                    Toggle("Use the system accent color", isOn: $useSystemAccentColor)
                    if !useSystemAccentColor {
                        Toggle("Gradient", isOn: $useGradient)
                        HStack {
                            Text("Colors")
                            ColorWell(color: $customAccentColor).frame(width: 44, height: 24)
                            if useGradient {
                                ColorWell(color: $gradientColor).frame(width: 44, height: 24)
                            }
                        }
                    }
                }
            }

            SettingsSection("Radial menu") {
                Toggle("Show the radial menu", isOn: $radialMenuVisibility)
                if radialMenuVisibility {
                    if theme == .standard {
                        SliderRow(title: "Corner radius", value: $radialMenuCornerRadius, range: 30 ... 50)
                    }
                    SliderRow(title: "Thickness", value: $radialMenuThickness, range: 10 ... 34)
                    SliderRow(title: "Center dot radius", value: $radialMenuDotRadius, range: 2 ... 25)
                    RadialMenuView(window: nil, startingAction: WindowAction(.rightHalf), isExample: true)
                        // The glow may reach outside this without taking up room in the page
                        .frame(width: 160, height: 160)
                        .padding(.leading, 170)
                }
            }

            SettingsSection("Preview") {
                Toggle("Show a preview before the window is moved", isOn: $previewVisibility)
                if previewVisibility {
                    SliderRow(title: "Padding", value: $previewPadding, range: 0 ... 20)
                    SliderRow(title: "Corner radius", value: $previewCornerRadius, range: 0 ... 20)
                    SliderRow(title: "Border thickness", value: $previewBorderThickness, range: 0 ... 10)
                } else {
                    HintText("Windows are resized directly while you choose an action.")
                }
            }
        }
    }
}

struct AdvancedSettingsView: View {
    @Default(.animateWindowResizes) private var animateWindowResizes
    @Default(.disableCursorInteraction) private var disableCursorInteraction
    @Default(.ignoreFullscreen) private var ignoreFullscreen
    @Default(.hideUntilDirectionIsChosen) private var hideUntilDirectionIsChosen
    @Default(.hapticFeedback) private var hapticFeedback
    @Default(.sizeIncrement) private var sizeIncrement
    @Default(.excludedApps) private var excludedApps

    var body: some View {
        SettingsPage {
            SettingsSection("General") {
                Toggle("Animate window resizing", isOn: $animateWindowResizes)
                Toggle("Ignore the cursor while Loop is open", isOn: $disableCursorInteraction)
                Toggle("Ignore fullscreen windows", isOn: $ignoreFullscreen)
                Toggle("Hide Loop until a direction is chosen", isOn: $hideUntilDirectionIsChosen)
                Toggle("Haptic feedback", isOn: $hapticFeedback)
                SliderRow(title: "Grow, shrink and move by", value: $sizeIncrement, range: 5 ... 50)
            }

            SettingsSection("Settings file") {
                HintText("Settings, keybinds and placements in one file, as a backup or for another Mac.")
                HStack {
                    Button("Export…") { SettingsFile.export() }
                    Button("Import…") { SettingsFile.importSettings() }
                }
            }

            SettingsSection("Excluded apps") {
                if excludedApps.isEmpty {
                    HintText("LoopCE never opens for apps in this list.")
                }
                ForEach(excludedApps, id: \.self) { url in
                    HStack {
                        Image(nsImage: NSWorkspace.shared.icon(forFile: url.path))
                            .resizable()
                            .frame(width: 20, height: 20)
                        Text(FileManager.default.displayName(atPath: url.path))
                        Spacer()
                        Button("Remove") { self.excludedApps.removeAll { $0 == url } }
                    }
                }
                Button("Add App…") { self.addApp() }
            }
        }
    }

    private func addApp() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedFileTypes = ["app"]
        panel.allowsMultipleSelection = true
        guard panel.runModal() == .OK else { return }

        for url in panel.urls where !excludedApps.contains(url) {
            excludedApps.append(url)
        }
    }
}

struct AboutSettingsView: View {
    var body: some View {
        VStack(spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage ?? NSImage())
                .resizable()
                .frame(width: 96, height: 96)
            Text("LoopCE").font(.title)
            Text("Loop Catalina Edition, version \(Bundle.main.appVersion ?? "dev")")
                .foregroundColor(.secondary)
            Text("LoopCE is an unofficial port of Loop 1.2.0 by Kai Azim (MrKai77) and contributors to macOS 10.15 Catalina. It is free software under the GNU GPL v3, without any warranty.")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: 420)
            HStack {
                Button("LoopCE on GitHub") { NSWorkspace.shared.open(Links.source) }
                Button("Original Loop") { NSWorkspace.shared.open(Links.upstream) }
            }
            HintText("Please report problems with LoopCE to the LoopCE repository, not to the original project.")
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
