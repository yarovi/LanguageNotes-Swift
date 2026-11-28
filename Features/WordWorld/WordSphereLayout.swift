//
//  WordSphereLayout.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation


struct WordSphereLayout {
    struct Point {
        let index: Int
        let x: Double
        let y: Double
        let depth: Double
    }
    static func points(count: Int, yaw: Double, pitch: Double) -> [Point] {
        guard count > 0 else { return [] }
        return (0..<count).map { i in
            let y = 1 - 2 * (Double(i) + 0.5) / Double(count)
            let radius = sqrt(max(0, 1 - y * y))
            let angle = Double(i) * 2.3999632297 + yaw + .pi / 2
            let x = radius * cos(angle)
            let z = radius * sin(angle)
            return Point(index: i, x: x, y: y * cos(pitch) - z * sin(pitch), depth: y * sin(pitch) + z * cos(pitch))
        }.sorted { $0.depth > $1.depth }
    }
}
