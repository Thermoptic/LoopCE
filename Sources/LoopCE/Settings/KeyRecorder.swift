//
//  KeyRecorder.swift
//  LoopCE
//
//  Based on Loop's Keycorder and TriggerKeycorder by Kai Azim.
//

import Cocoa
import Combine

/// Records one key combination at a time, for the trigger key or for a keybind.
class KeyRecorder: ObservableObject {
    static let shared = KeyRecorder()
    static let triggerID = UUID()
    static let keyLimit = 6

    @Published private(set) var activeID: UUID?
    @Published private(set) var keys: Set<CGKeyCode> = []
    @Published var message: String?

    private var monitor: NSEventMonitor?
    private var completion: ((Set<CGKeyCode>) -> String?)?

    /// - Parameter completion: receives the keys, and returns an error message if they can't be used
    func start(id: UUID, completion: @escaping (Set<CGKeyCode>) -> String?) {
        cancel()
        activeID = id
        message = nil
        self.completion = completion

        // So that the trigger key can be pressed without opening Loop
        AppDelegate.loopManager.isPaused = true

        let monitor = NSEventMonitor(scope: .local, eventMask: [.keyDown, .keyUp, .flagsChanged]) { [weak self] event in
            guard let self = self else { return event }
            if id == KeyRecorder.triggerID {
                self.recordTrigger(event)
            } else {
                self.recordKeybind(event)
            }
            return nil
        }
        monitor.start()
        self.monitor = monitor
    }

    func cancel() {
        guard activeID != nil else { return }
        stop()
    }

    private func stop() {
        activeID = nil
        keys = []
        completion = nil
        AppDelegate.loopManager.isPaused = false

        // This runs inside the monitor's own handler
        let oldMonitor = monitor
        monitor = nil
        DispatchQueue.main.async { oldMonitor?.stop() }
    }

    private func finish() {
        let result = keys
        let handler = completion
        stop()
        message = handler?(result)
    }

    private func recordTrigger(_ event: NSEvent) {
        if event.type == .keyDown, event.keyCode == CGKeyCode.kVK_Escape {
            cancel()
            return
        }

        guard event.type == .flagsChanged else { return }

        let flags = event.modifierFlags.convertToCGKeyCode()
        if flags.isEmpty {
            if !keys.isEmpty { finish() }
            return
        }

        // Left and right keys count as different trigger keys
        let key: CGKeyCode = event.keyCode
        if CGKeyCode.modifierToString[key.baseModifier] != nil {
            keys.insert(key)
        }
    }

    private func recordKeybind(_ event: NSEvent) {
        switch event.type {
        case .flagsChanged:
            let modifier = (event.keyCode as CGKeyCode).baseModifier
            guard CGKeyCode.modifierToString[modifier] != nil else { return }

            if Defaults[.triggerKey].contains(where: { $0.baseModifier == modifier }) {
                message = "\(modifier.displayName()) is already your trigger key."
            } else if event.modifierFlags.convertToCGKeyCode().contains(modifier) {
                keys.insert(modifier)
            } else if !keys.isEmpty {
                finish()
            }

        case .keyDown:
            guard !event.isARepeat else { return }
            if event.keyCode == CGKeyCode.kVK_Escape {
                cancel()
            } else if keys.count + Defaults[.triggerKey].count >= KeyRecorder.keyLimit {
                message = "Use at most \(KeyRecorder.keyLimit) keys, including the trigger key."
            } else {
                keys.insert((event.keyCode as CGKeyCode).baseKey)
            }

        case .keyUp:
            if !keys.isEmpty { finish() }

        default:
            break
        }
    }
}
