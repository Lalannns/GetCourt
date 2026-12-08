//
//  RAGModels.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 07.12.2026.
//

import Foundation

struct AskRequest: Encodable {
    let courtId: String
    let question: String
    let language: String
}

struct Citation: Codable, Identifiable {
    var id: String { "\(docTitle)-\(chunkIndex)" }
    let docTitle: String
    let chunkIndex: Int
    let excerpt: String
    let score: Double
}

struct AskResponse: Codable {
    let answer: String
    let citations: [Citation]
}
