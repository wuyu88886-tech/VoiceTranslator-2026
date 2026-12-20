import Foundation

struct TranslationContextTurn: Codable {
    let role: String
    let source_text: String
    let target_text: String
}

struct TranslationRequest: Codable {
    let source_text: String
    let source_language: String
    let target_language: String
    let region: String
    let scene: String
    let context: [TranslationContextTurn]
}

struct CandidateTranslation: Codable {
    let label: String
    let text: String
    let prosody_text: String
    let note: String
}

struct TranslationResponse: Codable {
    let success: Bool
    let translated_text: String?
    let prosody_text: String?
    let candidates: [CandidateTranslation]?
    let error: String?
}

final class TranslationService {
    private let baseURL: URL
    private let session: URLSession

    init(baseURL: URL, timeout: TimeInterval = 15) {
        self.baseURL = baseURL
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeout
        self.session = URLSession(configuration: config)
    }

    func translate(request payload: TranslationRequest) async throws -> TranslationResponse {
        var req = URLRequest(url: baseURL.appendingPathComponent("/api/translate"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(payload)

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(TranslationResponse.self, from: data)
    }
}