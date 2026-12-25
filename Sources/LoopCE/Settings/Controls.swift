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
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

struct SettingsSection<Content: View>: View {
    private let title: String
    private let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            VStack(alignment: .leading, spacing: 8) {
                content
            }
            .padding(.leading, 12)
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

    private var groups: [(String, [WindowDirection])] {
        var groups: [(String, [WindowDirection])] = [
            ("General", WindowDirection.general),
            ("Halves", WindowDirection.halves),
            ("Quarters", WindowDirection.quarters),
            ("Horizontal Thirds", WindowDirection.horizontalThirds),
            ("Vertical Thirds", WindowDirection.verticalThirds),
            ("Screens", WindowDirection.screenSwitching),
            ("Size", WindowDirection.sizeAdjustment),
            ("Shrink", WindowDirection.shrink),
            ("Grow", WindowDirection.grow),
            ("Move", WindowDirection.move)
        ]
        groups.append(("More", allowsCustomActions ? WindowDirection.more : [.initialFrame, .undo]))
        return groups
    }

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
        for (title, directions) in groups {
            if menu.numberOfItems > 0 { menu.addItem(.separator()) }
            let header = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            header.isEnabled = false
            menu.addItem(header)
            for direction in directions {
                let item = NSMenuItem(title: direction.name, action: nil, keyEquivalent: "")
                item.representedObject = direction.rawValue
                item.indentationLevel = 1
                menu.addItem(item)
            }
        }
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
