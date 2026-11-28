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

    init(bundle: Bundle = .main) throws {
        let keys = ["DATA_SOURCE", "LIST_URL", "SAVE_URL", "UPDATE_URL", "DELETE_URL"]

        let values = Dictionary(uniqueKeysWithValues: keys.compactMap { key in
            (bundle.object(forInfoDictionaryKey: key) as? String).map { (key, $0) }
        })

        guard values["DATA_SOURCE"] != nil else {
            throw LanguageNotesError.invalidConfiguration
        }

        let configuration = try AppConfiguration(values: values)

        // Only mock mode is available until the HTTP contract is confirmed.
        // Remote mode is deliberately unavailable until the HTTP contract is confirmed.
        /*guard configuration.dataSource == .mock else {
            throw LanguageNotesError.invalidConfiguration
        }*/
        // remote mode is deliberately unavailable until the HTTP contract is confirmed.
        if configuration.dataSource == .remote {
            self.store = VocabularyStore(
                service: RemoteLanguageNotesService(
                    configuration: configuration
                )
            )
            return
        }
        store = VocabularyStore(service: MockLanguageNotesService(notes: [
                    LanguageNote(id: "demo0001", date: "26/11/2026", word: "Upset", translations: ["Decepcionado", "Molesto"], gamy: 1),
                    LanguageNote(id: "demo0002", date: "26/11/2026", word: "Achieve", translations: ["Lograr", "Alcanzar"], gamy: 2),
                    LanguageNote(id: "demo0003", date: "25/11/2026", word: "Reluctant", translations: ["Reacio", "Dubitativo"], gamy: 3),
                    LanguageNote(id: "demo0004", date: "25/11/2026", word: "Thorough", translations: ["Minucioso", "Exhaustivo"], gamy: 2),
                    LanguageNote(id: "demo0005", date: "24/11/2026", word: "Overwhelm", translations: ["Abrumar", "Superar"], gamy: 2),
                    LanguageNote(id: "demo0006", date: "24/11/2026", word: "Stubborn", translations: ["Terco", "Obstinado"], gamy: 1),
                    LanguageNote(id: "demo0007", date: "23/11/2026", word: "Acknowledge", translations: ["Reconocer", "Admitir"], gamy: 3),
                    LanguageNote(id: "demo0008", date: "23/11/2026", word: "Scarce", translations: ["Escaso", "Insuficiente"], gamy: 2),
                    LanguageNote(id: "demo0009", date: "22/11/2026", word: "Eager", translations: ["Ansioso", "Entusiasmado"], gamy: 1),
                    LanguageNote(id: "demo0010", date: "22/11/2026", word: "Baffle", translations: ["Desconcertar", "Confundir"], gamy: 3),
                    LanguageNote(id: "demo0011", date: "21/11/2026", word: "Reliable", translations: ["Confiable", "Fiable"], gamy: 1),
                    LanguageNote(id: "demo0012", date: "21/11/2026", word: "Dwindle", translations: ["Disminuir", "Reducirse"], gamy: 3),
                    LanguageNote(id: "demo0013", date: "20/11/2026", word: "Insight", translations: ["Perspicacia", "Comprensión"], gamy: 2),
                    LanguageNote(id: "demo0014", date: "20/11/2026", word: "Wary", translations: ["Cauteloso", "Desconfiado"], gamy: 2),
                    LanguageNote(id: "demo0015", date: "19/11/2026", word: "Enhance", translations: ["Mejorar", "Realzar"], gamy: 1)
                ]))
    }
}

