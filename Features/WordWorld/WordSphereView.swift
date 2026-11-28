//
//  WordSphereView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI

@MainActor
struct WordSphereView: View {
    let notes: [LanguageNote]
    let paused: Bool
    let onSelect: (String) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var yaw = 0.0
    @State private var pitch = 0.0
    @State private var lastDrag = CGSize.zero
    @State private var dragging = false
    @State private var anchor = Date()
    @State private var accumulated = 0.0

    private var running: Bool { !paused && !reduceMotion && !dragging }
    private func angle(at date: Date) -> Double {
        yaw + accumulated + (running ? max(0, date.timeIntervalSince(anchor)) * 0.17 : 0)
    }
    private func color(_ note: LanguageNote) -> Color {
        switch note.learningLevel {
        case .new: colorScheme == .dark ? .gray : .secondary
        case .learning: .blue
        case .familiar: colorScheme == .dark ? .green : Color(red: 0.08, green: 0.48, blue: 0.28)
        case .mastered: colorScheme == .dark ? .orange : Color(red: 0.65, green: 0.38, blue: 0.02)
        case nil: .primary
        }
    }
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !running)) { timeline in
            GeometryReader { geo in
                let radius = max(0, min(geo.size.width, geo.size.height) * 0.42)
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let points = WordSphereLayout.points(count: notes.count, yaw: angle(at: timeline.date), pitch: pitch)
                Canvas { context, _ in
                    let bounds = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: bounds), with: .radialGradient(
                        Gradient(colors: [.blue.opacity(colorScheme == .dark ? 0.24 : 0.09), .blue.opacity(0.015)]),
                        center: center, startRadius: 0, endRadius: max(1, radius)))
                    context.stroke(Path(ellipseIn: bounds), with: .color(.secondary.opacity(0.13)), lineWidth: 1)
                    context.stroke(Path(ellipseIn: bounds.insetBy(dx: radius * 0.55, dy: 0)), with: .color(.secondary.opacity(0.07)))
                    context.stroke(Path(ellipseIn: bounds.insetBy(dx: 0, dy: radius * 0.55)), with: .color(.secondary.opacity(0.07)))
                }
                ForEach(visible(points: points, center: center, radius: radius), id: \.index) { item in
                    let note = notes[item.index]
                    Button { onSelect(note.id) } label: {
                        Text(note.word)
                            .font(.system(size: item.fontSize, weight: item.depth > 0.55 ? .semibold : .medium))
                            .lineLimit(1)
                            .foregroundStyle(color(note))
                            .opacity(item.opacity)
                            .padding(.horizontal, 4)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(item.position)
                    .zIndex(item.depth)
                    .allowsHitTesting(item.depth >= -0.12)
                }
            }
        }
        .frame(height: 350)
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 8)
            .onChanged { value in
                if !dragging { dragging = true }
                yaw += Double(value.translation.width - lastDrag.width) * 0.012
                pitch += Double(value.translation.height - lastDrag.height) * 0.008
                lastDrag = value.translation
            }
            .onEnded { _ in lastDrag = .zero; dragging = false })
        .onChange(of: running) { wasRunning, isRunning in
            let now = Date()
            if wasRunning { accumulated += max(0, now.timeIntervalSince(anchor)) * 0.17 }
            if isRunning { anchor = now }
        }
        .onAppear { anchor = Date() }
        .accessibilityHidden(true)
    }

    private struct LabelPoint {
        let index: Int
        let position: CGPoint
        let fontSize: CGFloat
        let depth: Double
        let opacity: Double
    }
    private func visible(points: [WordSphereLayout.Point], center: CGPoint, radius: CGFloat) -> [LabelPoint] {
        var occupied: [CGRect] = []
        var result: [LabelPoint] = []
        for point in points {
            let depth = (point.depth + 1) / 2
            let size = CGFloat(11 + depth * 12)
            let perspective = CGFloat(0.88 + depth * 0.12)
            let rawX = center.x + CGFloat(point.x) * radius * perspective
            let rawY = center.y + CGFloat(point.y) * radius * perspective
            let width = CGFloat(notes[point.index].word.count) * size * 0.85 + 12
            let halfWidth = min(width / 2, center.x)
            let position = CGPoint(x: min(max(rawX, halfWidth), center.x * 2 - halfWidth), y: rawY)
            let rect = CGRect(x: position.x - halfWidth, y: position.y - 22, width: halfWidth * 2, height: 44)
            guard rect.minX >= 0, rect.maxX <= center.x * 2, !occupied.contains(where: { $0.intersects(rect) }) else { continue }
            occupied.append(rect)
            result.append(LabelPoint(index: point.index, position: position, fontSize: size, depth: point.depth, opacity: 0.24 + depth * 0.76))
        }
        return result
    }
}

