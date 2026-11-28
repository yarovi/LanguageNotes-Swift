import Testing
@testable import App

@MainActor
struct VocabularyTests {
    @Test func crudAndPagination() async throws {
        let service = MockLanguageNotesService()
        let store = VocabularyStore(service: service, pageSize: 1)
        await store.loadIfNeeded()
        #expect(store.isEmpty)
        let first = try LanguageNoteInput(word: "Upset", translations: ["Molesto"])
        let second = try LanguageNoteInput(word: "Learn", translations: ["Aprender"])
        #expect(await store.save(first))
        #expect(await store.save(second))
        #expect(store.totalItems == 2)
        #expect(store.hasNextPage)
        await store.loadMore()
        #expect(store.notes.count == 2)
        let note = try #require(store.notes.first { $0.word == "Upset" })
        let edited = try LanguageNoteInput(word: "Upset", translations: ["Molesto", "Decepcionado"], gamy: 3)
        #expect(await store.update(id: note.id, input: edited))
        let updated = try #require(store.notes.first { $0.id == note.id })
        #expect(updated.date == note.date)
        #expect(updated.translations == edited.translations)
        #expect(updated.gamy == 3)
        #expect(await store.delete(id: note.id))
        #expect(store.totalItems == 1)
        #expect(!store.notes.contains { $0.id == note.id })
    }

    @Test func invalidInput() {
        #expect(throws: LanguageNotesError.invalidInput) {
            try LanguageNoteInput(word: " ", translations: ["Hola"])
        }
        #expect(throws: LanguageNotesError.invalidInput) {
            try LanguageNoteInput(word: "Hello", translations: [])
        }
    }
}
