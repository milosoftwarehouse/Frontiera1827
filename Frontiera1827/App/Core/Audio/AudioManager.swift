import Foundation
import AVFoundation

/// Gestisce le tracce musicali e ne riduce il volume durante la narrazione.
@MainActor
final class AudioManager {
    static let shared = AudioManager()

    private enum AudioMode {
        case menu
        case introduction
        case nativeStory
        case horseMemory
        case gameplay
        case silent
    }

    // AVAudioPlayer mantiene un riferimento debole al delegato.
    private final class MemoryDelegate: NSObject, AVAudioPlayerDelegate {
        let onFinish: @MainActor @Sendable () -> Void

        init(onFinish: @escaping @MainActor @Sendable () -> Void) {
            self.onFinish = onFinish
        }

        nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
            Task { @MainActor [weak self] in self?.onFinish() }
        }
    }

    private var memoryDelegate: MemoryDelegate?
    private var audioPlayer: AVAudioPlayer?
    private var typewriterPlayer: AVAudioPlayer?
    private var currentMode: AudioMode = .silent
    private var isNarrationDucking = false
    private var nativeStoryBaseVolume: Float = 0

    private let introductionMusicMultiplier: Float = 0.22
    private let nativeStoryMusicMultiplier: Float = 0.85
    private let narrationDuckingMultiplier: Float = 0.25

    private init() {}

    // MARK: - Musica del menu

    func playMenuMusic(settings: GameSettings) {
        print("AUDIO: Avvio musica menu")
        currentMode = .menu

        guard settings.musicEnabled else {
            stopMusic()
            return
        }

        startMusicIfNeeded()
        audioPlayer?.volume = Float(settings.musicVolume)
    }

    // MARK: - Introduzione

    func beginIntroduction(settings: GameSettings) {
        print("AUDIO: Avvio introduzione")
        currentMode = .introduction

        if settings.musicEnabled {
            startMusicIfNeeded()
            audioPlayer?.setVolume(
                Float(settings.musicVolume) * introductionMusicMultiplier,
                fadeDuration: 2
            )
        } else {
            stopMusic()
        }

        updateTypewriter(settings: settings)
    }

    // MARK: - Storia dei nativi

    func beginNativeStory(settings: GameSettings) {
        print("AUDIO: Avvio racconto dei popoli indigeni")

        currentMode = .nativeStory
        isNarrationDucking = false
        nativeStoryBaseVolume = Float(settings.musicVolume) * nativeStoryMusicMultiplier

        stopMusic()

        guard settings.musicEnabled else {
            stopTypewriter()
            return
        }

        guard
            let url = Bundle.main.url(
                forResource: "NativeStory1Music",
                withExtension: "mp3"
            )
        else {
            print("AUDIO ERRORE: NativeStory1Music.mp3 non trovato")
            return
        }

        do {
            configureAudioSession()

            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = 0
            player.prepareToPlay()

            let started = player.play()
            audioPlayer = player

            player.setVolume(
                currentNativeStoryMusicVolume,
                fadeDuration: 2
            )

            print("AUDIO: Musica racconto avviata: \(started)")
        } catch {
            print("AUDIO ERRORE musica racconto: \(error.localizedDescription)")
        }
    }

    func updateNativeStoryAudio(settings: GameSettings) {
        guard currentMode == .nativeStory else { return }

        nativeStoryBaseVolume = Float(settings.musicVolume) * nativeStoryMusicMultiplier

        guard settings.musicEnabled else {
            stopMusic()
            return
        }

        if let player = audioPlayer {
            if !player.isPlaying {
                player.play()
            }

            player.setVolume(
                currentNativeStoryMusicVolume,
                fadeDuration: 0.4
            )
        } else {
            beginNativeStory(settings: settings)
        }
    }

    // MARK: - Attenuazione della musica durante la narrazione

    func setNarrationDucking(_ enabled: Bool) {
        guard currentMode == .nativeStory else { return }

        isNarrationDucking = enabled

        guard let player = audioPlayer else { return }

        player.setVolume(
            currentNativeStoryMusicVolume,
            fadeDuration: 0.6
        )

        print(
            enabled
                ? "AUDIO: Musica abbassata per la narrazione"
                : "AUDIO: Volume musica ripristinato"
        )
    }

    private var currentNativeStoryMusicVolume: Float {
        nativeStoryBaseVolume * (isNarrationDucking ? narrationDuckingMultiplier : 1.0)
    }

    func endNativeStory(settings: GameSettings) {
        guard currentMode == .nativeStory else { return }

        print("AUDIO: Chiusura racconto")

        isNarrationDucking = false
        audioPlayer?.setVolume(0, fadeDuration: 1.2)
        stopTypewriter()
        currentMode = .silent

        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1.3))

            guard let self, self.currentMode == .silent else { return }

            self.stopMusic()
            print("AUDIO: Racconto terminato, sistema audio silenzioso")
        }
    }

    // MARK: - Partita

    func beginGameplay(settings: GameSettings) {
        currentMode = .gameplay
        stopMusic()
        guard settings.musicEnabled else { return }
        playTrack(
            named: "GameplayTheme",
            volume: Float(settings.musicVolume) * 0.28
        )
    }

    // MARK: - Ricordi del cavallo

    func beginHorseMemory(settings: GameSettings) {
        beginMemorySequence(named: "DeanMartin-MyRifleMyPonyAndMe", settings: settings)
    }

    @discardableResult
    func beginMemorySequence(
        named resourceName: String,
        settings: GameSettings,
        fallbackDuration: TimeInterval = 168.515917,
        onFinish: @escaping @MainActor @Sendable () -> Void = {}
    ) -> TimeInterval {
        currentMode = .horseMemory
        stopMusic()
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "mp3") else {
            print("AUDIO ERRORE ricordi del cavallo: traccia \(resourceName).mp3 non trovata")
            return fallbackDuration
        }
        do {
            configureAudioSession()
            let player = try AVAudioPlayer(contentsOf: url)
            memoryDelegate = MemoryDelegate(onFinish: onFinish)
            player.delegate = memoryDelegate
            player.numberOfLoops = 0
            player.volume = settings.musicEnabled ? Float(settings.musicVolume) * 0.85 : 0
            player.prepareToPlay()
            if settings.musicEnabled && !player.play() {
                memoryDelegate = nil
                return player.duration
            }
            audioPlayer = player
            return player.duration
        } catch {
            print("AUDIO ERRORE ricordi del cavallo: \(error.localizedDescription)")
            return fallbackDuration
        }
    }

    var horseMemoryPlaybackTime: TimeInterval {
        audioPlayer?.currentTime ?? 0
    }

    var hasHorseMemoryPlayer: Bool {
        audioPlayer != nil
    }

    var horseMemoryIsPlaying: Bool {
        audioPlayer?.isPlaying == true
    }

    var horseMemoryDuration: TimeInterval {
        audioPlayer?.duration ?? 168.515917
    }

    func pauseHorseMemory() {
        guard currentMode == .horseMemory else { return }
        audioPlayer?.pause()
    }

    func resumeHorseMemory(at time: TimeInterval? = nil) {
        guard currentMode == .horseMemory else { return }
        if let time, let audioPlayer {
            audioPlayer.currentTime = min(max(0, time), audioPlayer.duration)
        }
        audioPlayer?.play()
    }

    func stopHorseMemoryForSelection() {
        guard currentMode == .horseMemory else { return }
        stopMusic()
        currentMode = .silent
    }

    func endHorseMemory(settings: GameSettings) {
        guard currentMode == .horseMemory else { return }
        stopMusic()
        beginGameplay(settings: settings)
    }

    func endGameplay() {
        guard currentMode == .gameplay else { return }
        audioPlayer?.setVolume(0, fadeDuration: 0.8)
        currentMode = .silent
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(0.9))
            guard let self, self.currentMode == .silent else { return }
            self.stopMusic()
        }
    }

    private func playTrack(named name: String, volume: Float) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp3") else {
            print("AUDIO ERRORE: \(name).mp3 non trovato")
            return
        }
        do {
            configureAudioSession()
            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = volume
            player.prepareToPlay()
            player.play()
            audioPlayer = player
        } catch {
            print("AUDIO ERRORE \(name): \(error.localizedDescription)")
        }
    }

    // MARK: - Impostazioni

    func updateMusic(settings: GameSettings) {
        guard currentMode != .silent else { return }

        if currentMode == .horseMemory {
            if settings.musicEnabled {
                audioPlayer?.volume = Float(settings.musicVolume) * 0.85
            } else {
                audioPlayer?.pause()
            }
            return
        }

        guard settings.musicEnabled else {
            stopMusic()
            return
        }

        if currentMode == .nativeStory {
            updateNativeStoryAudio(settings: settings)
            return
        }

        if currentMode == .gameplay {
            beginGameplay(settings: settings)
            return
        }

        startMusicIfNeeded()

        let multiplier: Float =
            currentMode == .introduction
            ? introductionMusicMultiplier
            : 1

        audioPlayer?.setVolume(
            Float(settings.musicVolume) * multiplier,
            fadeDuration: 0.4
        )
    }

    func updateIntroductionAudio(settings: GameSettings) {
        guard currentMode == .introduction else { return }

        updateMusic(settings: settings)
        updateTypewriter(settings: settings)
    }

    // MARK: - Effetto macchina da scrivere

    func updateTypewriter(settings: GameSettings) {
        guard settings.soundEffectsEnabled else {
            stopTypewriter()
            return
        }

        if let player = typewriterPlayer {
            player.volume = Float(settings.soundEffectsVolume)

            if !player.isPlaying {
                player.play()
            }

            return
        }

        guard
            let url = Bundle.main.url(
                forResource: "TypeWriterBackgroundEffect",
                withExtension: "mp3"
            )
        else {
            print("AUDIO ERRORE: TypeWriterBackgroundEffect.mp3 non trovato")
            return
        }

        do {
            configureAudioSession()

            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = Float(settings.soundEffectsVolume)
            player.prepareToPlay()

            let started = player.play()
            typewriterPlayer = player

            print("AUDIO: Macchina da scrivere avviata: \(started)")
        } catch {
            print("AUDIO ERRORE macchina da scrivere: \(error.localizedDescription)")
        }
    }

    func stopTypewriter() {
        typewriterPlayer?.stop()
        typewriterPlayer = nil
        print("AUDIO: Macchina da scrivere fermata")
    }

    // MARK: - Riproduzione musicale

    private func startMusicIfNeeded() {
        if let player = audioPlayer {
            if !player.isPlaying {
                player.play()
            }

            return
        }

        guard
            let url = Bundle.main.url(
                forResource: "MainMenuBackgroundMusic",
                withExtension: "mp3"
            )
        else {
            print("AUDIO ERRORE: MainMenuBackgroundMusic.mp3 non trovato")
            return
        }

        do {
            configureAudioSession()

            let player = try AVAudioPlayer(contentsOf: url)
            player.numberOfLoops = -1
            player.volume = 1
            player.prepareToPlay()

            let started = player.play()
            audioPlayer = player

            print("AUDIO: Musica avviata: \(started)")
        } catch {
            print("AUDIO ERRORE musica: \(error.localizedDescription)")
        }
    }

    // MARK: - Arresto di tutti i suoni

    func stopAllAudio() {
        print("AUDIO: Arresto di tutti gli audio")

        currentMode = .silent
        isNarrationDucking = false
        nativeStoryBaseVolume = 0

        stopMusic()
        stopTypewriter()
    }

    private func stopMusic() {
        memoryDelegate = nil
        audioPlayer?.stop()
        audioPlayer = nil
    }

    // MARK: - Sessione audio

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .ambient,
                mode: .default,
                options: [.mixWithOthers]
            )

            try AVAudioSession.sharedInstance().setActive(true)
            print("AUDIO: Sessione audio configurata")
        } catch {
            print("AUDIO ERRORE sessione: \(error.localizedDescription)")
        }
    }
}
