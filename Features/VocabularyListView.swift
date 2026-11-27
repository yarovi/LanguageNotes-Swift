//
//  VocabularyListView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI


@MainActor
struct VocabularyListView: View {
    let store: VocabularyStore
    @State private var creating = false
    @State private var pendingDelete: LanguageNote?
    @State private var confirmingDelete = false

    var body: some View {
        List {
            Section { Text("\(store.totalItems) palabras").foregroundStyle(.secondary) }
            if let error = store.errorMessage {
                Section {
                    Text(error).foregroundStyle(.red)
                    Button("Reintentar") { Task { await store.refresh() } }.disabled(store.isBusy)
                }
            }
            ForEach(store.notes) { note in
                NavigationLink {
                    VocabularyDetailView(store: store, id: note.id)
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.word).font(.headline)
                        Text(note.translations.joined(separator: " · ")).foregroundStyle(.secondary)
                        Text(note.learningLevel?.title ?? "Sin clasificar").font(.caption).foregroundStyle(.secondary)
                    }
                }
                .swipeActions(allowsFullSwipe: false) {
                    Button(role: .destructive) { pendingDelete = note; confirmingDelete = true } label: {
                        Label("Eliminar", systemImage: "trash")
                    }.disabled(store.isBusy)
                }
            }
            if store.hasNextPage {
                Button { Task { await store.loadMore() } } label: {
                    if store.isLoadingMore { ProgressView() } else { Text("Cargar más") }
                }.disabled(store.isBusy)
            }
        }
        .overlay {
            if store.isLoading && store.notes.isEmpty { ProgressView() }
            else if store.isEmpty {
                ContentUnavailableView {
                    Label("Sin palabras", systemImage: "book")
                } description: { Text("Registra tu primera palabra.") }
                actions: { Button("Agregar palabra") { creating = true } }
            }
        }
        .refreshable { await store.refresh() }
        .navigationTitle("Vocabulario")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { creating = true } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Agregar palabra").disabled(store.isBusy)
            }
        }
        .sheet(isPresented: $creating) { VocabularyFormView(store: store) }
        .confirmationDialog("¿Eliminar esta palabra?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) {
                if let note = pendingDelete { Task { _ = await store.delete(id: note.id) } }
                pendingDelete = nil
            }
            Button("Cancelar", role: .cancel) { pendingDelete = nil }
        } message: { Text(pendingDelete?.word ?? "") }
    }
}
