//
//  SettingsFile.swift
//  LoopCE
//
//  Saves all settings, keybinds and placements to a file, and reads them back.
//

import Cocoa

enum SettingsFile {
    private static let fileType = "loopce"
    private static let format = "LoopCE settings"

    /// Everything that goes in the file. A new setting has to be added here too.
    private static let keys: [Defaults.Keys] = [
        Defaults.Keys.theme, Defaults.Keys.showDockIcon, Defaults.Keys.hideMenuBarIcon,
        Defaults.Keys.useSystemAccentColor, Defaults.Keys.customAccentColor,
        Defaults.Keys.useGradient, Defaults.Keys.gradientColor,
        Defaults.Keys.radialMenuVisibility, Defaults.Keys.radialMenuCornerRadius,
        Defaults.Keys.radialMenuThickness, Defaults.Keys.radialMenuDotRadius,
        Defaults.Keys.previewVisibility, Defaults.Keys.previewPadding,
        Defaults.Keys.previewCornerRadius, Defaults.Keys.previewBorderThickness,
        Defaults.Keys.animationConfiguration, Defaults.Keys.windowSnapping,
        Defaults.Keys.restoreWindowFrameOnDrag, Defaults.Keys.maximizeFillsFreeSpace,
        Defaults.Keys.enablePadding, Defaults.Keys.padding,
        Defaults.Keys.reservedArea, Defaults.Keys.keepWindowsOutOfReservedArea,
        Defaults.Keys.useScreenWithCursor, Defaults.Keys.moveCursorWithWindow,
        Defaults.Keys.resizeWindowUnderCursor, Defaults.Keys.focusWindowOnResize,
        Defaults.Keys.triggerKey, Defaults.Keys.triggerDelay,
        Defaults.Keys.doubleClickToTrigger, Defaults.Keys.middleClickTriggersLoop,
        Defaults.Keys.keybinds, Defaults.Keys.animateWindowResizes,
        Defaults.Keys.disableCursorInteraction, Defaults.Keys.ignoreFullscreen,
        Defaults.Keys.hideUntilDirectionIsChosen, Defaults.Keys.hapticFeedback,
        Defaults.Keys.excludedApps, Defaults.Keys.sizeIncrement,
        Defaults.Keys.paddingMinimumScreenSize, Defaults.Keys.snapThreshold,
        Defaults.Keys.radialMenuTop, Defaults.Keys.radialMenuTopRight,
        Defaults.Keys.radialMenuRight, Defaults.Keys.radialMenuBottomRight,
        Defaults.Keys.radialMenuBottom, Defaults.Keys.radialMenuBottomLeft,
        Defaults.Keys.radialMenuLeft, Defaults.Keys.radialMenuTopLeft,
        Defaults.Keys.radialMenuCenter
    ]

    static func export() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "LoopCE settings.\(fileType)"
        panel.allowedFileTypes = [fileType]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        // Settings that were never changed aren't stored, and are left out
        var settings: [String: Any] = [:]
        for key in keys {
            settings[key.name] = DefaultsStore.shared.stored(key.name)
        }

        do {
            let data = try PropertyListSerialization.data(
                fromPropertyList: ["format": format, "settings": settings],
                format: .xml,
                options: 0
            )
            try data.write(to: url)
        } catch {
            show("The settings couldn't be saved.", error.localizedDescription)
        }
    }

    static func importSettings() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = [fileType]
        guard panel.runModal() == .OK, let url = panel.url else { return }

        guard
            let data = try? Data(contentsOf: url),
            let file = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil))
            as? [String: Any],
            file["format"] as? String == format,
            let settings = file["settings"] as? [String: Any],
            // Nothing is changed unless every value in the file can be used
            keys.allSatisfy({ key in settings[key.name].map { key.accepts($0) } ?? true })
        else {
            show("This file can't be imported.", "It isn't a LoopCE settings file, or it is damaged.")
            return
        }

        let alert = NSAlert()
        alert.messageText = "Replace your settings?"
        alert.informativeText = "All settings, keybinds and placements are replaced by the ones in the file."
        alert.addButton(withTitle: "Replace")
        alert.addButton(withTitle: "Cancel")
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        DefaultsStore.shared.replace(keys, with: settings)
    }

    private static func show(_ title: String, _ text: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.runModal()
    }
}
