//
//  BDUIConfigServiceProtocol.swift
//  NotesAPI
//
//  Created by Дмитрий Леонтьев on 10.01.2026.
//

import Foundation

public struct BDUIConfig: Codable {
    public let showSearch: Bool
    public let maxNotesCount: Int
    public let showCreationDate: Bool
    public let primaryColor: String?
    
    public init(
        showSearch: Bool,
        maxNotesCount: Int,
        showCreationDate: Bool,
        primaryColor: String?
    ) {
        self.showSearch = showSearch
        self.maxNotesCount = maxNotesCount
        self.showCreationDate = showCreationDate
        self.primaryColor = primaryColor
    }
}

public protocol BDUIConfigServiceProtocol {
    func getConfig() async throws -> BDUIConfig
}
