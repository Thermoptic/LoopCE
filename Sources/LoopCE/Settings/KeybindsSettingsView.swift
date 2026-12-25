//
//  KeybindsSettingsView.swift
//  LoopCE
//

import SwiftUI

struct KeybindsSettingsView: View {
    @Default(.triggerKey) private var triggerKey
    @Default(.triggerDelay) private var triggerDelay
    @Default(.doubleClickToTrigger) private var doubleClickToTrigger
    @Default(.middleClickTriggersLoop) private var middleClickTriggersLoop
    @Default(.keybinds) private var keybinds
    @ObservedObject private var recorder = KeyRecorder.shared
    @State private var expandedID: UUID?

    var body: some View {
        SettingsPage {
            SettingsSection("Trigger key") {
                HStack {
                    Text("Hold this to open Loop")
                    RecorderButton(id: KeyRecorder.triggerID, keys: triggerKey, showsSide: true) { keys in
                        self.setTrigger(keys)
                    }
                }
                HintText("Keyboards that aren't made by Apple usually have no usable fn key. Choose another one here, such as Right ⌘.")
                Toggle("Double-click to trigger", isOn: $doubleClickToTrigger)
                Toggle("Middle-click and drag to trigger", isOn: $middleClickTriggersLoop)
                HStack {
                    Text("Trigger delay").frame(width: 150, alignment: .leading)
                    Slider(value: $triggerDelay, in: 0 ... 1).frame(width: 220)
                    Text(String(format: "%.1f s", triggerDelay)).foregroundColor(.secondary)
                }
            }

            SettingsSection("Keybinds") {
                HintText("Hold the trigger key, then press these keys. Press Esc to cancel.")
                if recorder.message != nil {
                    Text(recorder.message!).foregroundColor(.red)
                }

                ForEach(keybinds) { action in
                    self.row(for: action)
                }

                HStack {
                    Button("Add") {
                        self.keybinds.append(WindowAction(.maximize))
                    }
                    Button("Restore Defaults…") { self.confirmReset() }
                }
            }
        }
    }

    private func row(for action: WindowAction) -> some View {
        let isEditable = action.direction == .cycle || action.direction == .custom

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                RecorderButton(id: action.id, keys: action.keybind) { keys in
                    WindowAction.setKeybind(keys, forID: action.id)
                }
                .frame(width: 150, alignment: .leading)

                DirectionPicker(direction: directionBinding(for: action))
                    .frame(width: 190)

                Text(isEditable ? action.getName() : "")
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                Spacer()

                if isEditable {
                    Button(expandedID == action.id ? "Done" : "Edit") {
                        self.expandedID = self.expandedID == action.id ? nil : action.id
                    }
                }
                Button("Remove") {
                    self.keybinds.removeAll { $0.id == action.id }
                }
            }

            if isEditable && expandedID == action.id {
                editor(for: action)
                    .padding(.leading, 158)
                    .padding(.bottom, 8)
            }
        }
    }

    private func editor(for action: WindowAction) -> some View {
        let binding = Binding<WindowAction>(
            get: { Defaults[.keybinds].first { $0.id == action.id } ?? action },
            set: { newValue in self.update(action.id) { $0 = newValue } }
        )

        return VStack(alignment: .leading) {
            if action.direction == .cycle {
                CycleEditor(action: binding)
            } else {
                CustomActionEditor(action: binding)
            }
        }
    }

    // MARK: - Changes

    // Always looks the action up by its id, since the list may have changed while a menu was open
    private func update(_ id: UUID, _ change: (inout WindowAction) -> ()) {
        var newKeybinds = keybinds
        guard let index = newKeybinds.firstIndex(where: { $0.id == id }) else { return }
        change(&newKeybinds[index])
        keybinds = newKeybinds
    }

    private func directionBinding(for action: WindowAction) -> Binding<WindowDirection> {
        Binding(
            get: { action.direction },
            set: { newDirection in
                self.update(action.id) { action in
                    action.direction = newDirection
                    if newDirection == .cycle, action.cycle == nil {
                        action.cycle = [WindowAction(.leftHalf), WindowAction(.leftThird)]
                    }
                    if newDirection == .custom, action.width == nil {
                        action.unit = .percentage
                        action.anchor = .center
                        action.sizeMode = .custom
                        action.positionMode = .generic
                        action.width = 80
                        action.height = 80
                    }
                }
                if newDirection == .cycle || newDirection == .custom {
                    self.expandedID = action.id
                }
            }
        )
    }

    private func setTrigger(_ keys: Set<CGKeyCode>) -> String? {
        let modifiers = Set(keys.map { $0.baseModifier })
        if let conflict = keybinds.first(where: { !$0.keybind.isDisjoint(with: modifiers) }) {
            return "That trigger key is part of the keybind for \(conflict.getName())."
        }
        triggerKey = keys
        return nil
    }

    private func confirmReset() {
        let alert = NSAlert()
        alert.messageText = "Restore the default keybinds?"
        alert.informativeText = "Your own keybinds will be removed. This can't be undone."
        alert.addButton(withTitle: "Restore")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            Defaults.reset(.keybinds)
        }
    }
}

