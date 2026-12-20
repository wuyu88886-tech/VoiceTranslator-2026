import AVFoundation
import Foundation

struct AudioInspectionResult {
    let isValid: Bool
    let duration: Double
    let fileSizeBytes: Int64
    let issueSummary: String?
}

final class AudioQualityChecker {
    func inspect(fileURL: URL) -> AudioInspectionResult {
        let attrs = try? FileManager.default.attributesOfItem(atPath: fileURL.path)
        let size = (attrs?[.size] as? Int64) ?? 0
        guard size > 256 else {
            return .init(isValid: false, duration: 0, fileSizeBytes: size, issueSummary: "音频文件过小或损坏")
        }
        do {
            let player = try AVAudioPlayer(contentsOf: fileURL)
            player.prepareToPlay()
            if player.duration < 0.3 {
                return .init(isValid: false, duration: player.duration, fileSizeBytes: size, issueSummary: "音频时长过短")
            }
            return .init(isValid: true, duration: player.duration, fileSizeBytes: size, issueSummary: nil)
        } catch {
            return .init(isValid: false, duration: 0, fileSizeBytes: size, issueSummary: "音频无法解码播放")
        }
    }
}