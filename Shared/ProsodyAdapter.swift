import Foundation

enum PauseMode: String, Codable {
    case natural, thoughtful, crisp
}

struct ProsodyAdapter {
    static func adapt(_ text: String, mode: PauseMode) -> String {
        var cleaned = text
            .replacingOccurrences(of: "\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard mode != .crisp else { return cleaned }

        let greetingTriggers = ["Bonjour,", "Hola,", "Ciao,", "Hallo,", "Merhaba,", "Hey,", "Hello,"]
        for trigger in greetingTriggers where cleaned.hasPrefix(trigger) {
            let replacement = trigger.dropLast() + "..."
            cleaned = cleaned.replacingOccurrences(of: trigger, with: replacement)
            break
        }
        return cleaned
    }
}