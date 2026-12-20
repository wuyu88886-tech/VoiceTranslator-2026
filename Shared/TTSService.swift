import Foundation

struct TTSRequest: Codable {
    let text: String
    let language: String
    let voice: String
    let speed: Double
    let emotion: String
    let pause_mode: String
}

struct TTSResult {
    let audioURL: URL
    let duration: Double
    let format: String
}

final class TTSService {
    private let baseURL: URL
    private var activeTask: Task<TTSResult, Error>?

    init(baseURL: URL) { self.baseURL = baseURL }

    func cancel() {
        activeTask?.cancel()
        activeTask = nil
    }

    func generate(
        request payload: TTSRequest,
        saveTo directory: URL
    ) async throws -> TTSResult {
        var req = URLRequest(url: baseURL.appendingPathComponent("/api/tts"))
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(payload)

        let (data, _) = try await URLSession.shared.data(for: req)
        struct TTSAPIResponse: Decodable {
            let audio_base64: String?
            let duration: Double
        }
        let decoded = try JSONDecoder().decode(TTSAPIResponse.self, from: data)
        guard let b64 = decoded.audio_base64, let raw = Data(base64Encoded: b64) else {
            throw NSError(domain: "TTSService", code: -1)
        }
        let outputURL = directory.appendingPathComponent("tts_\(UUID().uuidString).wav")
        try raw.write(to: outputURL, options: .atomic)
        return TTSResult(audioURL: outputURL, duration: decoded.duration, format: "wav")
    }
}