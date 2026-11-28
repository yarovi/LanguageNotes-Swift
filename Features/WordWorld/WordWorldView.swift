//
//  WordWorldView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI

@MainActor
struct WordWorldView: View {
    let store: VocabularyStore
    var organizationProvider: any WordOrganizationProvider = DefaultOrganization()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.dynamicTypeSize) private var dynamicType
    @State private var paused = false
    @State private var staticMode = false
    @State private var selectedID: String?
    @State private var organization: WordOrganization?
    @State private var organizationError = false
    @State private var subset = 0
    private let subsetSize = 20

    private var ordered: [LanguageNote] {
        let byID = Dictionary(uniqueKeysWithValues: store.notes.map { ($0.id, $0) })
        let ids = organization?.orderedIDs ?? []
        let known = Set(ids)
        return ids.compactMap { byID[$0] } + store.notes.filter { !known.contains($0.id) }
    }
    private var subsetCount: Int { max(1, (ordered.count + subsetSize - 1) / subsetSize) }
    private var currentSubset: Int { min(subset, subsetCount - 1) }
    private var visibleNotes: [LanguageNote] { Array(ordered.dropFirst(currentSubset * subsetSize).prefix(subsetSize)) }
    private var useList: Bool { staticMode || reduceMotion || voiceOver || dynamicType.isAccessibilitySize }
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("\(store.totalItems) palabras").font(.title2.bold())
                Text("\(store.notes.count) cargadas").foregroundStyle(.secondary)
                if store.notes.isEmpty && store.isBusy { ProgressView() }
                else if store.notes.isEmpty && store.errorMessage == nil {
                    ContentUnavailableView("Tu mundo está vacío", systemImage: "globe", description: Text("Registra palabras desde Vocabulario."))
                } else if !store.notes.isEmpty {
                    Toggle("Vista estática", isOn: $staticMode)
                    if useList {
                        ForEach(visibleNotes) { note in
                            Button { select(note.id) } label: {
                                HStack { Text(note.word); Spacer(); Image(systemName: "chevron.right") }
                            }.buttonStyle(.bordered)
                        }
                    } else {
                        WordSphereView(notes: visibleNotes, paused: paused || selectedID != nil, onSelect: select)
                        Button(paused ? "Reanudar" : "Pausar", systemImage: paused ? "play" : "pause") { paused.toggle() }
                        Text("Desliza para girar · Toca una palabra").font(.caption).foregroundStyle(.secondary)
                    }
                    HStack {
                        Button("Anterior", systemImage: "chevron.left") { subset = max(0, currentSubset - 1) }.disabled(currentSubset == 0)
                        Spacer()
                        Text("\(currentSubset + 1)/\(subsetCount)").monospacedDigit()
                        Spacer()
                        Button("Siguiente", systemImage: "chevron.right") { subset = currentSubset + 1 }.disabled(currentSubset + 1 >= subsetCount)
                    }.font(.subheadline)
                    if let selectedID, let note = store.notes.first(where: { $0.id == selectedID }) {
                        WordCardView(note: note).id(note.id)
                        Button("Volver a explorar") { self.selectedID = nil }
                    }
                    if store.hasNextPage {
                        Button("Cargar más palabras") { Task { await store.loadMore() } }.disabled(store.isBusy)
                    }
                    if store.isLoadingMore { ProgressView() }
                }
                if let error = store.errorMessage {
                    Text(error).foregroundStyle(.secondary)
                    Button("Reintentar") { Task { await store.refresh() } }.disabled(store.isBusy)
                }
                if organizationError { Text("Organización no disponible. Se muestra el orden original.").font(.caption) }
            }.padding()
        }
        .navigationTitle("Explorar")
        .refreshable { await store.refresh() }
        .task(id: store.notes) {
            let snapshot = store.notes
            do {
                let result = try await organizationProvider.organize(words: snapshot)
                try Task.checkCancellation()
                organization = result
                organizationError = false
            } catch is CancellationError { } catch {
                guard !Task.isCancelled else { return }
                organization = nil
                organizationError = true
            }
            if let selectedID, !store.notes.contains(where: { $0.id == selectedID }) { self.selectedID = nil }
        }
    }
    private func select(_ id: String) { selectedID = id }
}
