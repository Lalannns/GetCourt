//
//  APIClient.swift
//  GetCourt
//
//  Created by Allan Auezkhan on 07.12.2026.
//

import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case badResponse(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid backend URL."
        case .badResponse(let code): return "Server returned status \(code)."
        }
    }
}

final class APIClient {
    static let shared = APIClient()
    private let baseURL = "http://localhost:3000/api"
    var useMock = false // Flip to false once Node/Docker backend is running

    func askCourtAssistant(courtId: String, question: String, language: String) async throws -> AskResponse {
        if useMock {
            try await Task.sleep(for: .milliseconds(450))
            return AskResponse(
                answer: "Free cancellation is allowed up to 12 hours before tip-off. Non-marking indoor court shoes are mandatory on hardwood.",
                citations: [
                    Citation(
                        docTitle: "Venue House Rules",
                        chunkIndex: 2,
                        excerpt: "§2.1 Cancellations within 12h forfeit the deposit. §2.4 Outdoor soles are strictly prohibited on indoor courts.",
                        score: 0.91
                    )
                ]
            )
        }

        guard let url = URL(string: "\(baseURL)/assistant/ask") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(
            AskRequest(courtId: courtId, question: question, language: language)
        )

        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.badResponse(http.statusCode)
        }
        return try JSONDecoder().decode(AskResponse.self, from: data)
    }
}
