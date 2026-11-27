//
//  VocabularyDetailView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI

@MainActor
struct VocabularyDetailView: View {
    let store: VocabularyStore
    let id: String
    @State private var editing = false
    @State private var confirmingDelete = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let note = store.notes.first(where: { $0.id == id }) {
                List {
                    Section("Palabra") { Text(note.word).font(.largeTitle.bold()) }
                    Section("Traducciones") {
                        ForEach(Array(note.translations.enumerated()), id: \.offset) { entry in Text(entry.element) }
                    }
                    Section("Información") {
                        LabeledContent("Fecha", value: note.date)
                        LabeledContent("Nivel", value: note.learningLevel?.title ?? "Sin clasificar (\(note.gamy))")
                    }
                    if let error = store.errorMessage { Section { Text(error).foregroundStyle(.red) } }
                    Section {
                        Button("Eliminar palabra", role: .destructive) { confirmingDelete = true }.disabled(store.isBusy)
                    }
                }
                .toolbar { ToolbarItem(placement: .primaryAction) { Button("Editar") { editing = true }.disabled(store.isBusy) } }
                .sheet(isPresented: $editing) { VocabularyFormView(store: store, note: note) }
            } else {
                ContentUnavailableView("Palabra no disponible", systemImage: "book.closed")
            }
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("¿Eliminar esta palabra?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) { Task { if await store.delete(id: id) { dismiss() } } }
            Button("Cancelar", role: .cancel) { }
        } message: { Text("Esta acción no se puede deshacer.") }
        .overlay { if store.isMutating && !editing { ProgressView() } }
    }
}
