import Foundation
import AVFoundation
import Combine

final class SpeechReader: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published private(set) var isSpeaking = false
    @Published var rate: Float = 0.46
    @Published private(set) var voiceDescription = "English voice"

    override init() {
        super.init()
        synthesizer.delegate = self
        voiceDescription = preferredVoice()?.name ?? "System English voice"
    }

    private func preferredVoice() -> AVSpeechSynthesisVoice? {
        let english = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.hasPrefix("en")
        }

        // Prefer an enhanced female English voice when available.
        let female = english.filter { $0.gender == .female }
        if let enhancedFemale = female.first(where: { $0.quality == .enhanced }) {
            return enhancedFemale
        }
        if let anyFemale = female.first {
            return anyFemale
        }
        if let enhancedEnglish = english.first(where: { $0.quality == .enhanced }) {
            return enhancedEnglish
        }
        return AVSpeechSynthesisVoice(language: "en-US") ?? english.first
    }

    func speak(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: cleaned)
        let voice = preferredVoice()
        utterance.voice = voice
        utterance.rate = rate
        utterance.pitchMultiplier = 1.04
        utterance.volume = 1.0
        voiceDescription = voice?.name ?? "System English voice"
        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
    }

    func pauseOrResume() {
        if synthesizer.isSpeaking {
            synthesizer.pauseSpeaking(at: .word)
            isSpeaking = false
        } else if synthesizer.isPaused {
            synthesizer.continueSpeaking()
            isSpeaking = true
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}
