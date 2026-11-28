import Foundation
import Testing
@testable import App

struct WordOrganizationTests {
    @Test func localOrganization() async throws {
        let notes = [LanguageNote(id: "a", date: "26/11/2026", word: "Learn", translations: ["Aprender"], gamy: 1)]
        let result = try await DefaultOrganization().organize(words: notes)
        #expect(result.groups.isEmpty)
        #expect(result.orderedIDs == ["a"])
    }
    @Test func overlappingGroups() {
        let result = WordOrganization(groups: [.init(id: "1", name: "Viajes", wordIds: ["a", "b"]), .init(id: "2", name: "Trabajo", wordIds: ["b", "c"])], ungroupedWordIds: ["d", "a"])
        #expect(result.orderedIDs == ["a", "b", "c", "d"])
    }
    @Test func geometry() {
        #expect(WordSphereLayout.points(count: 0, yaw: 0, pitch: 0).isEmpty)
        let points = WordSphereLayout.points(count: 20, yaw: 0.7, pitch: 0.3)
        #expect(Set(points.map(\.index)) == Set(0..<20))
        for point in points {
            #expect(abs(point.x * point.x + point.y * point.y + point.depth * point.depth - 1) < 0.000001)
        }
    }
}
