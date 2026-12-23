import SwiftUI

/// Crea lo stato condiviso e rende le impostazioni accessibili alla gerarchia di viste.
@main
struct Frontiera1827App: App {
    @State private var game = GameState()
    @State private var settings = GameSettings()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(game)
                .environment(settings)
                .task {
                    AudioManager.shared.playMenuMusic(settings: settings)
                }
                .onChange(of: settings.musicEnabled) {
                    AudioManager.shared.updateMusic(settings: settings)
                }
                .onChange(of: settings.musicVolume) {
                    AudioManager.shared.updateMusic(settings: settings)
                }
                .onChange(of: settings.soundEffectsEnabled) {
                    AudioManager.shared.updateIntroductionAudio(settings: settings)
                }
                .onChange(of: settings.soundEffectsVolume) {
                    AudioManager.shared.updateIntroductionAudio(settings: settings)
                }
        }
    }
}
