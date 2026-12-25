//
//  FreeSpace.swift
//  LoopCE
//
//  Finds the largest part of the screen that no other window covers.
//

import Cocoa

enum FreeSpace {
    private static let smallestSize = CGSize(width: 300, height: 200)

    /// The largest free rectangle inside `bounds`, or nil if there is none worth using.
    static func largest(in bounds: CGRect, avoiding windows: [CGRect]) -> CGRect? {
        // Written as plain loops with stated types: Swift 5.4 can't work out the types in longer chains

        // A window that covers nearly everything is a background, not a neighbor
        let backgroundArea: CGFloat = bounds.width * bounds.height * CGFloat(0.9)

        var blocked: [CGRect] = []
        var edges: [CGFloat] = [bounds.minX, bounds.maxX]
        for window in windows {
            let part: CGRect = window.intersection(bounds)
            if part.isNull || part.width <= 0 || part.height <= 0 { continue }
            let area: CGFloat = part.width * part.height
            if area >= backgroundArea { continue }

            blocked.append(part)
            edges.append(part.minX)
            edges.append(part.maxX)
        }
        let columns: [CGFloat] = Set<CGFloat>(edges).sorted()

        // From the top down, so that the gaps can be walked through in order
        blocked.sort { (first: CGRect, second: CGRect) -> Bool in
            first.minY < second.minY
        }

        var best: CGRect?
        var bestArea: CGFloat = 0
        let end = CGRect(x: bounds.minX, y: bounds.maxY, width: 0, height: 0)

        // Between every pair of vertical edges, look for the tallest gap
        for leftIndex in 0 ..< columns.count {
            for rightIndex in (leftIndex + 1) ..< columns.count {
                let left: CGFloat = columns[leftIndex]
                let right: CGFloat = columns[rightIndex]
                let width: CGFloat = right - left
                if width < smallestSize.width { continue }

                var inColumn: [CGRect] = []
                for window in blocked {
                    if window.minX >= right { continue }
                    if window.maxX <= left { continue }
                    inColumn.append(window)
                }
                inColumn.append(end)

                var top: CGFloat = bounds.minY
                for window in inColumn {
                    let height: CGFloat = window.minY - top
                    let area: CGFloat = width * height
                    if height >= smallestSize.height && area > bestArea {
                        best = CGRect(x: left, y: top, width: width, height: height)
                        bestArea = area
                    }
                    top = max(top, window.maxY)
                }
            }
        }
        return best
    }

    /// The frames of the other ordinary windows that are on screen.
    static func otherWindows(than id: CGWindowID) -> [CGRect] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return [] }

        return list.compactMap { info in
            guard
                (info[kCGWindowLayer as String] as? NSNumber)?.intValue == 0,
                (info[kCGWindowNumber as String] as? NSNumber)?.uint32Value != id,
                ((info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 1) > 0,
                let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                frame.width > 100, frame.height > 100
            else {
                return nil
            }
            return frame
        }
    }
}
