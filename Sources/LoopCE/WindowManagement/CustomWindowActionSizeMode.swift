//
//  CustomWindowActionSizeMode.swift
//  Loop
//
//  Created by Kai Azim on 2024-03-22.
//

import SwiftUI

enum CustomWindowActionSizeMode: Int, Codable, CaseIterable, Identifiable {
    var id: Self { self }

    case custom = 0
    case preserveSize = 1
    case initialSize = 2

    var name: String {
        switch self {
        case .custom:
            return "Custom"
        case .preserveSize:
            return "Preserve Size"
        case .initialSize:
            return "Initial Size"
        }
    }
}
