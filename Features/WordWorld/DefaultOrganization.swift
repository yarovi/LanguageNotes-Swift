//
//  DefaultOrganization.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation


struct DefaultOrganization: WordOrganizationProvider {
    func organize(words: [LanguageNote]) async throws -> WordOrganization {
        try Task.checkCancellation()
        return WordOrganization(groups: [], ungroupedWordIds: words.map(\.id))
    }
}
