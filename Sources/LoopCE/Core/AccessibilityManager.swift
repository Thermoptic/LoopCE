//
//  AccessibilityManager.swift
//  LoopCE
//
//  Based on Loop's PermissionsManager by Kai Azim.
//

import Cocoa
import Combine

class AccessibilityManager: ObservableObject {
    static let shared = AccessibilityManager()

    @Published private(set) var isTrusted = AXIsProcessTrusted()

    func refresh() {
        let status = AXIsProcessTrusted()
        if status != isTrusted {
            isTrusted = status
        }
    }

    static func getStatus() -> Bool {
        AXIsProcessTrusted()
    }

    static func requestAccess() {
        guard !getStatus() else { return }

        // In case LoopCE is already in the list, but with the signature of an older build
        resetAccessibility()

        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    static func openSystemPreferences() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private static func resetAccessibility() {
        guard let bundleID = Bundle.main.bundleIdentifier else { return }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/tccutil")
        process.arguments = ["reset", "Accessibility", bundleID]
        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            print("Failed to reset the Accessibility permission: \(error.localizedDescription)")
        }
    }
}
