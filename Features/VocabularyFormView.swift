//
//  VocabularyFormView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI

@MainActor
struct VocabularyFormView: View {
    let store: VocabularyStore
    let note: LanguageNote?
    private let initial: VocabularyFormState
    @State private var form: VocabularyFormState
    @State private var discard = false
    @State private var saving = false
    @State private var failure: String?
    @Environment(\.dismiss) private var dismiss

    init(store: VocabularyStore, note: LanguageNote? = nil) {
        self.store = store
        self.note = note
        let initial = VocabularyFormState(note: note)
        self.initial = initial
        _form = State(initialValue: initial)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Palabra") {
                    TextField("Palabra", text: $form.word)
                        .textInputAutocapitalization(.never)
                }
                Section("Traducciones") {
                    ForEach(form.translations.indices, id: \.self) { index in
                        HStack {
                            TextField("Traducción \(index + 1)", text: $form.translations[index])
                            if form.translations.count > 1 {
                                Button(role: .destructive) { form.translations.remove(at: index) } label: {
                                    Image(systemName: "minus.circle")
                                }.buttonStyle(.borderless)
                                    .accessibilityLabel("Eliminar traducción \(index + 1)")
                            }
                        }
                    }
                    Button { form.translations.append("") } label: {
                        Label("Agregar traducción", systemImage: "plus.circle")
                    }
                }
                Section("Nivel de aprendizaje") {
                    Picker("Nivel", selection: $form.gamy) {
                        if LearningLevel(rawValue: form.gamy) == nil {
                            Text("Sin clasificar").tag(form.gamy)
                        }
                        ForEach(LearningLevel.allCases, id: \.rawValue) { level in
                            Text(level.title).tag(level.rawValue)
                        }
                    }
                }
                if let failure { Section { Text(failure).foregroundStyle(.red) } }
            }
            .disabled(saving)
            .navigationTitle(note == nil ? "Nueva palabra" : "Editar palabra")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { if form != initial { discard = true } else { dismiss() } }.disabled(saving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { Task { await submit() } }
                        .disabled(form.input == nil || saving || store.isBusy)
                }
            }
            .overlay { if saving { ProgressView("Guardando…") } }
            .confirmationDialog("¿Descartar los cambios?", isPresented: $discard, titleVisibility: .visible) {
                Button("Descartar", role: .destructive) { dismiss() }
                Button("Continuar editando", role: .cancel) { }
            }
        }
        .interactiveDismissDisabled(form != initial || saving)
    }

    private func submit() async {
        guard !saving, let input = form.input else { return }
        saving = true
        failure = nil
        defer { saving = false }
        let success: Bool
        if let note { success = await store.update(id: note.id, input: input) }
        else { success = await store.save(input) }
        if success { dismiss() }
        else { failure = store.errorMessage ?? "No se pudo guardar. Inténtalo nuevamente." }
    }
}
