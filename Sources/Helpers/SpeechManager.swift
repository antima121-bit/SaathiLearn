import AVFoundation

// MARK: - Speech Manager (On-device, no internet needed)
class SpeechManager: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(
            .playback,
            mode: .voicePrompt,
            options: [.duckOthers]
        )
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func speak(_ text: String, language: String = "en-US", rate: Float = 0.45) {
        guard !text.isEmpty else { return }
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = rate
        utterance.pitchMultiplier = 1.1
        utterance.volume = 1.0
        utterance.preUtteranceDelay = 0.1

        synthesizer.speak(utterance)
    }

    func speakWord(_ word: Word) {
        speak(word.english, language: "en-US", rate: 0.40)
    }

    func speakHindi(_ text: String) {
        speak(text, language: "hi-IN", rate: 0.40)
    }

    func spelLetter(_ letter: String) {
        speak(letter, language: "en-US", rate: 0.35)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - Delegate
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = true }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}
