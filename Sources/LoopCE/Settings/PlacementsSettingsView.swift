//
//  PlacementsSettingsView.swift
//  LoopCE
//
//  Saved window placements with exact numbers. A placement is a custom WindowAction in the keybind list,
//  so it can have keys, and the radial menu can use it too.
//

import SwiftUI

extension WindowAction {
    static func placement(name: String, frame: CGRect) -> WindowAction {
        WindowAction(
            .custom,
            keybind: [],
            name: name,
            unit: .pixels,
            anchor: .center,
            width: Double(frame.width),
            height: Double(frame.height),
            xPoint: Double(frame.minX),
            yPoint: Double(frame.minY),
            positionMode: .coordinates,
            sizeMode: .custom
        )
    }
}

struct PlacementsSettingsView: View {
    @Default(.keybinds) private var keybinds
    @ObservedObject private var recorder = KeyRecorder.shared
    @Default(.reservedArea) private var reservedArea
    @Default(.keepWindowsOutOfReservedArea) private var keepWindowsOut

    private var placements: [WindowAction] {
        keybinds.filter { $0.direction == .custom }
    }

    var body: some View {
        SettingsPage {
            SettingsSection("My placements") {
                HintText("Exact positions and sizes that you can use again at any time. Everything is saved as you type.")
                if recorder.message != nil {
                    Text(recorder.message!).foregroundColor(.red)
                }

                ForEach(placements) { placement in
                    self.row(for: placement)
                }

                Button("Add Placement") { self.add() }
            }

            SettingsSection("Reserved area") {
                HintText("Pixels along each edge that windows must not cover, like the menu bar. Counted from the free screen area, on every screen.")
                HStack {
                    reservedField("Top", \.top)
                    reservedField("Bottom", \.bottom)
                    reservedField("Left", \.left)
                    reservedField("Right", \.right)
                    Text("px").foregroundColor(.secondary)
                }
                Toggle("Also move other windows out of it", isOn: $keepWindowsOut)
                HintText("Covers the green button and windows you move yourself. They are moved just after you let go.")
            }

            SettingsSection("Radial menu directions") {
                HintText("Choose what each direction does. Your placements are at the bottom of the menus.")
                RadialSlotRow(title: "↖ Top left", key: .radialMenuTopLeft, placements: placements)
                RadialSlotRow(title: "↑ Top", key: .radialMenuTop, placements: placements)
                RadialSlotRow(title: "↗ Top right", key: .radialMenuTopRight, placements: placements)
                RadialSlotRow(title: "← Left", key: .radialMenuLeft, placements: placements)
                RadialSlotRow(title: "● Center", key: .radialMenuCenter, placements: placements)
                VStack(alignment: .leading, spacing: 8) {
                    RadialSlotRow(title: "→ Right", key: .radialMenuRight, placements: placements)
                    RadialSlotRow(title: "↙ Bottom left", key: .radialMenuBottomLeft, placements: placements)
                    RadialSlotRow(title: "↓ Bottom", key: .radialMenuBottom, placements: placements)
                    RadialSlotRow(title: "↘ Bottom right", key: .radialMenuBottomRight, placements: placements)
                }
            }
        }
    }

    private func reservedField(_ title: String, _ keyPath: WritableKeyPath<ReservedArea, CGFloat>) -> some View {
        HStack(spacing: 4) {
            Text(title)
            NumberField(
                value: Binding(
                    get: { Double(self.reservedArea[keyPath: keyPath]) },
                    set: { self.reservedArea[keyPath: keyPath] = CGFloat($0) }
                ),
                range: 0 ... 2000
            )
            .frame(width: 52)
        }
    }

