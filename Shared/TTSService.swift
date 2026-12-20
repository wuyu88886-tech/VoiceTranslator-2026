import Foundation
import AVFoundation

final class TTSService: NSObject {
    static let shared = TTSService()
    private let synthesizer = AVSpeechSynthesizer()
    
    private override init() {
        super.init()
    }
    
    func speak(text: String, language: String, rate: Float = 0.5) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = rate
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}
