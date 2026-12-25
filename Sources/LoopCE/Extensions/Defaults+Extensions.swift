//
//  Defaults+Extensions.swift
//  Loop
//
//  Created by Kai Azim on 2023-06-14.
//

import SwiftUI

// Add variables for default values (which are stored even then the app is closed)
extension Defaults.Keys {
    // App
    static let showDockIcon = Key<Bool>("showDockIcon", default: false)

    static let theme = Key<Theme>("theme", default: .standard)

    // Accent Color
    static let useSystemAccentColor = Key<Bool>("useSystemAccentColor", default: true)
    static let customAccentColor = Key<StoredColor>("customAccentColor", default: StoredColor(red: 0.2, green: 0.5, blue: 1))
    static let useGradient = Key<Bool>("useGradient", default: true)
    static let gradientColor = Key<StoredColor>("gradientColor", default: StoredColor(red: 0.5, green: 0.2, blue: 0.9))

    // Radial Menu
    static let radialMenuVisibility = Key<Bool>("radialMenuVisibility", default: true)
    static let radialMenuCornerRadius = Key<CGFloat>("radialMenuCornerRadius", default: 50)
    static let radialMenuThickness = Key<CGFloat>("radialMenuThickness", default: 22)

    static let radialMenuDotRadius = Key<CGFloat>("radialMenuDotRadius", default: 8)

    // Preview
    static let previewVisibility = Key<Bool>("previewVisibility", default: true)
    static let previewPadding = Key<CGFloat>("previewPadding", default: 10)
    static let previewCornerRadius = Key<CGFloat>("previewCornerRadius", default: 10)
    static let previewBorderThickness = Key<CGFloat>("previewBorderThickness", default: 5)

    // Behavior
    static let hideMenuBarIcon = Key<Bool>("hideMenuBarIcon", default: false)
    static let animationConfiguration = Key<AnimationConfiguration>("animationConfiguration", default: .fast)
    static let windowSnapping = Key<Bool>("windowSnapping", default: false)
    static let restoreWindowFrameOnDrag = Key<Bool>("restoreWindowFrameOnDrag", default: false)
    static let maximizeFillsFreeSpace = Key<Bool>("maximizeFillsFreeSpace", default: false)
    static let enablePadding = Key<Bool>("enablePadding", default: false)
    static let padding = Key<PaddingModel>("padding", default: .zero)
    static let reservedArea = Key<ReservedArea>("reservedArea", default: .zero)
    static let keepWindowsOutOfReservedArea = Key<Bool>("keepWindowsOutOfReservedArea", default: true)
    static let useScreenWithCursor = Key<Bool>("useScreenWithCursor", default: true)
    static let moveCursorWithWindow = Key<Bool>("moveCursorWithWindow", default: false)
    static let resizeWindowUnderCursor = Key<Bool>("resizeWindowUnderCursor", default: false)
    static let focusWindowOnResize = Key<Bool>("focusWindowOnResize", default: true)

    // Keybinds
    static let triggerKey = Key<Set<CGKeyCode>>("trigger", default: [.kVK_Function])
    static let triggerDelay = Key<Double>("triggerDelay", default: 0)
    static let doubleClickToTrigger = Key<Bool>("doubleClickToTrigger", default: false)
    static let middleClickTriggersLoop = Key<Bool>("middleClickTriggersLoop", default: false)
    static let keybinds = Key<[WindowAction]>(
        "keybinds",
        default: [
            WindowAction(.maximize, keybind: [.kVK_Space]),
            WindowAction(.center, keybind: [.kVK_Return]),
            WindowAction("Top Cycle", [
                .init(.topHalf),
                .init(.topThird),
                .init(.topTwoThirds)
            ], [.kVK_UpArrow]),
            WindowAction("Bottom Cycle", [
                .init(.bottomHalf),
                .init(.bottomThird),
                .init(.bottomTwoThirds)
            ], [.kVK_DownArrow]),
            WindowAction("Right Cycle", [
                .init(.rightHalf),
                .init(.rightThird),
                .init(.rightTwoThirds)
            ], [.kVK_RightArrow]),
            WindowAction("Left Cycle", [
                .init(.leftHalf),
                .init(.leftThird),
                .init(.leftTwoThirds)
            ], [.kVK_LeftArrow]),
            WindowAction(.topLeftQuarter, keybind: [.kVK_UpArrow, .kVK_LeftArrow]),
            WindowAction(.topRightQuarter, keybind: [.kVK_UpArrow, .kVK_RightArrow]),
            WindowAction(.bottomRightQuarter, keybind: [.kVK_DownArrow, .kVK_RightArrow]),
            WindowAction(.bottomLeftQuarter, keybind: [.kVK_DownArrow, .kVK_LeftArrow])
        ]
    )

    // Advanced
    static let animateWindowResizes = Key<Bool>("animateWindowResizes", default: false)
    static let disableCursorInteraction = Key<Bool>("disableCursorInteraction", default: false)
    static let ignoreFullscreen = Key<Bool>("ignoreFullscreen", default: false)
    static let hideUntilDirectionIsChosen = Key<Bool>("hideUntilDirectionIsChosen", default: false)
    static let hapticFeedback = Key<Bool>("hapticFeedback", default: true)

    static let excludedApps = Key<[URL]>("excludedApps", default: [])
    static let sizeIncrement = Key<CGFloat>("sizeIncrement", default: 20)
}

// MARK: - Extra Advanced

extension Defaults.Keys {
    /// Adjust with `defaults write com.thermoptic.LoopCE paddingMinimumScreenSize -float x`
    /// Reset with `defaults delete com.thermoptic.LoopCE paddingMinimumScreenSize`
    static let paddingMinimumScreenSize = Key<CGFloat>("paddingMinimumScreenSize", default: 0)

    /// Adjust with `defaults write com.thermoptic.LoopCE snapThreshold -float x`
    /// Reset with `defaults delete com.thermoptic.LoopCE snapThreshold`
    static let snapThreshold = Key<CGFloat>("snapThreshold", default: 2)

    // Radial Menu
    // It is not recommended to manually edit these entries yet, as it has not been tested.
    static let radialMenuTop = Key<WindowAction>(
        "radialMenuTop",
        default: .init([
            .init(.topHalf),
            .init(.topThird),
            .init(.topTwoThirds)
        ])
    )
    static let radialMenuTopRight = Key<WindowAction>("radialMenuTopRight", default: .init(.topRightQuarter))
    static let radialMenuRight = Key<WindowAction>(
        "radialMenuRight",
        default: .init([
            .init(.rightHalf),
            .init(.rightThird),
            .init(.rightTwoThirds)
        ])
    )
    static let radialMenuBottomRight = Key<WindowAction>("radialMenuBottomRight", default: .init(.bottomRightQuarter))
    static let radialMenuBottom = Key<WindowAction>(
        "radialMenuBottom",
        default: .init([
            .init(.bottomHalf),
            .init(.bottomThird),
            .init(.bottomTwoThirds)
        ])
    )
    static let radialMenuBottomLeft = Key<WindowAction>("radialMenuBottomLeft", default: .init(.bottomLeftQuarter))
    static let radialMenuLeft = Key<WindowAction>(
        "radialMenuLeft",
        default: .init([
            .init(.leftHalf),
            .init(.leftThird),
            .init(.leftTwoThirds)
        ])
    )
    static let radialMenuTopLeft = Key<WindowAction>("radialMenuTopLeft", default: .init(.topLeftQuarter))
    static let radialMenuCenter = Key<WindowAction>(
        "radialMenuCenter",
        default: .init([
            .init(.maximize),
            .init(.macOSCenter)
        ])
    )
}
