//
//  Pagination.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

nonisolated struct Pagination: Codable, Equatable, Sendable {
    let page: Int
    let pageSize: Int
    let totalItems: Int
    let totalPages: Int

    var hasNextPage: Bool { page < totalPages }
}

nonisolated struct LanguageNotesPage: Codable, Sendable {
    let success: Bool
    let data: [LanguageNote]
    let pagination: Pagination
}
