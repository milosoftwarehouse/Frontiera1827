import Foundation
import Observation

/// Mantiene le preferenze di gioco tra un avvio e il successivo.
@Observable
final class GameSettings {
    private let defaults = UserDefaults.standard

    var musicEnabled: Bool {
        didSet {
            defaults.set(musicEnabled, forKey: "musicEnabled")
        }
    }

    var musicVolume: Double {
        didSet {
            defaults.set(musicVolume, forKey: "musicVolume")
        }
    }

    var soundEffectsEnabled: Bool {
        didSet {
            defaults.set(soundEffectsEnabled, forKey: "soundEffectsEnabled")
        }
    }

    var soundEffectsVolume: Double {
        didSet {
            defaults.set(soundEffectsVolume, forKey: "soundEffectsVolume")
        }
    }

    var vibrationEnabled: Bool {
        didSet {
            defaults.set(vibrationEnabled, forKey: "vibrationEnabled")
        }
    }

    init() {
        let defaults = UserDefaults.standard

        self.musicEnabled = defaults.object(forKey: "musicEnabled") as? Bool ?? true
        self.musicVolume = defaults.object(forKey: "musicVolume") as? Double ?? 0.35
        self.soundEffectsEnabled = defaults.object(forKey: "soundEffectsEnabled") as? Bool ?? true
        self.soundEffectsVolume = defaults.object(forKey: "soundEffectsVolume") as? Double ?? 0.70
        self.vibrationEnabled = defaults.object(forKey: "vibrationEnabled") as? Bool ?? true
    }
}
