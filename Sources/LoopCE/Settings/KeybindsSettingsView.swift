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
                    self.setKeybind(keys, for: action)
                }
                .frame(width: 150, alignment: .leading)

                DirectionPicker(direction: directionBinding(for: action))
                    .frame(width: 190)

                Text(action.direction == .cycle ? action.getName() : "")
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

    private func setKeybind(_ keys: Set<CGKeyCode>, for action: WindowAction) -> String? {
        if let conflict = keybinds.first(where: { $0.keybind == keys && $0.id != action.id }) {
            return "Those keys are already used by \(conflict.getName())."
        }
        update(action.id) { $0.keybind = keys }
        return nil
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

struct CustomActionEditor: View {
    let action: Binding<WindowAction>

    private static let anchorNames: [(CustomWindowActionAnchor, String)] = [
        (.topLeft, "Top Left"), (.top, "Top"), (.topRight, "Top Right"),
        (.left, "Left"), (.center, "Center"), (.macOSCenter, "macOS Center"), (.right, "Right"),
        (.bottomLeft, "Bottom Left"), (.bottom, "Bottom"), (.bottomRight, "Bottom Right")
    ]

    private var unit: CustomWindowActionUnit {
        action.wrappedValue.unit ?? .percentage
    }

    private var limit: CGFloat {
        unit == .percentage ? 100 : 4000
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Name", text: Binding(
                get: { self.action.wrappedValue.name ?? "" },
                set: { self.action.wrappedValue.name = $0 }
            ))
            .frame(width: 190)

            Picker("Unit", selection: Binding(
                get: { self.unit },
                set: { self.setUnit($0) }
            )) {
                ForEach(CustomWindowActionUnit.allCases) { Text($0.suffix).tag($0) }
            }
            .frame(width: 190)

            Picker("Position", selection: Binding(
                get: { self.action.wrappedValue.anchor ?? .center },
                set: {
                    self.action.wrappedValue.anchor = $0
                    self.action.wrappedValue.positionMode = .generic
                }
            )) {
                ForEach(CustomActionEditor.anchorNames, id: \.0) { Text($0.1).tag($0.0) }
            }
            .frame(width: 190)

            sizeField("Width", \.width)
            sizeField("Height", \.height)
        }
    }

    private func sizeField(_ title: String, _ keyPath: WritableKeyPath<WindowAction, Double?>) -> some View {
        HStack {
            Text(title).frame(width: 60, alignment: .leading)
            TextField("", text: Binding(
                get: { String(Int(self.action.wrappedValue[keyPath: keyPath] ?? 0)) },
                set: { text in
                    guard let number = Double(text) else { return }
                    self.action.wrappedValue[keyPath: keyPath] = min(max(number, 1), Double(self.limit))
                    self.action.wrappedValue.sizeMode = .custom
                }
            ))
            .frame(width: 70)
            Text(unit.suffix).foregroundColor(.secondary)
        }
    }

    private func setUnit(_ newUnit: CustomWindowActionUnit) {
        guard newUnit != unit else { return }
        var changed = action.wrappedValue
        changed.unit = newUnit
        changed.width = newUnit == .percentage ? 80 : 1000
        changed.height = newUnit == .percentage ? 80 : 700
        action.wrappedValue = changed
    }
}
