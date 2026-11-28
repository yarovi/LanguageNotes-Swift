//
//  APIClient.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//


import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

struct APIClient: Sendable {
    let session: URLSession
    init(session: URLSession = .shared) { self.session = session }

    func request<Response: Decodable & Sendable>(
        _ url: URL, method: String, body: Data? = nil
    ) async throws -> Response {
        var request = URLRequest(url: url, timeoutInterval: 30)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
        }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw APIError.http(http.statusCode) }
        do { return try JSONDecoder().decode(Response.self, from: data) }
        catch { throw APIError.invalidResponse }
    }
}

enum APIError: LocalizedError, Sendable {
    case invalidResponse, rejected, http(Int)
    var errorDescription: String? {
        switch self {
        case .invalidResponse: "Respuesta del servidor incompatible con el contrato."
        case .rejected: "El servidor rechazó la operación."
        case .http(let code): "Error HTTP \(code)."
        }
    }
}

