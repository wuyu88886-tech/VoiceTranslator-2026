import AVFoundation
import Foundation

final class ReceivedVoiceTranslationManager {
    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private var silenceDuration: TimeInterval = 0
    private var heardSpeech = false
    private(set) var currentTaskID: String?
    private(set) var currentAudioURL: URL?

    let autoStopSilenceSeconds: TimeInterval = 2.8
    var onProgress: ((TimeInterval, Float, TimeInterval) -> Void)?
    var onAutoStopped: ((URL, TimeInterval) -> Void)?

    func isHeadphoneRouteConnected() -> Bool {
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
        return outputs.contains { port in
            [.headphones, .bluetoothA2DP, .bluetoothHFP, .bluetoothLE, .usbAudio].contains(port.portType)
        }
    }

    func startCapture(in appGroupDir: URL, taskID: String) throws -> URL {
        guard recorder == nil else {
            throw NSError(domain: "ReceivedVoice", code: 409, userInfo: [NSLocalizedDescriptionKey: "已有正在进行的收音任务"])
        }
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: [])
        try session.setActive(true)

        let taskDir = appGroupDir.appendingPathComponent("received_tasks/\(taskID)", isDirectory: true)
        try FileManager.default.createDirectory(at: taskDir, withIntermediateDirectories: true)
        let audioURL = taskDir.appendingPathComponent("speaker_\(Int(Date().timeIntervalSince1970)).m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        let rec = try AVAudioRecorder(url: audioURL, settings: settings)
        rec.isMeteringEnabled = true
        guard rec.record() else {
            throw NSError(domain: "ReceivedVoice", code: -1, userInfo: [NSLocalizedDescriptionKey: "无法启动麦克风录音"])
        }

        self.recorder = rec
        self.currentTaskID = taskID
        self.currentAudioURL = audioURL
        self.silenceDuration = 0
        self.heardSpeech = false

        meterTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            guard let self, let r = self.recorder, r.isRecording else { return }
            r.updateMeters()
            let power = r.averagePower(forChannel: 0) // -160 ... 0 dB
            let normalized = max(0, min(1, (power + 55) / 55))
            if power > -36 {
                self.heardSpeech = true
                self.silenceDuration = 0
            } else if self.heardSpeech && r.currentTime > 1.2 {
                self.silenceDuration += 0.2
                if self.silenceDuration >= self.autoStopSilenceSeconds {
                    let duration = r.currentTime
                    if let url = self.stopCapture(deleteFile: false) {
                        self.onAutoStopped?(url, duration)
                    }
                    return
                }
            }
            self.onProgress?(r.currentTime, normalized, self.silenceDuration)
        }
        return audioURL
    }

    func stopCapture(deleteFile: Bool) -> URL? {
        meterTimer?.invalidate()
        meterTimer = nil
        recorder?.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        let url = currentAudioURL
        recorder = nil
        currentTaskID = nil
        currentAudioURL = nil
        if deleteFile, let url {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return url
    }
}