    private func row(for placement: WindowAction) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            CustomActionEditor(action: binding(for: placement))
            HStack {
                Text("Keys").frame(width: 60, alignment: .leading)
                RecorderButton(id: placement.id, keys: placement.keybind) { keys in
                    WindowAction.setKeybind(keys, forID: placement.id)
                }
                Spacer()
                Button("Remove") {
                    self.keybinds.removeAll { $0.id == placement.id }
                }
            }
            Divider()
        }
    }

    private func binding(for placement: WindowAction) -> Binding<WindowAction> {
        Binding(
            get: { Defaults[.keybinds].first { $0.id == placement.id } ?? placement },
            set: { newValue in
                var newKeybinds = Defaults[.keybinds]
                guard let index = newKeybinds.firstIndex(where: { $0.id == placement.id }) else { return }
                newKeybinds[index] = newValue
                Defaults[.keybinds] = newKeybinds
            }
        )
    }

    private func add() {
        let names = Set(placements.map { $0.getName() })
        var number = 1
        while names.contains("Placement \(number)") { number += 1 }
        keybinds.append(.placement(
            name: "Placement \(number)",
            frame: CGRect(x: 100, y: 100, width: 1000, height: 700)
        ))
    }
}

struct CustomActionEditor: View {
    let action: Binding<WindowAction>

    // Any anchor, or -1 for an exact position
    private static let positions: [(Int, String)] = [
        (-1, "Exact position"),
        (CustomWindowActionAnchor.topLeft.rawValue, "Top Left"),
        (CustomWindowActionAnchor.top.rawValue, "Top"),
        (CustomWindowActionAnchor.topRight.rawValue, "Top Right"),
        (CustomWindowActionAnchor.left.rawValue, "Left"),
        (CustomWindowActionAnchor.center.rawValue, "Center"),
        (CustomWindowActionAnchor.macOSCenter.rawValue, "macOS Center"),
        (CustomWindowActionAnchor.right.rawValue, "Right"),
        (CustomWindowActionAnchor.bottomLeft.rawValue, "Bottom Left"),
        (CustomWindowActionAnchor.bottom.rawValue, "Bottom"),
        (CustomWindowActionAnchor.bottomRight.rawValue, "Bottom Right")
    ]

    private var unit: CustomWindowActionUnit {
        action.wrappedValue.unit ?? .percentage
    }

    private var limit: Double {
        unit == .percentage ? 100 : 20000
    }

    private var isExact: Bool {
        action.wrappedValue.positionMode == .coordinates
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Name").frame(width: 60, alignment: .leading)
                TextField("Name", text: Binding(
                    get: { self.action.wrappedValue.name ?? "" },
                    set: { self.action.wrappedValue.name = $0 }
                ))
                .frame(width: 180)
                WindowPickerButton { frame, screen in self.copy(frame, screen) }
                    .frame(width: 170)
            }

            HStack {
                Text("Position").frame(width: 60, alignment: .leading)
                Picker("", selection: Binding(
                    get: { self.isExact ? -1 : (self.action.wrappedValue.anchor ?? .center).rawValue },
                    set: { self.setPosition($0) }
                )) {
                    ForEach(CustomActionEditor.positions, id: \.0) { Text($0.1).tag($0.0) }
                }
                .labelsHidden()
                .frame(width: 140)

                Picker("", selection: Binding(
                    get: { self.unit },
                    set: { self.setUnit($0) }
                )) {
                    Text("Pixels").tag(CustomWindowActionUnit.pixels)
                    Text("Percent").tag(CustomWindowActionUnit.percentage)
                }
                .labelsHidden()
                .frame(width: 100)
            }

