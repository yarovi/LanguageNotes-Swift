//
//  AppConfiguration.swift
//  LanguageNotes
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation

struct AppConfiguration: Sendable {
    enum DataSource: String, Sendable { case mock, remote }
    let dataSource: DataSource
    let endpoints: [String: URL]

    init(values: [String: String]) throws {
        guard let source = DataSource(rawValue: values["DATA_SOURCE"] ?? "mock") else {
            throw LanguageNotesError.invalidConfiguration
        }
        var endpoints: [String: URL] = [:]
        for key in ["LIST_URL", "SAVE_URL", "UPDATE_URL", "DELETE_URL"] {
            guard let raw = values[key], let url = URL(string: raw),
                  url.scheme == "https", let host = url.host, !host.isEmpty else {
                if source == .mock { continue }
                throw LanguageNotesError.invalidConfiguration
            }
            if source == .remote && (host == "example.com" || host.hasSuffix(".example.com")) {
                throw LanguageNotesError.invalidConfiguration
            }
            endpoints[key] = url
        }
        self.dataSource = source
        self.endpoints = endpoints
    }
}
