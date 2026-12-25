//
//  Controls.swift
//  LoopCE
//
//  Small building blocks for the settings window.
//

import SwiftUI

struct SettingsPage<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// A heading with its settings on a rounded card
struct SettingsSection<Content: View>: View {
    private let title: String
    private let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 11) {
                content
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            // The shadow is on the background only: it misbehaves on AppKit controls
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(NSColor.controlBackgroundColor))
                    .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.primary.opacity(0.07), lineWidth: 1)
            )
        }
    }
}

/// Every toggle as a row with its name to the left and a switch to the right
struct SwitchRowStyle: ToggleStyle {
    func makeBody(configuration: ToggleStyleConfiguration) -> some View {
        HStack {
            configuration.label
            Spacer(minLength: 12)
            Toggle("", isOn: configuration.$isOn)
                .toggleStyle(SwitchToggleStyle())
                .labelsHidden()
        }
    }
}

struct SliderRow: View {
    let title: String
    let value: Binding<CGFloat>
    let range: ClosedRange<CGFloat>
    var unit = "px"

    var body: some View {
        HStack {
            Text(title).frame(width: 150, alignment: .leading)
            Spacer(minLength: 0)
            // Rounded here, because a stepped Slider draws tick marks on macOS
            Slider(
                value: Binding(get: { self.value.wrappedValue }, set: { self.value.wrappedValue = $0.rounded() }),
                in: range
            )
            .frame(width: 220)
            Text("\(Int(value.wrappedValue)) \(unit)")
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .trailing)
        }
    }
}

struct HintText: View {
    private let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundColor(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// SwiftUI's ColorPicker needs macOS 11.
struct ColorWell: NSViewRepresentable {
    let color: Binding<StoredColor>

    func makeCoordinator() -> Coordinator {
        Coordinator(color)
    }

    func makeNSView(context: Context) -> NSColorWell {
        let well = NSColorWell()
        well.color = color.wrappedValue.nsColor
        well.target = context.coordinator
        well.action = #selector(Coordinator.changed(_:))
        return well
    }

    func updateNSView(_ well: NSColorWell, context: Context) {
        context.coordinator.color = color
        if StoredColor(well.color) != color.wrappedValue {
            well.color = color.wrappedValue.nsColor
        }
    }

    class Coordinator: NSObject {
        var color: Binding<StoredColor>

        init(_ color: Binding<StoredColor>) {
            self.color = color
        }

        @objc func changed(_ sender: NSColorWell) {
            color.wrappedValue = StoredColor(sender.color)
        }
    }
}

/// A grouped pop-up menu with every window action. SwiftUI's Picker can't group its items on Catalina.
struct DirectionPicker: NSViewRepresentable {
    let direction: Binding<WindowDirection>
    var allowsCustomActions = true

    func makeCoordinator() -> Coordinator {
        Coordinator(direction)
    }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: false)
        button.target = context.coordinator
        button.action = #selector(Coordinator.changed(_:))
        button.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let menu = NSMenu()
        menu.autoenablesItems = false
        DirectionMenu.addItems(to: menu, allowsCustomActions: allowsCustomActions)
        button.menu = menu
        select(in: button)
        return button
    }

    func updateNSView(_ button: NSPopUpButton, context: Context) {
        context.coordinator.direction = direction
        select(in: button)
    }

    private func select(in button: NSPopUpButton) {
        let index = button.indexOfItem(withRepresentedObject: direction.wrappedValue.rawValue)
        if index != button.indexOfSelectedItem {
            button.selectItem(at: index)
        }
    }

    class Coordinator: NSObject {
        var direction: Binding<WindowDirection>

        init(_ direction: Binding<WindowDirection>) {
            self.direction = direction
        }

        @objc func changed(_ sender: NSPopUpButton) {
            if let rawValue = sender.selectedItem?.representedObject as? String,
               let newDirection = WindowDirection(rawValue: rawValue) {
                direction.wrappedValue = newDirection
            }
        }
    }
}

/// The grouped list of actions that the pop-up menus share.
enum DirectionMenu {
    static func addItems(to menu: NSMenu, allowsCustomActions: Bool) {
        let groups: [(String, [WindowDirection])] = [
            ("General", WindowDirection.general),
            ("Halves", WindowDirection.halves),
            ("Quarters", WindowDirection.quarters),
            ("Horizontal Thirds", WindowDirection.horizontalThirds),
            ("Vertical Thirds", WindowDirection.verticalThirds),
            ("Screens", WindowDirection.screenSwitching),
            ("Size", WindowDirection.sizeAdjustment),
            ("Shrink", WindowDirection.shrink),
            ("Grow", WindowDirection.grow),
            ("Move", WindowDirection.move),
            ("More", allowsCustomActions ? WindowDirection.more : [.initialFrame, .undo])
        ]
        for (title, directions) in groups {
            addHeader(title, to: menu)
            for direction in directions {
                addItem(direction.name, value: direction.rawValue, to: menu)
            }
        }
    }

    static func addHeader(_ title: String, to menu: NSMenu) {
        if menu.numberOfItems > 0 { menu.addItem(.separator()) }
        let header = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        header.isEnabled = false
        menu.addItem(header)
    }

    static func addItem(_ title: String, value: String, to menu: NSMenu) {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        item.representedObject = value
        item.indentationLevel = 1
        menu.addItem(item)
    }
}

/// A number the user can type exactly. It is saved while typing, and accepts both "," and "." as decimal sign.
struct NumberField: NSViewRepresentable {
    let value: Binding<Double>
    let range: ClosedRange<Double>

    func makeCoordinator() -> Coordinator {
        Coordinator(value, range)
    }

    func makeNSView(context: Context) -> NSTextField {
        let field = NSTextField()
        field.alignment = .right
        field.delegate = context.coordinator
        context.coordinator.show(value.wrappedValue, in: field)
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        context.coordinator.value = value
        context.coordinator.range = range
        // Leave the text alone if the change came from typing in this field
        if value.wrappedValue != context.coordinator.shownValue {
            context.coordinator.show(value.wrappedValue, in: field)
        }
    }

    static func format(_ number: Double) -> String {
        number == number.rounded() ? String(Int(number)) : String(format: "%.2f", number)
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var value: Binding<Double>
        var range: ClosedRange<Double>
        private(set) var shownValue: Double?

        init(_ value: Binding<Double>, _ range: ClosedRange<Double>) {
            self.value = value
            self.range = range
        }

        func show(_ number: Double, in field: NSTextField) {
            shownValue = number
            field.stringValue = NumberField.format(number)
        }

        func controlTextDidChange(_ notification: Notification) {
            guard
                let field = notification.object as? NSTextField,
                let number = Double(field.stringValue.replacingOccurrences(of: ",", with: ".")),
                range.contains(number)
            else {
                return
            }
            shownValue = number
            value.wrappedValue = number
        }

        func controlTextDidEndEditing(_ notification: Notification) {
            // Replaces anything that couldn't be used with the saved number
            if let field = notification.object as? NSTextField {
                show(value.wrappedValue, in: field)
            }
        }
    }
}
