//
//  LanguageNote.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

struct LanguageNote: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let date: String
    let word: String
    let translations: [String]
    let gamy: Int

    var learningLevel: LearningLevel? { LearningLevel(rawValue: gamy) }
}
