//
//  MockLanguageNotesService.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

actor MockLanguageNotesService: LanguageNotesService {
    private var notes: [LanguageNote]
    init(notes: [LanguageNote] = []) { self.notes = notes }

    func list(page: Int, pageSize: Int) async throws -> LanguageNotesPage {
        try Task.checkCancellation()
        guard page > 0, pageSize > 0 else { throw LanguageNotesError.invalidPagination }
        let (offset, overflow) = (page - 1).multipliedReportingOverflow(by: pageSize)
        guard !overflow else { throw LanguageNotesError.invalidPagination }
        let data = Array(notes.dropFirst(offset).prefix(pageSize))
        let pages = notes.count / pageSize + (notes.count % pageSize == 0 ? 0 : 1)
        return LanguageNotesPage(success: true, data: data, pagination: .init(page: page, pageSize: pageSize, totalItems: notes.count, totalPages: pages))
    }

    func save(_ input: LanguageNoteInput) async throws -> LanguageNote {
        try Task.checkCancellation()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        let note = LanguageNote(id: UUID().uuidString, date: formatter.string(from: Date()), word: input.word, translations: input.translations, gamy: input.gamy)
        notes.insert(note, at: 0)
        return note
    }

    func update(id: String, input: LanguageNoteInput) async throws -> LanguageNote {
        try Task.checkCancellation()
        guard let index = notes.firstIndex(where: { $0.id == id }) else { throw LanguageNotesError.notFound }
        let note = LanguageNote(id: id, date: notes[index].date, word: input.word, translations: input.translations, gamy: input.gamy)
        notes[index] = note
        return note
    }

    func delete(id: String) async throws {
        try Task.checkCancellation()
        guard let index = notes.firstIndex(where: { $0.id == id }) else { throw LanguageNotesError.notFound }
        notes.remove(at: index)
    }
}
