//
//  WordOrganization.swift
//  App
//
//  Created by Yasmani Rosado on 27/11/26.
//

import Foundation


struct WordOrganization: Codable, Equatable, Sendable {
    struct Group: Codable, Equatable, Sendable {
        let id: String
        let name: String
        let wordIds: [String]
    }
    let groups: [Group]
    let ungroupedWordIds: [String]

    var orderedIDs: [String] {
        var seen = Set<String>()
        return (groups.flatMap(\.wordIds) + ungroupedWordIds).filter { seen.insert($0).inserted }
    }
}

