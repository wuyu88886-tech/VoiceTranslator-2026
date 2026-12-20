import Foundation

final class AppGroupStore {
    static let shared = AppGroupStore()
    static let suiteName = "group.com.voxkey.voicetranslator"

    private let defaults: UserDefaults?
    private let historyKey = "recent_history_records_v1"
    private let configKey = "keyboard_preferences_v1"
    private let pendingTranscriptKey = "pending_main_app_transcript_v1"
    private let maxRecords = 100

    private init() {
        self.defaults = UserDefaults(suiteName: Self.suiteName)
    }

    func sharedContainerURL() -> URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: Self.suiteName
        )
    }

    func savePreferences(_ prefs: KeyboardPreferences) {
        guard let data = try? JSONEncoder().encode(prefs) else { return }
        defaults?.set(data, forKey: configKey)
    }

    func loadPreferences() -> KeyboardPreferences {
        guard let data = defaults?.data(forKey: configKey),
              let prefs = try? JSONDecoder().decode(KeyboardPreferences.self, from: data)
        else { return .default }
        return prefs
    }

    func savePendingTranscript(_ text: String) {
        defaults?.set(text, forKey: pendingTranscriptKey)
    }

    func consumePendingTranscript() -> String? {
        guard let text = defaults?.string(forKey: pendingTranscriptKey), !text.isEmpty else {
            return nil
        }
        defaults?.removeObject(forKey: pendingTranscriptKey)
        return text
    }

    func appendRecord(_ record: VoiceTranslationRecord) {
        var list = loadRecords()
        list.insert(record, at: 0)
        if list.count > maxRecords { list = Array(list.prefix(maxRecords)) }
        guard let data = try? JSONEncoder().encode(list) else { return }
        defaults?.set(data, forKey: historyKey)
    }

    func loadRecords() -> [VoiceTranslationRecord] {
        guard let data = defaults?.data(forKey: historyKey),
              let list = try? JSONDecoder().decode([VoiceTranslationRecord].self, from: data)
        else { return [] }
        return list
    }
}