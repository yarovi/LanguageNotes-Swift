//
//  RemoteLanguageNoteService.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

actor RemoteLanguageNotesService: LanguageNotesService {
    private let configuration: AppConfiguration
    private let client: APIClient
    // Preserve server-generated dates when update responses omit them.
    private var dates: [String: String] = [:]

    init(configuration: AppConfiguration, client: APIClient = APIClient()) {
        self.configuration = configuration
        self.client = client
    }

    private func endpoint(_ key: String) throws -> URL {
        guard configuration.dataSource == .remote,
              let url = configuration.endpoints[key] else {
            throw LanguageNotesError.invalidConfiguration
        }
        return url
    }

    func list(page: Int, pageSize: Int) async throws -> LanguageNotesPage {
        guard page > 0, pageSize > 0 else { throw LanguageNotesError.invalidPagination }
        guard var components = URLComponents(url: try endpoint("LIST_URL"), resolvingAgainstBaseURL: false) else { throw LanguageNotesError.invalidConfiguration }
        components.queryItems = (components.queryItems ?? []).filter { $0.name != "page" && $0.name != "pageSize" } + [URLQueryItem(name: "page", value: String(page)), URLQueryItem(name: "pageSize", value: String(pageSize))]
        guard let url = components.url else { throw LanguageNotesError.invalidConfiguration }
        let result: LanguageNotesPage = try await client.request(url, method: "GET")
        guard result.success else { throw APIError.rejected }
        for note in result.data { dates[note.id] = note.date }
        return result
    }

    func save(_ input: LanguageNoteInput) async throws -> LanguageNote {
        let result: SaveResponse = try await client.request(endpoint("SAVE_URL"), method: "POST", body: JSONEncoder().encode(input))
        guard result.success != false, !result.id.isEmpty, !result.date.isEmpty else { throw APIError.rejected }
        dates[result.id] = result.date
        return LanguageNote(id: result.id, date: result.date, word: result.word, translations: result.translations, gamy: result.gamy)
    }

    func update(id: String, input: LanguageNoteInput) async throws -> LanguageNote {
        guard let date = dates[id] else { throw LanguageNotesError.notFound }
        let payload = UpdatePayload(id: id, word: input.word, translations: input.translations, gamy: input.gamy)
        let result: UpdateResponse = try await client.request(endpoint("UPDATE_URL"), method: "PUT", body: JSONEncoder().encode(payload))
        guard result.success else { throw APIError.rejected }
        guard result.id == id else { throw APIError.invalidResponse }
        return LanguageNote(id: id, date: date, word: result.word, translations: result.translations, gamy: result.gamy)
    }

    func delete(id: String) async throws {
        let result: DeleteResponse = try await client.request(endpoint("DELETE_URL"), method: "DELETE", body: JSONEncoder().encode(DeletePayload(id: id)))
        guard result.success else { throw APIError.rejected }
        guard result.id == id else { throw APIError.invalidResponse }
        dates.removeValue(forKey: id)
    }
}

nonisolated private struct SaveResponse: Decodable, Sendable {
    let success: Bool?
    let id: String
    let date: String
    let word: String
    let translations: [String]
    let gamy: Int
}
nonisolated private struct UpdatePayload: Encodable, Sendable {
    let id: String
    let word: String
    let translations: [String]
    let gamy: Int
}
nonisolated private struct UpdateResponse: Decodable, Sendable {
    let success: Bool
    let id: String
    let word: String
    let translations: [String]
    let gamy: Int
}
nonisolated private struct DeletePayload: Encodable, Sendable { let id: String }
nonisolated private struct DeleteResponse: Decodable, Sendable { let success: Bool; let id: String }
