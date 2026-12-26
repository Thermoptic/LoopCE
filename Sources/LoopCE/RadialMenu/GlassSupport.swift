//
//  GlassSupport.swift
//  LoopCE
//
//  What the glass themes share: a piece of a ring.
//  They are see-through without blurring what is behind: on Catalina the blur showed as a square plate.
//

import SwiftUI

/// Part of a ring with straight cut ends, around the middle of its frame. Angles are clockwise from the right.
struct RingSector: Shape {
    let center: Double
    let length: Double
    let inner: CGFloat
    let outer: CGFloat

    func path(in rect: CGRect) -> Path {
        let middle = CGPoint(x: rect.midX, y: rect.midY)
        let start = Angle(degrees: center - length / 2)
        let end = Angle(degrees: center + length / 2)

        var path = Path()
        path.addArc(center: middle, radius: outer, startAngle: start, endAngle: end, clockwise: false)
        path.addArc(center: middle, radius: inner, startAngle: end, endAngle: start, clockwise: true)
        path.closeSubpath()
        return path
    }
}