            HStack {
                if isExact {
                    field("X", \.xPoint, from: 0)
                    field("Y", \.yPoint, from: 0)
                }
                field("Width", \.width, from: 1)
                field("Height", \.height, from: 1)
                Text(unit.suffix).foregroundColor(.secondary)
            }
        }
    }

    private func field(_ title: String, _ keyPath: WritableKeyPath<WindowAction, Double?>, from minimum: Double) -> some View {
        HStack(spacing: 4) {
            Text(title)
            NumberField(
                value: Binding(
                    get: { self.action.wrappedValue[keyPath: keyPath] ?? 0 },
                    set: { number in
                        var changed = self.action.wrappedValue
                        changed[keyPath: keyPath] = number
                        changed.sizeMode = .custom
                        self.action.wrappedValue = changed
                    }
                ),
                range: minimum ... limit
            )
            .frame(width: 64)
        }
    }

    private func setPosition(_ position: Int) {
        var changed = action.wrappedValue
        if let anchor = CustomWindowActionAnchor(rawValue: position) {
            changed.anchor = anchor
            changed.positionMode = .generic
        } else {
            changed.positionMode = .coordinates
            changed.xPoint = changed.xPoint ?? 0
            changed.yPoint = changed.yPoint ?? 0
        }
        action.wrappedValue = changed
    }

    /// Converts the numbers, so that the window ends up in the same place on the main screen.
    private func setUnit(_ newUnit: CustomWindowActionUnit) {
        guard newUnit != unit, let area = NSScreen.main?.safeScreenFrame.size, area.area > 0 else { return }
        let toPercent = newUnit == .percentage

        func convert(_ value: Double?, _ length: CGFloat, _ minimum: Double) -> Double? {
            guard let value = value else { return nil }
            if toPercent {
                return min(max((value / Double(length) * 10000).rounded() / 100, minimum), 100)
            }
            return max((value / 100 * Double(length)).rounded(), minimum)
        }

        var changed = action.wrappedValue
        changed.unit = newUnit
        changed.width = convert(changed.width, area.width, 1)
        changed.height = convert(changed.height, area.height, 1)
        changed.xPoint = convert(changed.xPoint, area.width, 0)
        changed.yPoint = convert(changed.yPoint, area.height, 0)
        action.wrappedValue = changed
    }

    private func copy(_ frame: CGRect, _ screen: NSScreen) {
        let area = screen.safeScreenFrame
        var changed = action.wrappedValue
        changed.unit = .pixels
        changed.positionMode = .coordinates
        changed.sizeMode = .custom
        changed.width = Double(frame.width.rounded())
        changed.height = Double(frame.height.rounded())
        changed.xPoint = Double(max(frame.minX - area.minX, 0).rounded())
        changed.yPoint = Double(max(frame.minY - area.minY, 0).rounded())
        action.wrappedValue = changed
    }
}

/// A pull-down menu with the windows that are on the screen right now.
struct WindowPickerButton: NSViewRepresentable {
    let onPick: (CGRect, NSScreen) -> ()

