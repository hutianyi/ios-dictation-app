import AVFoundation
import Combine
import SwiftUI
import UIKit

@MainActor
final class DictationSession: NSObject, ObservableObject {
    enum Phase: Equatable { case setup, dictating, finished }

    @Published private(set) var phase: Phase = .setup
    @Published private(set) var currentIndex = 0
    @Published private(set) var totalCount = 0
    @Published private(set) var secondsRemaining = DictationTimingConfiguration.defaultAdvanceAfterSeconds
    @Published private(set) var timing = DictationTimingConfiguration.default

    private let synthesizer = AVSpeechSynthesizer()
    private var words: [String] = []
    private var speechRate: Float = 0.42
    private var countdown: DictationCountdown?
    private var countdownTask: Task<Void, Never>?
    private var countdownGeneration = 0
    private var isSceneInactive = false
    private var didAnnounceBackground = false

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(currentIndex + 1) / Double(totalCount)
    }

    func start(words newWords: [String], shuffled: Bool, rate: Double, timing newTiming: DictationTimingConfiguration) {
        guard !newWords.isEmpty, newTiming.isValid else { return }
        words = shuffled ? newWords.shuffled() : newWords
        totalCount = words.count
        currentIndex = 0
        speechRate = Float(rate)
        timing = newTiming
        phase = .dictating
        isSceneInactive = false
        didAnnounceBackground = false
        setScreenAwake(true)
        activateAudioSession()
        beginCurrentWord()
    }

    func repeatCurrent() {
        guard phase == .dictating, words.indices.contains(currentIndex) else { return }
        speakCurrent()
    }

    func next() {
        guard phase == .dictating else { return }
        if currentIndex + 1 < words.count {
            currentIndex += 1
            beginCurrentWord()
        } else {
            finish()
        }
    }

    func restart() {
        guard !words.isEmpty else { return }
        currentIndex = 0
        phase = .dictating
        isSceneInactive = false
        didAnnounceBackground = false
        setScreenAwake(true)
        activateAudioSession()
        beginCurrentWord()
    }

    func returnToSetup() {
        cancelCountdown()
        synthesizer.stopSpeaking(at: .immediate)
        phase = .setup
        isSceneInactive = false
        didAnnounceBackground = false
        setScreenAwake(false)
        deactivateAudioSession()
    }

    func handleScenePhase(_ scenePhase: ScenePhase) {
        guard phase == .dictating else { return }
        switch scenePhase {
        case .active:
            isSceneInactive = false
            didAnnounceBackground = false
            updateCountdown()
        case .inactive:
            isSceneInactive = true
        case .background:
            isSceneInactive = true
            guard !didAnnounceBackground else { return }
            didAnnounceBackground = true
            speak("默写尚未结束，请返回继续。", language: .chinese, rate: speechRate)
        @unknown default: break
        }
    }

    private func beginCurrentWord() {
        startCountdown()
        speakCurrent()
    }

    private func speakCurrent() {
        guard words.indices.contains(currentIndex) else { return }
        let word = words[currentIndex]
        speak(DictationCore.repeatedSpeechText(for: word), language: DictationCore.language(for: word), rate: speechRate)
    }

    private func startCountdown() {
        cancelCountdown(resetDisplay: false)
        countdown = DictationCountdown(timing: timing)
        secondsRemaining = timing.advanceAfterSeconds
        let generation = countdownGeneration
        countdownTask = Task { [weak self] in
            while !Task.isCancelled {
                do { try await Task.sleep(nanoseconds: 100_000_000) } catch { return }
                guard let self, self.phase == .dictating, self.countdownGeneration == generation else { return }
                self.updateCountdown()
                if self.phase != .dictating || self.countdownGeneration != generation { return }
            }
        }
    }

    private func updateCountdown() {
        guard !isSceneInactive else { return }
        guard var countdown else { return }
        let update = countdown.update()
        self.countdown = countdown
        secondsRemaining = update.secondsRemaining
        if update.shouldRepeatAndWarn { speakReminder() }
        if update.shouldAdvance { next() }
    }

    private func cancelCountdown(resetDisplay: Bool = true) {
        countdownTask?.cancel()
        countdownTask = nil
        countdown = nil
        countdownGeneration += 1
        if resetDisplay { secondsRemaining = timing.advanceAfterSeconds }
    }

    private func speakReminder() {
        guard words.indices.contains(currentIndex) else { return }
        let word = words[currentIndex]
        speakSequence([
            ("即将自动进入下一个词语", .chinese),
            (DictationCore.repeatedSpeechText(for: word), DictationCore.language(for: word))
        ], rate: speechRate)
    }

    private func finish() {
        cancelCountdown()
        phase = .finished
        speak("默写结束", language: .chinese, rate: speechRate)
        setScreenAwake(false)
    }

    private func speak(_ text: String, language: DictationLanguage, rate: Float) {
        speakSequence([(text, language)], rate: rate)
    }

    private func speakSequence(_ items: [(text: String, language: DictationLanguage)], rate: Float) {
        synthesizer.stopSpeaking(at: .immediate)
        for (index, item) in items.enumerated() {
            let utterance = AVSpeechUtterance(string: item.text)
            if item.language == .english {
                utterance.voice = AVSpeechSynthesisVoice(language: item.language.rawValue)
            }
            utterance.prefersAssistiveTechnologySettings = true
            utterance.rate = rate
            utterance.preUtteranceDelay = index == 0 ? 0.15 : 0.25
            utterance.postUtteranceDelay = 0.08
            synthesizer.speak(utterance)
        }
    }

    private func activateAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(true)
        } catch {
            // 保留默认音频会话；不能因系统暂时拒绝而中断默写。
        }
    }

    private func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func setScreenAwake(_ awake: Bool) {
        UIApplication.shared.isIdleTimerDisabled = awake
    }
}
