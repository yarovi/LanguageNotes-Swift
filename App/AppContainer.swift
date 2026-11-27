//
//  AppContainer.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

@MainActor
struct AppContainer {
    let store: VocabularyStore
    
    init(bundle: Bundle = .main)
    throws {
        print("DATA_SOURCE:", bundle.object(
                    forInfoDictionaryKey: "DATA_SOURCE"
                ) ?? "NO DEFINIDO")
        let keys = ["DATA_SOURCE", "LIST_URL", "SAVE_URL", "UPDATE_URL", "DELETE_URL"]
        let values = Dictionary(uniqueKeysWithValues: keys.compactMap { key in
            (bundle.object(forInfoDictionaryKey: key) as? String).map { (key, $0) }
        })
        guard values["DATA_SOURCE"] != nil else { throw LanguageNotesError.invalidConfiguration }
        let configuration = try AppConfiguration(values: values)
        // Remote mode is deliberately unavailable until the HTTP contract is confirmed.
        guard configuration.dataSource == .mock else { throw LanguageNotesError.invalidConfiguration }
        store = VocabularyStore(service: MockLanguageNotesService(notes: [
            LanguageNote(id: "demo0001", date: "26/11/2026", word: "Upset", translations: ["Decepcionado", "Molesto"], gamy: 1),
            LanguageNote(id: "demo0002", date: "26/11/2026", word: "Achieve", translations: ["Lograr", "Alcanzar"], gamy: 2)
        ]))
    }
}
