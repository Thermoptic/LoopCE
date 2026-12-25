//
//  LoginItem.swift
//  LoopCE
//
//  Upstream uses SMAppService (macOS 13). A per-user LaunchAgent does the same job on Catalina
//  without needing a separate, signed helper app.
//

import Foundation

enum LoginItem {
    private static let argument = "--launched-at-login"
    private static let label = "com.thermoptic.LoopCE.login"

    private static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents", isDirectory: true)
            .appendingPathComponent(label + ".plist")
    }

    static var wasLaunchedAtLogin: Bool {
        CommandLine.arguments.contains(argument)
    }

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: plistURL.path)
    }

    static func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try FileManager.default.createDirectory(
                    at: plistURL.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                let contents: [String: Any] = [
                    "Label": label,
                    "ProgramArguments": ["/usr/bin/open", Bundle.main.bundlePath, "--args", argument],
                    "RunAtLoad": true
                ]
                let data = try PropertyListSerialization.data(fromPropertyList: contents, format: .xml, options: 0)
                try data.write(to: plistURL, options: .atomic)
            } else if isEnabled {
                try FileManager.default.removeItem(at: plistURL)
            }
        } catch {
            print("Failed to change login item: \(error.localizedDescription)")
        }
    }

    /// Keeps the login item working if the app was moved since it was enabled.
    static func refreshPath() {
        if isEnabled {
            setEnabled(true)
        }
    }
}
