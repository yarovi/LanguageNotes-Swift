//
//  RootTabView.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation
import SwiftUI

@MainActor
struct RootTabView: View {
    let store: VocabularyStore

    var body: some View {
        TabView {
            NavigationStack {
                VocabularyListView(store: store)
            }
            .tabItem { Label("Vocabulario", systemImage: "book") }
            NavigationStack {
                WordWorldView(store: store)
            }
            .tabItem { Label("Explorar", systemImage: "globe") }
        }
        .task { await store.loadIfNeeded() }
    }
}


/*v1
@MainActor
struct RootTabView: View {
    let store: VocabularyStore

    var body: some View {
        TabView {
            NavigationStack {
                VocabularyListView(store: store)
            }
            .tabItem { Label("Vocabulario", systemImage: "book") }
            NavigationStack {
                ContentUnavailableView("Word World", systemImage: "globe", description: Text("\(store.totalItems) palabras registradas. La esfera interactiva llegará en la siguiente etapa."))
                    .navigationTitle("Explorar")
            }
            .tabItem { Label("Explorar", systemImage: "globe") }
        }
        .task { await store.loadIfNeeded() }
    }
}
*/

/* v0
@MainActor
struct RootTabView: View {
    let store: VocabularyStore

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    Section("Modo simulado") {
                        Text("\(store.totalItems) palabras")
                    }
                    ForEach(store.notes) { note in
                        VStack(alignment: .leading) {
                            Text(note.word).font(.headline)
                            Text(note.translations.joined(separator: " · "))
                                .foregroundStyle(.secondary)
                        }
                    }
                    if store.hasNextPage {
                        Button("Cargar más") { Task { await store.loadMore() } }
                            .disabled(store.isBusy)
                    }
                    if let error = store.errorMessage {
                        Text(error).foregroundStyle(.secondary)
                        Button("Reintentar") { Task { await store.refresh() } }
                    }
                }
                .overlay { if store.isLoading && store.notes.isEmpty { ProgressView() } }
                .refreshable { await store.refresh() }
                .navigationTitle("Vocabulario")
            }
            .tabItem { Label("Vocabulario", systemImage: "book") }
            NavigationStack {
                ContentUnavailableView("Word World", systemImage: "globe", description: Text("\(store.totalItems) palabras registradas. La esfera interactiva llegará en la siguiente etapa."))
                    .navigationTitle("Explorar")
            }
            .tabItem { Label("Explorar", systemImage: "globe") }
        }
        .task { await store.loadIfNeeded() }
    }
}
*/