struct RecorderButton: View {
    let id: UUID
    let keys: Set<CGKeyCode>
    var showsSide = false
    let onRecord: (Set<CGKeyCode>) -> String?

    @ObservedObject private var recorder = KeyRecorder.shared

    // Written out, because the generated one would be private
    init(id: UUID, keys: Set<CGKeyCode>, showsSide: Bool = false, onRecord: @escaping (Set<CGKeyCode>) -> String?) {
        self.id = id
        self.keys = keys
        self.showsSide = showsSide
        self.onRecord = onRecord
    }

    var body: some View {
        Button(action: {
            if self.recorder.activeID == self.id {
                self.recorder.cancel()
            } else {
                self.recorder.start(id: self.id, completion: self.onRecord)
            }
        }, label: {
            Text(label)
        })
    }

    private var label: String {
        if recorder.activeID == id {
            return recorder.keys.isEmpty ? "Press keys…" : describe(recorder.keys)
        }
        return keys.isEmpty ? "Record keys" : describe(keys)
    }

    private func describe(_ keys: Set<CGKeyCode>) -> String {
        keys
            .sorted { ($0.isModifier ? 0 : 1, $0) < ($1.isModifier ? 0 : 1, $1) }
            .map { $0.displayName(showSide: showsSide) }
            .joined(separator: " + ")
    }
}

struct CycleEditor: View {
    let action: Binding<WindowAction>

    private var steps: [WindowAction] {
        action.wrappedValue.cycle ?? []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TextField("Name", text: Binding(
                get: { self.action.wrappedValue.name ?? "" },
                set: { self.action.wrappedValue.name = $0 }
            ))
            .frame(width: 190)

            ForEach(steps) { step in
                HStack {
                    DirectionPicker(direction: self.binding(for: step), allowsCustomActions: false)
                        .frame(width: 190)
                    Button("Remove") {
                        self.action.wrappedValue.cycle?.removeAll { $0.id == step.id }
                    }
                    .disabled(self.steps.count < 2)
                }
            }

            Button("Add Step") {
                self.action.wrappedValue.cycle = self.steps + [WindowAction(.maximize)]
            }
        }
    }

    private func binding(for step: WindowAction) -> Binding<WindowDirection> {
        Binding(
            get: { step.direction },
            set: { newDirection in
                self.action.wrappedValue.cycle = self.steps.map {
                    guard $0.id == step.id else { return $0 }
                    var changed = $0
                    changed.direction = newDirection
                    return changed
                }
            }
        )
    }
}

extension WindowAction {
    /// - Returns: an error message if the keys are taken
    static func setKeybind(_ keys: Set<CGKeyCode>, forID id: UUID) -> String? {
        var keybinds = Defaults[.keybinds]
        if let conflict = keybinds.first(where: { $0.keybind == keys && $0.id != id }) {
            return "Those keys are already used by \(conflict.getName())."
        }
        guard let index = keybinds.firstIndex(where: { $0.id == id }) else { return nil }
        keybinds[index].keybind = keys
        Defaults[.keybinds] = keybinds
        return nil
    }
}
