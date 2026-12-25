//
//  ReservedArea.swift
//  LoopCE
//
//  Strips along the screen edges that windows must not cover, like the menu bar. macOS has no public way for
//  an app to reserve screen space, so LoopCE leaves the strips out of its own actions, and moves other
//  windows out of them after the fact.
//
//  The build also runs on Swift 5.4, which doesn't convert between CGFloat and Double by itself.
//

import Cocoa

struct ReservedArea: Codable, Hashable {
    var top: CGFloat
    var bottom: CGFloat
    var left: CGFloat
    var right: CGFloat

    static let zero = ReservedArea(top: 0, bottom: 0, left: 0, right: 0)

    /// Some of the screen is always left over, however large the numbers are.
    private static let smallestSide: CGFloat = 200

    /// What is left of `free`, in top-left based coordinates.
    func apply(on free: CGRect) -> CGRect {
        let insetLeft = min(left, max(free.width - ReservedArea.smallestSide, 0))
        let insetRight = min(right, max(free.width - ReservedArea.smallestSide - insetLeft, 0))
        let insetTop = min(top, max(free.height - ReservedArea.smallestSide, 0))
        let insetBottom = min(bottom, max(free.height - ReservedArea.smallestSide - insetTop, 0))

        return CGRect(
            x: free.minX + insetLeft,
            y: free.minY + insetTop,
            width: free.width - insetLeft - insetRight,
            height: free.height - insetTop - insetBottom
        )
    }

    /// Where a window has to be to stay out of the strips. It keeps its size if there is room for it, and
    /// edges without a strip are left alone, so a window can still hang off the screen there.
    func frame(keepingOut window: CGRect, of free: CGRect) -> CGRect {
        let usable = apply(on: free)
        let horizontal = ReservedArea.clamp(
            start: window.minX,
            length: window.width,
            low: left > 0 ? usable.minX : min(window.minX, free.minX),
            high: right > 0 ? usable.maxX : max(window.maxX, free.maxX)
        )
        let vertical = ReservedArea.clamp(
            start: window.minY,
            length: window.height,
            low: top > 0 ? usable.minY : min(window.minY, free.minY),
            high: bottom > 0 ? usable.maxY : max(window.maxY, free.maxY)
        )
        return CGRect(x: horizontal.0, y: vertical.0, width: horizontal.1, height: vertical.1)
    }

    private static func clamp(start: CGFloat, length: CGFloat, low: CGFloat, high: CGFloat) -> (CGFloat, CGFloat) {
        let newLength = min(length, high - low)
        return (min(max(start, low), high - newLength), newLength)
    }
}

/// Moves windows out of the reserved strips when something else put them there: the green button,
/// dragging, or an app restoring its windows.
final class ReservedAreaKeeper {
    private var timer: Timer?

    /// Where each window ended up last time, so that one that refuses to move isn't pushed forever
    private var results: [CGWindowID: CGRect] = [:]
    private var lastArea = ReservedArea.zero

    func start() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.check()
        }
    }

    private func check() {
        let area = Defaults[.reservedArea]
        if area != lastArea {
            lastArea = area
            results = [:]
        }

        guard
            area != .zero,
            Defaults[.keepWindowsOutOfReservedArea],
            // Not while a window is being dragged or resized
            NSEvent.pressedMouseButtons == 0,
            AccessibilityManager.getStatus(),
            let list = CGWindowListCopyWindowInfo(
                [.optionOnScreenOnly, .excludeDesktopElements],
                kCGNullWindowID
            ) as? [[String: Any]]
        else {
            return
        }

        for info in list {
            guard
                (info[kCGWindowLayer as String] as? NSNumber)?.intValue == 0,
                let pid = (info[kCGWindowOwnerPID as String] as? NSNumber)?.int32Value,
                pid != ProcessInfo.processInfo.processIdentifier,
                let id = (info[kCGWindowNumber as String] as? NSNumber)?.uint32Value,
                let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                frame != results[id],
                let screen = screenShowing(frame),
                needsMoving(frame, on: screen, area: area),
                let window = findWindow(withID: id, pid: pid)
            else {
                continue
            }

            guard window.subrole == .standardWindow, !window.fullscreen, !window.isAppExcluded else {
                results[id] = frame
                continue
            }

            window.setFrame(area.frame(keepingOut: window.frame, of: screen.menuFreeFrame))
            results[id] = window.frame
        }
    }

    private func needsMoving(_ frame: CGRect, on screen: NSScreen, area: ReservedArea) -> Bool {
        // A full screen window covers the whole display, menu bar included
        if frame == screen.displayBounds { return false }
        let target = area.frame(keepingOut: frame, of: screen.menuFreeFrame)
        return !target.approximatelyEqual(to: frame, tolerance: 1)
    }

    /// The screen that shows most of the window
    private func screenShowing(_ frame: CGRect) -> NSScreen? {
        func visible(_ screen: NSScreen) -> CGFloat {
            let part = screen.displayBounds.intersection(frame)
            return part.isNull ? 0 : part.size.area
        }
        let best = NSScreen.screens.max { visible($0) < visible($1) }
        return best.flatMap { visible($0) > 0 ? $0 : nil }
    }

    private func findWindow(withID id: CGWindowID, pid: pid_t) -> Window? {
        let app = AXUIElementCreateApplication(pid)
        guard
            let elements: [AXUIElement] = try? app.getValue(.windows),
            let element = elements.first(where: { (try? $0.getWindowID()) == id })
        else {
            return nil
        }
        return try? Window(element: element)
    }
}
