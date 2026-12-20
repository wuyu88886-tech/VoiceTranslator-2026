import Foundation

struct VoiceTranslationRecord: Identifiable, Codable {
    let record_id: String
    let created_at: Date
    let source_language: String
    let source_text: String
    let target_language: String
    let translated_text: String
    let scene: String
    let status: String // "success" | "failed"
    let error_message: String?

    // 第二阶段预留字段
    var voice_id: String?
    var voice_name: String?
    var speed: Double?
    var emotion: String?
    var audio_path: String?
    var audio_duration: Double?
    var audio_format: String?
    var send_status: String? // "draft" | "copied" | "exported" | "sent"

    var id: String { record_id }
}