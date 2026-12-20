import Foundation

struct LanguageItem: Identifiable, Codable, Equatable {
    let code: String
    let label: String
    let nativeLabel: String
    let defaultRegion: String
    var id: String { code }
}

enum LanguageConfig {
    static let supportedLanguages: [LanguageItem] = [
        .init(code: "fr-FR", label: "法语", nativeLabel: "Français", defaultRegion: "法国"),
        .init(code: "es-ES", label: "西班牙语", nativeLabel: "Español", defaultRegion: "通用口语"),
        .init(code: "tr-TR", label: "土耳其语", nativeLabel: "Türkçe", defaultRegion: "通用口语"),
        .init(code: "it-IT", label: "意大利语", nativeLabel: "Italiano", defaultRegion: "通用口语"),
        .init(code: "ar-SA", label: "阿拉伯语", nativeLabel: "العربية", defaultRegion: "海湾口语"),
        .init(code: "en-US", label: "英语", nativeLabel: "English", defaultRegion: "美式英语"),
        .init(code: "de-DE", label: "德语", nativeLabel: "Deutsch", defaultRegion: "通用口语"),
        .init(code: "pt-BR", label: "葡萄牙语", nativeLabel: "Português", defaultRegion: "巴西葡语"),
        .init(code: "ru-RU", label: "俄语", nativeLabel: "Русский", defaultRegion: "通用口语"),
        .init(code: "ja-JP", label: "日语", nativeLabel: "日本語", defaultRegion: "通用口语"),
        .init(code: "ko-KR", label: "韩语", nativeLabel: "한국어", defaultRegion: "通用口语")
    ]
}

struct KeyboardPreferences: Codable {
    var targetLanguageCode: String
    var defaultVoiceId: String
    var speechSpeed: Double
    var autoTranslate: Bool
    var autoGenerateAudio: Bool
    var emotion: String
    var pauseMode: String

    static let `default` = KeyboardPreferences(
        targetLanguageCode: "fr-FR",
        defaultVoiceId: "fr-kore-f",
        speechSpeed: 1.0,
        autoTranslate: true,
        autoGenerateAudio: true,
        emotion: "friendly",
        pauseMode: "natural"
    )
}