//
//  CustomWindowActionAnchor.swift
//  Loop
//
//  Created by Kai Azim on 2024-01-01.
//

import SwiftUI

enum CustomWindowActionAnchor: Int, Codable, CaseIterable, Identifiable {
    var id: Self { self }

    case topLeft = 0
    case top = 1
    case topRight = 2
    case right = 3
    case bottomRight = 4
    case bottom = 5
    case bottomLeft = 6
    case left = 7
    case center = 8
    case macOSCenter = 9

    var iconAction: WindowAction {
        switch self {
        case .topLeft: return .init(.topLeftQuarter)
        case .top: return .init(.topHalf)
        case .topRight: return .init(.topRightQuarter)
        case .right: return .init(.rightHalf)
        case .bottomRight: return .init(.bottomRightQuarter)
        case .bottom: return .init(.bottomHalf)
        case .bottomLeft: return .init(.bottomLeftQuarter)
        case .left: return .init(.leftHalf)
        case .center: return .init(.center)
        case .macOSCenter: return .init(.macOSCenter)
        }
    }
}
