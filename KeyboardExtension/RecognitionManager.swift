import Foundation

enum RecognitionError: LocalizedError {
    case busy
    case tooShort
    case emptyResult
    case networkFailure(String)

    var errorDescription: String? {
        switch self {
        case .busy: return "正在识别中，请稍候"
        case .tooShort: return "录音时间过短，请按住至少 1 秒"
        case .emptyResult: return "未检测到清晰语音，请重试或手动输入"
        case .networkFailure(let msg): return "识别失败：\(msg)"
        }
    }
}

final class RecognitionManager {
    private let baseURL: URL
    private(set) var isRecognizing = false

    init(baseURL: URL) { self.baseURL = baseURL }

    func transcribe(fileURL: URL) async throws -> String {
        guard !isRecognizing else { throw RecognitionError.busy }
        isRecognizing = true
        defer {
            isRecognizing = false
            try? FileManager.default.removeItem(at: fileURL)
        }

        let rawData = try Data(contentsOf: fileURL)
        guard rawData.count > 2048 else { throw RecognitionError.tooShort }

        let payload: [String: Any] = [
            "audioBase64": rawData.base64EncodedString(),
            "mimeType": "audio/mp4",
            "languageHint": "zh-CN"
        ]
        var req = URLRequest(url: baseURL.appendingPathComponent("/api/transcribe"))
        req.httpMethod = "POST"
        req.timeoutInterval = 20
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, _) = try await URLSession.shared.data(for: req)
        struct TranscribeResp: Decodable {
            let success: Bool
            let text: String?
            let error: String?
        }
        let resp = try JSONDecoder().decode(TranscribeResp.self, from: data)
        guard resp.success, let text = resp.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            throw RecognitionError.networkFailure(resp.error ?? "无有效文字")
        }
        return text
    }
}