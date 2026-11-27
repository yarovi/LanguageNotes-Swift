//
//  LanguageNotesApp.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//
import SwiftUI

@main @MainActor
struct LanguageNotesApp: App {
    private let container: AppContainer?
    init() { container = try? AppContainer() }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootTabView(store: container.store)
            } else {
                ContentUnavailableView("Configuración no disponible", systemImage: "exclamationmark.triangle", description: Text("Revisa DATA_SOURCE y la configuración del proyecto. El modo remoto aún no está implementado."))
            }
        }
    }
}
