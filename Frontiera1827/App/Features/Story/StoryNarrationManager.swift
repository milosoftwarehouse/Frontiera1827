import Foundation
import AVFoundation
import Combine

/// Seleziona la voce e gestisce le interruzioni della lettura ad alta voce.
@MainActor
final class StoryNarrationManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    static let shared = StoryNarrationManager()

    private let synthesizer = AVSpeechSynthesizer()

    @Published private(set) var isSpeaking = false
    @Published private(set) var isPaused = false

    private override init() {
        super.init()
        synthesizer.delegate = self
    }

    // MARK: - Scelta della voce

    private func qualityRank(_ quality: AVSpeechSynthesisVoiceQuality) -> Int {
        switch quality {
        case .premium: return 3
        case .enhanced: return 2
        default: return 1
        }
    }

    private func bestItalianVoice() -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language == "it-IT" }

        let selected = voices.max {
            qualityRank($0.quality) < qualityRank($1.quality)
        }

        if let voice = selected {
            print("VOCE: \(voice.name) | Qualità: \(voice.quality.rawValue)")
            return voice
        }

        return AVSpeechSynthesisVoice(language: "it-IT")
    }

    // MARK: - Disponibilità delle voci

    func needsVoiceUpgrade() -> Bool {
        guard let voice = bestItalianVoice() else {
            print("VOCE: Nessuna voce italiana disponibile")
            return true
        }

        let needsUpgrade = voice.quality == .default
        print("VOCE: Qualità avanzata disponibile: \(!needsUpgrade)")
        return needsUpgrade
    }

    // MARK: - Avvio della narrazione

    func speak(_ text: String) {
        stop()

        guard let voice = bestItalianVoice() else {
            print("VOCE: Nessuna voce italiana disponibile")
            return
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = 0.43
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        utterance.preUtteranceDelay = 0.2
        utterance.postUtteranceDelay = 0.4

        isSpeaking = true
        isPaused = false

        AudioManager.shared.setNarrationDucking(true)

        synthesizer.speak(utterance)
        print("VOCE: Narrazione italiana avviata")
    }

    // MARK: - Pausa

    func pause() {
        guard isSpeaking, !isPaused else { return }

        if synthesizer.pauseSpeaking(at: .immediate) {
            isPaused = true
            AudioManager.shared.setNarrationDucking(false)
            print("VOCE: Narrazione in pausa")
        }
    }

    // MARK: - Ripresa

    func resume() {
        guard isPaused else { return }

        if synthesizer.continueSpeaking() {
            isPaused = false
            AudioManager.shared.setNarrationDucking(true)
            print("VOCE: Narrazione ripresa")
        }
    }

    // MARK: - Arresto

    func stop() {
        let wasActive = isSpeaking || isPaused

        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        isPaused = false

        if wasActive {
            AudioManager.shared.setNarrationDucking(false)
        }
    }

    // MARK: - Fine della narrazione

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor [weak self] in
            guard let self else { return }

            self.isSpeaking = false
            self.isPaused = false
            AudioManager.shared.setNarrationDucking(false)

            print("VOCE: Narrazione terminata")
        }
    }

    // MARK: - Attivazione e disattivazione

    func toggle(text: String) {
        if isPaused {
            resume()
        } else if isSpeaking {
            pause()
        } else {
            speak(text)
        }
    }
}