/* v0
@MainActor
struct WordSphereView: View {
    let notes: [LanguageNote]
    let paused: Bool
    let onSelect: (String) -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var yaw = 0.0
    @State private var pitch = 0.0
    @State private var lastDrag = CGSize.zero
    @State private var dragging = false
    @State private var anchor = Date()
    @State private var accumulated = 0.0

    private var running: Bool { !paused && !reduceMotion && !dragging }
    private func angle(at date: Date) -> Double {
        yaw + accumulated + (running ? max(0, date.timeIntervalSince(anchor)) * 0.22 : 0)
    }
    private func color(_ note: LanguageNote) -> Color {
        switch note.learningLevel {
        case .new: .secondary
        case .learning: .blue
        case .familiar: .green
        case .mastered: .orange
        case nil: .primary
        }
    }
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !running)) { timeline in
            GeometryReader { geo in
                let radius = max(0, min(geo.size.width, geo.size.height) * 0.36)
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let points = WordSphereLayout.points(count: notes.count, yaw: angle(at: timeline.date), pitch: pitch)
                Canvas { context, _ in
                    let bounds = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: bounds), with: .color(.blue.opacity(0.04)))
                    context.stroke(Path(ellipseIn: bounds), with: .color(.secondary.opacity(0.25)), lineWidth: 1)
                    context.stroke(Path(ellipseIn: bounds.insetBy(dx: radius * 0.55, dy: 0)), with: .color(.secondary.opacity(0.15)))
                    context.stroke(Path(ellipseIn: bounds.insetBy(dx: 0, dy: radius * 0.55)), with: .color(.secondary.opacity(0.15)))
                }
                ForEach(visible(points: points, center: center, radius: radius), id: \.index) { item in
                    let note = notes[item.index]
                    Button { onSelect(note.id) } label: {
                        Text(note.word)
                            .font(.system(size: item.fontSize, weight: .medium))
                            .lineLimit(1)
                            .foregroundStyle(color(note))
                            .padding(.horizontal, 4)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .position(item.position)
                }
            }
        }
        .frame(height: 320)
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 8)
            .onChanged { value in
                if !dragging { dragging = true }
                yaw += Double(value.translation.width - lastDrag.width) * 0.012
                pitch += Double(value.translation.height - lastDrag.height) * 0.008
                lastDrag = value.translation
            }
            .onEnded { _ in lastDrag = .zero; dragging = false })
        .onChange(of: running) { wasRunning, isRunning in
            let now = Date()
            if wasRunning { accumulated += max(0, now.timeIntervalSince(anchor)) * 0.22 }
            if isRunning { anchor = now }
        }
        .onAppear { anchor = Date() }
        .accessibilityHidden(true)
    }

    private struct LabelPoint {
        let index: Int
        let position: CGPoint
        let fontSize: CGFloat
    }
    private func visible(points: [WordSphereLayout.Point], center: CGPoint, radius: CGFloat) -> [LabelPoint] {
        var occupied: [CGRect] = []
        var result: [LabelPoint] = []
        for point in points where point.depth >= -0.12 {
            let size = CGFloat(13 + max(0, point.depth) * 5)
            let position = CGPoint(x: center.x + CGFloat(point.x) * radius, y: center.y + CGFloat(point.y) * radius)
            let width = CGFloat(notes[point.index].word.count) * size * 0.85 + 12
            let rect = CGRect(x: position.x - width / 2, y: position.y - 22, width: width, height: 44)
            guard rect.minX >= 0, rect.maxX <= center.x * 2, !occupied.contains(where: { $0.intersects(rect) }) else { continue }
            occupied.append(rect)
            result.append(LabelPoint(index: point.index, position: position, fontSize: size))
        }
        return result
    }
}
*/
