//
//  WindowDirection+LocalizedString.swift
//  Loop
//
//  Created by phlpsong on 2024/3/31.
//

import Foundation

extension WindowDirection {
    var name: String {
        switch self {
        case .noAction:
            return "No Action"
        case .maximize:
            return "Maximize"
        case .almostMaximize:
            return "Almost Maximize"
        case .maximizeHeight:
            return "Maximize Height"
        case .maximizeWidth:
            return "Maximize Width"
        case .fullscreen:
            return "Fullscreen"
        case .undo:
            return "Undo"
        case .initialFrame:
            return "Initial Frame"
        case .hide:
            return "Hide"
        case .minimize:
            return "Minimize"
        case .macOSCenter:
            return "macOS Center"
        case .center:
            return "Center"
        case .topHalf:
            return "Top Half"
        case .rightHalf:
            return "Right Half"
        case .bottomHalf:
            return "Bottom Half"
        case .leftHalf:
            return "Left Half"
        case .horizontalCenterHalf:
            return "Horizontal Center Half"
        case .verticalCenterHalf:
            return "Vertical Center Half"
        case .topLeftQuarter:
            return "Top Left Quarter"
        case .topRightQuarter:
            return "Top Right Quarter"
        case .bottomRightQuarter:
            return "Bottom Right Quarter"
        case .bottomLeftQuarter:
            return "Bottom Left Quarter"
        case .rightThird:
            return "Right Third"
        case .rightTwoThirds:
            return "Right Two Thirds"
        case .horizontalCenterThird:
            return "Horizontal Center Third"
        case .leftThird:
            return "Left Third"
        case .leftTwoThirds:
            return "Left Two Thirds"
        case .topThird:
            return "Top Third"
        case .topTwoThirds:
            return "Top Two Thirds"
        case .verticalCenterThird:
            return "Vertical Center Third"
        case .bottomThird:
            return "Bottom Third"
        case .bottomTwoThirds:
            return "Bottom Two Thirds"
        case .nextScreen:
            return "Next Screen"
        case .previousScreen:
            return "Previous Screen"
        case .larger:
            return "Larger"
        case .smaller:
            return "Smaller"
        case .shrinkTop:
            return "Shrink Top"
        case .shrinkBottom:
            return "Shrink Bottom"
        case .shrinkRight:
            return "Shrink Right"
        case .shrinkLeft:
            return "Shrink Left"
        case .growTop:
            return "Grow Top"
        case .growBottom:
            return "Grow Bottom"
        case .growRight:
            return "Grow Right"
        case .growLeft:
            return "Grow Left"
        case .moveUp:
            return "Move Up"
        case .moveDown:
            return "Move Down"
        case .moveRight:
            return "Move Right"
        case .moveLeft:
            return "Move Left"
        case .custom:
            return "Custom"
        case .cycle:
            return "Cycle"
        }
    }
}