    func makeCoordinator() -> Coordinator {
        Coordinator(onPick)
    }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: true)
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = context.coordinator
        // A pull-down button shows its first item as the title
        menu.addItem(NSMenuItem(title: "Copy From Window…", action: nil, keyEquivalent: ""))
        button.menu = menu
        return button
    }

    func updateNSView(_: NSPopUpButton, context: Context) {
        context.coordinator.onPick = onPick
    }

    class Coordinator: NSObject, NSMenuDelegate {
        var onPick: (CGRect, NSScreen) -> ()
        private var frames: [CGRect] = []

        init(_ onPick: @escaping (CGRect, NSScreen) -> ()) {
            self.onPick = onPick
        }

        func menuNeedsUpdate(_ menu: NSMenu) {
            while menu.numberOfItems > 1 {
                menu.removeItem(at: 1)
            }
            frames = []

            for (name, frame) in Coordinator.visibleWindows() {
                let title = "\(name) (\(Int(frame.width)) × \(Int(frame.height)))"
                let item = NSMenuItem(title: title, action: #selector(pick(_:)), keyEquivalent: "")
                item.target = self
                item.tag = frames.count
                frames.append(frame)
                menu.addItem(item)
            }

            if frames.isEmpty {
                let item = NSMenuItem(title: "No windows found", action: nil, keyEquivalent: "")
                item.isEnabled = false
                menu.addItem(item)
            }
        }

        @objc private func pick(_ sender: NSMenuItem) {
            guard frames.indices.contains(sender.tag) else { return }
            let frame = frames[sender.tag]
            let screen = NSScreen.screens.first { $0.displayBounds.contains(frame.center) }
            if let screen = screen ?? NSScreen.screens.first {
                onPick(frame, screen)
            }
        }

        private static func visibleWindows() -> [(String, CGRect)] {
            let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
            guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return [] }

            return list.compactMap { info in
                guard
                    (info[kCGWindowLayer as String] as? NSNumber)?.intValue == 0,
                    (info[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value != ProcessInfo.processInfo.processIdentifier,
                    let name = info[kCGWindowOwnerName as String] as? String,
                    let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                    let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                    frame.width > 100, frame.height > 100
                else {
                    return nil
                }
                return (name, frame)
            }
        }
    }
}

struct RadialSlotRow: View {
    let title: String
    let key: Defaults.Key<WindowAction>
    let placements: [WindowAction]

    @ObservedObject private var store = DefaultsStore.shared

    init(title: String, key: Defaults.Key<WindowAction>, placements: [WindowAction]) {
        self.title = title
        self.key = key
        self.placements = placements
    }

    var body: some View {
        HStack {
            Text(title).frame(width: 120, alignment: .leading)
            RadialSlotPicker(key: key, current: store.get(key), placements: placements)
                .frame(width: 220)
        }
    }
}

struct RadialSlotPicker: NSViewRepresentable {
    let key: Defaults.Key<WindowAction>
    let current: WindowAction
    let placements: [WindowAction]

    private static let defaultValue = "default"

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: false)
        button.target = context.coordinator
        button.action = #selector(Coordinator.changed(_:))
        fill(button, context.coordinator)
        return button
    }

    func updateNSView(_ button: NSPopUpButton, context: Context) {
        context.coordinator.picker = self
        fill(button, context.coordinator)
    }

    /// Placements that can be chosen. One that is used here stays, even after it was removed from the list.
    private var choices: [WindowAction] {
        guard current.direction == .custom, !placements.contains(where: { $0.id == current.id }) else { return placements }
        return placements + [current]
    }

    private var currentValue: String {
        if current.direction == .custom { return current.id.uuidString }
        let isDefault = current.stripNonResizingProperties() == key.defaultValue.stripNonResizingProperties()
        return isDefault || current.direction == .cycle ? RadialSlotPicker.defaultValue : current.direction.rawValue
    }

    private func fill(_ button: NSPopUpButton, _ coordinator: Coordinator) {
        // Building the menu again is only needed when the placements have changed
        let signature = choices.map { $0.id.uuidString + $0.getName() }
        if coordinator.signature != signature {
            coordinator.signature = signature
            let menu = NSMenu()
            menu.autoenablesItems = false
            DirectionMenu.addItem("Default", value: RadialSlotPicker.defaultValue, to: menu)
            DirectionMenu.addItems(to: menu, allowsCustomActions: false)
            if !choices.isEmpty {
                DirectionMenu.addHeader("My Placements", to: menu)
                for placement in choices {
                    DirectionMenu.addItem(placement.getName(), value: placement.id.uuidString, to: menu)
                }
            }
            button.menu = menu
        }

        let index = button.indexOfItem(withRepresentedObject: currentValue)
        if index != button.indexOfSelectedItem {
            button.selectItem(at: index)
        }
    }

    class Coordinator: NSObject {
        var picker: RadialSlotPicker
        var signature: [String]?

        init(_ picker: RadialSlotPicker) {
            self.picker = picker
        }

        @objc func changed(_ sender: NSPopUpButton) {
            guard let value = sender.selectedItem?.representedObject as? String else { return }

            if value == RadialSlotPicker.defaultValue {
                Defaults.reset(picker.key)
            } else if let placement = picker.choices.first(where: { $0.id.uuidString == value }) {
                Defaults[picker.key] = placement
            } else if let direction = WindowDirection(rawValue: value) {
                Defaults[picker.key] = WindowAction(direction)
            }
        }
    }
}
