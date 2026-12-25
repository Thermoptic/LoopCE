//
//  AnimationConfiguration.swift
//  Loop
//
//  Created by Kai Azim on 2023-10-27.
//

import SwiftUI

enum AnimationConfiguration: Int, Codable, CaseIterable, Identifiable {
    var id: Int { rawValue }

    case smooth = 0
    case fast = 1
    case instant = 2

    var name: String {
        switch self {
        case .smooth: return "Smooth"
        case .fast: return "Fast"
        case .instant: return "Instant"
        }
    }

    var previewTimingFunction: CAMediaTimingFunction? {
        switch self {
        case .smooth: return CAMediaTimingFunction(controlPoints: 0, 0.26, 0.45, 1)
        case .fast: return CAMediaTimingFunction(controlPoints: 0.22, 1, 0.47, 1)
        case .instant: return nil
        }
    }

    var radialMenuSize: Animation {
        Animation.easeOut(duration: self == .instant ? 0.1 : 0.2)
    }

    var radialMenuAngle: Animation {
        Animation.timingCurve(0.22, 1, 0.36, 1, duration: 0.2)
    }
}
