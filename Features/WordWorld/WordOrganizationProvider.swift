//
//  WordOrganizationProvider.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation


protocol WordOrganizationProvider: Sendable {
    func organize(words: [LanguageNote]) async throws -> WordOrganization
}
