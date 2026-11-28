import Testing
@testable import App

struct LearningLevelTests {
    @Test func catalog() {
        #expect(LearningLevel.allCases.map(\.rawValue) == [1, 2, 3, 4])
        #expect(LearningLevel.allCases.map(\.title) == ["Nueva", "En aprendizaje", "Familiar", "Dominada"])
        #expect(LearningLevel(rawValue: 0) == nil)
        #expect(LearningLevel(rawValue: 5) == nil)
    }
    @Test func defaultLevel() throws {
        let input = try LanguageNoteInput(word: " Learn ", translations: [" Aprender "])
        #expect(input.gamy == 1)
        #expect(input.word == "Learn")
        #expect(input.translations == ["Aprender"])
    }
}
