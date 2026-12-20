import AVFoundation
import Foundation

enum RecordingAvailability {
    case ready
    case missingOpenAccess
    case microphoneDenied
    case requiresMainAppFallback
}

final class RecordingManager {
    private var recorder: AVAudioRecorder?
    private(set) var currentFileURL: URL?

    func checkAvailability(hasFullAccess: Bool) -> RecordingAvailability {
        guard hasFullAccess else { return .missingOpenAccess }
        switch AVAudioApplication.shared.recordPermission {
        case .denied:
            return .microphoneDenied
        case .undetermined:
            return .requiresMainAppFallback
        case .granted:
            return .ready
        @unknown default:
            return .requiresMainAppFallback
        }
    }

    func startRecording(in directory: URL) throws -> URL {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true)

        let url = directory.appendingPathComponent("rec_\(UUID().uuidString).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        let rec = try AVAudioRecorder(url: url, settings: settings)
        rec.isMeteringEnabled = true
        guard rec.record() else {
            throw NSError(domain: "RecordingManager", code: -2)
        }
        self.recorder = rec
        self.currentFileURL = url
        return url
    }

    func stopRecording(discard: Bool = false) -> URL? {
        recorder?.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        let url = currentFileURL
        recorder = nil
        currentFileURL = nil
        if discard, let url {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return url
    }

    func mainAppRecordURL(targetLang: String) -> URL? {
        var comps = URLComponents()
        comps.scheme = "voxkey"
        comps.host = "record"
        comps.queryItems = [URLQueryItem(name: "lang", value: targetLang)]
        return comps.url
    }
}