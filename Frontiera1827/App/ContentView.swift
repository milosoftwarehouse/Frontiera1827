import SwiftUI

/// Coordina il menu principale, la creazione del personaggio e la ripresa della partita.
struct ContentView: View {

    private enum Screen {
        case main, settings, manual, playMenu, introduction
        case characterCreation, characterOrigin, characterRegionSelection, characterCountry
        case characterIdentity(HistoricalOrigin), characterStatsAllocation
        case newGameStory(PlayerCharacter), gameSession(PlayerCharacter, GameSessionCheckpoint)
    }

    @State private var screen: Screen = .main
    @State private var saveError: String?

    @State private var selectedGender: ProtagonistGender = .male
    @State private var playerFirstName = ""
    @State private var playerLastName = ""
    @State private var selectedOrigin: CharacterOrigin = .northAmerica
    @State private var selectedAdditionalRegion: HistoricalRegion?
    @State private var selectedHistoricalOrigin: HistoricalOrigin?

    @State private var hasSavedGame = PlayerCharacterStore.hasSavedCharacter

    private var selectedHistoricalRegion: HistoricalRegion? {
        switch selectedOrigin {
        case .northAmerica:
            return .northAmerica
        case .europe:
            return .europe
        case .centralAmerica:
            return .centralAmerica
        case .other:
            return selectedAdditionalRegion
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()

                switch screen {
                case .settings:
                    SettingsView {
                        screen = .main
                    }

                case .manual:
                    ManualPageView {
                        screen = .main
                    }

                case .newGameStory(let character):
                    NewGameStoryReaderView(character: character) {
                        var openingCheckpoint = GameSessionCheckpoint.initial
                        openingCheckpoint.location = .idle
                        openingCheckpoint.travel = TravelState.openingJourney()
                        screen = .gameSession(character, openingCheckpoint)
                    }

                case .gameSession(let character, let checkpoint):
                    GameSessionView(
                        character: character,
                        checkpoint: checkpoint,
                        showsWelcomeMessage: false
                    ) {
                        exitGameSession()
                    }

                case .characterStatsAllocation:
                    CharacterStatsAllocationView(
                        onConfirm: { attributes, abilities in
                            createPlayerCharacter(
                                attributes: attributes,
                                abilities: abilities
                            )
                        }
                    )

                case .characterCountry:
                    CharacterCountryView(
                        region: selectedHistoricalRegion,
                        onBack: {

                            if selectedOrigin == .other {
                                screen = .characterRegionSelection
                            } else {
                                screen = .characterOrigin
                            }
                        }
                    ) { origin in
                        selectedHistoricalOrigin = origin
                        screen = .characterIdentity(origin)
                        print("Provenienza selezionata: \(origin.name)")
                    }

                case .characterRegionSelection:
                    CharacterRegionSelectionView(
                        onBack: {
                            screen = .characterOrigin
                        },
                        onContinue: { region in
                            selectedAdditionalRegion = region
                            screen = .characterCountry
                        }
                    )

                case .characterOrigin:
                    CharacterOriginView { origin in
                        selectedOrigin = origin

                        if origin == .other {
                            selectedAdditionalRegion = nil
                            screen = .characterRegionSelection
                        } else {
                            selectedAdditionalRegion = nil
                            screen = .characterCountry
                        }
                    }

                case .characterIdentity(let historicalOrigin):
                    CharacterIdentityView(
                        gender: selectedGender,
                        origin: historicalOrigin,
                        onBack: {
                            screen = .characterCountry
                        }
                    ) { firstName, lastName in
                        playerFirstName = firstName
                        playerLastName = lastName
                        screen = .characterStatsAllocation
                    }

                case .characterCreation:
                    CharacterCreationView { gender in
                        selectedGender = gender
                        screen = .characterOrigin
                    }

                case .introduction:
                    IntroductionView {
                        screen = .characterCreation
                    }

                case .playMenu:
                    PlayMenuView(
                        onNewGame: {
                            PlayerCharacterStore.beginNewGame()
                            hasSavedGame = false
                            selectedHistoricalOrigin = nil
                            selectedAdditionalRegion = nil
                            playerFirstName = ""
                            playerLastName = ""
                            screen = .introduction
                        },
                        onLoadGame: {
                            loadPlayerCharacter()
                        },
                        onBack: {
                            screen = .main
                        },
                        hasSavedGame: hasSavedGame
                    )

                case .main:
                    MenuBackdrop()
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        VStack(spacing: GameLayout.gap) {
                            MenuButton(title: "GIOCA") {
                                refreshSavedCharacterStatus()
                                screen = .playMenu
                            }
                            MenuButton(title: "IMPOSTAZIONI") {
                                screen = .settings
                            }
                            MenuButton(title: "SCOPRI IL GDR CARTACEO") {
                                screen = .manual
                            }
                        }
                        .frame(maxWidth: 360)
                        .padding(GameLayout.margin)
                        .background(FrontierPalette.ink.opacity(0.48), in: RoundedRectangle(cornerRadius: GameLayout.corner + 4))
                        .overlay {
                            RoundedRectangle(cornerRadius: GameLayout.corner + 4)
                                .stroke(FrontierPalette.gold.opacity(0.42), lineWidth: 1)
                        }
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.bottom, GameLayout.margin)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
        .alert("Problema con la partita", isPresented: Binding(
            get: { saveError != nil },
            set: { if !$0 { saveError = nil } }
        )) {
            Button("Chiudi", role: .cancel) {}
        } message: {
            Text(saveError ?? "")
        }
        .onAppear {
            refreshSavedCharacterStatus()
        }
    }

    // MARK: - Creazione del personaggio

    private func createPlayerCharacter(
        attributes: [String: Int],
        abilities: [String: Int]
    ) {
        let character = PlayerCharacter(
            firstName: playerFirstName,
            lastName: playerLastName,
            gender: "\(selectedGender)",
            origin: "\(selectedOrigin)",
            country: selectedHistoricalOrigin?.name ?? "Non selezionato",
            skinColor: "Fisso",
            eyeColor: "Fisso",
            hairColor: nil,
            attributes: attributes,
            abilities: abilities
        )

        do {
            try PlayerCharacterStore.startNewGame(with: character)
            screen = .newGameStory(character)

            print("PERSONAGGIO CREATO E SALVATO")
            print("Nome: \(character.firstName) \(character.lastName)")
            print("Salvataggio completato.")

        } catch {
            saveError = "Salvataggio non riuscito. " + error.localizedDescription
            print("ERRORE DURANTE IL SALVATAGGIO: \(error.localizedDescription)")
        }
    }

    // MARK: - Stato del salvataggio

    private func refreshSavedCharacterStatus() {
        hasSavedGame = PlayerCharacterStore.hasSavedCharacter
    }

    // MARK: - Caricamento del personaggio

    private func loadPlayerCharacter() {
        do {
            guard let character = try PlayerCharacterStore.load() else {
                hasSavedGame = false
                print("Nessun personaggio salvato.")
                return
            }

            let checkpoint = try GameSaveManager.loadSessionCheckpoint() ?? .initial
            screen = .gameSession(character, checkpoint)

            print("PERSONAGGIO CARICATO: \(character.firstName) \(character.lastName)")

        } catch {
            refreshSavedCharacterStatus()
            saveError = "Caricamento non riuscito. " + error.localizedDescription
            print("ERRORE DURANTE IL CARICAMENTO: \(error.localizedDescription)")
        }
    }

    // MARK: - Uscita dalla partita

    private func exitGameSession() {
        refreshSavedCharacterStatus()
        screen = .playMenu

    }

}

// Shared spacing for the game's parchment panels and menus.
enum GameLayout {
    static let margin: CGFloat = 16
    static let gap: CGFloat = 14
    static let inset: CGFloat = 18
    static let corner: CGFloat = 14
}



struct MenuBackdrop: View {
    var body: some View {
        Color.black
            .overlay {
                Image(decorative: "MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .blur(radius: 18)
                    .opacity(0.55)
            }
            .clipped()
            .overlay {
                Image(decorative: "MainMenuBackground")
                    .resizable()
                    .scaledToFit()
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

// MARK: - Pulsante del menu principale

struct MenuButton: View {

    @Environment(GameSettings.self) private var settings

    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.buttonTap(settings: settings)
            action()
        } label: {
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .serif))
                .tracking(1.5)
                .minimumScaleFactor(0.75)
                .lineLimit(1)
                .foregroundStyle(FrontierPalette.paper)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 54)
                .background(
                    LinearGradient(colors: [FrontierPalette.pineLight, FrontierPalette.ink.opacity(0.96)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: GameLayout.corner)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: GameLayout.corner)
                        .strokeBorder(FrontierPalette.gold.opacity(0.68), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.28), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}
