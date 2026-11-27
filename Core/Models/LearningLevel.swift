//
//  LearningLevel.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

enum LearningLevel: Int, CaseIterable, Codable, Sendable {
    case new = 1, learning, familiar, mastered

    var title: String {
        switch self {
        case .new: "Nueva"
        case .learning: "En aprendizaje"
        case .familiar: "Familiar"
        case .mastered: "Dominada"
        }
    }
}
