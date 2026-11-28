//
//  WordCardView.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import SwiftUI


struct WordCardView: View {
    let note: LanguageNote
    @State private var revealed = false
    var body: some View {
        VStack(spacing: 20) {
            Text(note.word).font(.largeTitle.bold())
            Text(note.learningLevel?.title ?? "Nivel \(note.gamy)").foregroundStyle(.secondary)
            if revealed {
                ForEach(Array(note.translations.enumerated()), id: \.offset) { _, translation in
                    Text(translation).font(.title3)
                }
            }
            Button(revealed ? "Ocultar traducciones" : "Revelar traducciones") { revealed.toggle() }
                .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
