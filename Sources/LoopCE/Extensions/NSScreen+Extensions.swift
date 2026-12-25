//
//  NSScreen+Extensions.swift
//  Loop
//
//  Created by Kai Azim on 2023-06-14.
//

import SwiftUI

extension NSScreen {
    // Return the CGDirectDisplayID
    // Used in to help calculate the size a window needs to be resized to
    var displayID: CGDirectDisplayID? {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        return deviceDescription[key] as? CGDirectDisplayID
    }

    static var screenWithMouse: NSScreen? {
        let mouseLocation = NSEvent.mouseLocation
        let screens = NSScreen.screens
        let screenWithMouse = (screens.first { NSMouseInRect(mouseLocation, $0.frame, false) })

        return screenWithMouse
    }

    /// The part of the screen that windows may use: beside the menu bar, the Dock and the reserved strips.
    var safeScreenFrame: CGRect {
        Defaults[.reservedArea].apply(on: menuFreeFrame)
    }

    /// Beside the menu bar and the Dock only
    var menuFreeFrame: CGRect {
        guard
            let displayID = displayID
        else {
            print("ERROR: Failed to get NSScreen.displayID in NSScreen.menuFreeFrame")
            return frame.flipY(screen: self)
        }

        let screenFrame = CGDisplayBounds(displayID)
        let visibleFrame = self.visibleFrame.flipY(screen: self)

        // By setting safeScreenFrame to visibleFrame, we won't need to adjust its size.
        var safeScreenFrame = visibleFrame

        // By using visibleFrame, coordinates of multiple displays won't
        // work correctly, so we instead use screenFrame's origin.
        safeScreenFrame.origin = screenFrame.origin

        safeScreenFrame.origin.y += menubarHeight
        safeScreenFrame.origin.x -= screenFrame.minX - visibleFrame.minX

        return safeScreenFrame
    }

    var displayBounds: CGRect {
        guard
            let displayID = displayID
        else {
            print("ERROR: Failed to get NSScreen.displayID in NSScreen.displayBounds")
            return frame.flipY(screen: self)
        }

        return CGDisplayBounds(displayID)
    }

    var menubarHeight: CGFloat {
        frame.maxY - visibleFrame.maxY
    }
}

// MARK: - Calculate physical screen size

extension NSScreen {
    // Returns diagonal size in inches
    var diagonalSize: CGFloat {
        let unitsPerInch = self.unitsPerInch
        let screenSizeInInches = CGSize(
            width: frame.width / unitsPerInch.width,
            height: frame.height / unitsPerInch.height
        )

        // Just the pythagorean theorem
        let diagonalSize = sqrt(pow(screenSizeInInches.width, 2) + pow(screenSizeInInches.height, 2))

        return diagonalSize
    }

    private var unitsPerInch: CGSize {
        // We need to convert from mm to inch because CGDisplayScreenSize returns units in mm.
        let millimetersPerInch: CGFloat = 25.4

        let screenDescription = deviceDescription
        if let displayUnitSize = (screenDescription[NSDeviceDescriptionKey.size] as? NSValue)?.sizeValue,
           let screenNumber = (screenDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value {
            let displayPhysicalSize = CGDisplayScreenSize(screenNumber)

            return CGSize(
                width: millimetersPerInch * displayUnitSize.width / displayPhysicalSize.width,
                height: millimetersPerInch * displayUnitSize.height / displayPhysicalSize.height
            )
        } else {
            // this is the same as what CoreGraphics assumes if no EDID data is available from the display device
            // https://developer.apple.com/documentation/coregraphics/1456599-cgdisplayscreensize?language=objc
            return CGSize(width: 72.0, height: 72.0)
        }
    }
}
