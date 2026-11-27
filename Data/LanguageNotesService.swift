//
//  LanguageNotesService.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

struct LanguageNoteInput: Codable, Equatable, Sendable {
    let word: String
    let translations: [String]
    let gamy: Int

    init(word: String, translations: [String], gamy: Int = 1) throws {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let translations = translations.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard !word.isEmpty, !translations.isEmpty,
              translations.allSatisfy({ !$0.isEmpty }),
              LearningLevel(rawValue: gamy) != nil else {
            throw LanguageNotesError.invalidInput
        }
        self.word = word
        self.translations = translations
        self.gamy = gamy
    }
}

enum LanguageNotesError: Error, LocalizedError, Sendable {
    case invalidInput, invalidPagination, notFound, invalidConfiguration

    var errorDescription: String? {
        switch self {
        case .invalidInput: "Completa la palabra, las traducciones y el nivel."
        case .invalidPagination: "Paginación inválida."
        case .notFound: "La palabra no existe."
        case .invalidConfiguration: "Configuración de servicios inválida."
        }
    }
}

protocol LanguageNotesService: Sendable {
    func list(page: Int, pageSize: Int) async throws -> LanguageNotesPage
    func save(_ input: LanguageNoteInput) async throws -> LanguageNote
    func update(id: String, input: LanguageNoteInput) async throws -> LanguageNote
    func delete(id: String) async throws
}
