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
        let blocked = windows
            .map { $0.intersection(bounds) }
            .filter { !$0.isNull && $0.width > 0 && $0.height > 0 }
            // A window that covers nearly everything is a background, not a neighbor
            .filter { $0.width * $0.height < bounds.width * bounds.height * 0.9 }

        var edges: Set<CGFloat> = [bounds.minX, bounds.maxX]
        for window in blocked {
            edges.insert(window.minX)
            edges.insert(window.maxX)
        }
        let columns = edges.sorted()

        var best: CGRect?
        var bestArea: CGFloat = 0
        let end = CGRect(x: bounds.minX, y: bounds.maxY, width: 0, height: 0)

        // Between every pair of vertical edges, look for the tallest gap
        for (index, left) in columns.enumerated() {
            for right in columns.dropFirst(index + 1) where right - left >= smallestSize.width {
                let inColumn = blocked
                    .filter { $0.minX < right && $0.maxX > left }
                    .sorted { $0.minY < $1.minY }

                var top = bounds.minY
                for window in inColumn + [end] {
                    let height = window.minY - top
                    let area = (right - left) * height
                    if height >= smallestSize.height, area > bestArea {
                        best = CGRect(x: left, y: top, width: right - left, height: height)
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
