//
//  VocabularyFormState.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation


struct VocabularyFormState: Equatable {
    var word: String
    var translations: [String]
    var gamy: Int

    init(note: LanguageNote? = nil) {
        word = note?.word ?? ""
        translations = note?.translations ?? [""]
        if translations.isEmpty { translations = [""] }
        gamy = note?.gamy ?? 1
    }

    var input: LanguageNoteInput? {
        try? LanguageNoteInput(word: word, translations: translations, gamy: gamy)
    }
}
