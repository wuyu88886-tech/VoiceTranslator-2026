import Foundation

enum ReceivedVoiceState: String, Codable {
    case idle
    case permissionCheck = "permission_check"
    case recording
    case processingASR = "processing_asr"
    case translating
    case result
    case error
    case cancelled
}

struct ReceivedVoiceTask: Identifiable, Codable {
    let task_id: String
    let created_at: Date
    var source_language: String
    var recognized_text: String
    var translated_text: String
    var audio_file_path: String?
    var audio_duration: Double
    var status: String
    var error_message: String?
    var needs_human_review: Bool
    var review_reason: String?

    var id: String { task_id }
}

// 为后续可选实时字幕预留接口协议（第一版不实现）
protocol LiveCaptionStreamProtocol {
    func startStream(language: String) async throws
    func stopStream()
}