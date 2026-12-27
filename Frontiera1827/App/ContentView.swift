import SwiftUI

/// Coordina il menu principale, la creazione del personaggio e la ripresa della partita.
struct ContentView: View {

    @State private var checkpoint = GameSessionCheckpoint.initial
    @State private var saveError: String?
    @State private var showingSettings = false
    @State private var showingManual = false
    @State private var showingPlayMenu = false
    @State private var showingIntroduction = false
    @State private var showingCharacterCreation = false
    @State private var showingCharacterIdentity = false
    @State private var showingCharacterOrigin = false
    @State private var showingCharacterRegionSelection = false
    @State private var showingCharacterCountry = false
    @State private var showingCharacterStatsAllocation = false
    @State private var showingCharacterSheet = false
    @State private var showingGameSession = false
    @State private var showingNewGameStory = false
    @State private var isStartingNewGame = false

    @State private var selectedGender: ProtagonistGender = .male
    @State private var playerFirstName = ""
    @State private var playerLastName = ""
    @State private var selectedOrigin: CharacterOrigin = .northAmerica
    @State private var selectedAdditionalRegion: HistoricalRegion?
    @State private var selectedHistoricalOrigin: HistoricalOrigin?

    @State private var playerCharacter: PlayerCharacter?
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

                if showingSettings {
                    SettingsView {
                        showingSettings = false
                    }

                } else if showingManual {
                    ManualPageView {
                        showingManual = false
                    }

                } else if showingNewGameStory {
                    if let character = playerCharacter {
                        NewGameStoryReaderView(character: character) {
                            var openingCheckpoint = GameSessionCheckpoint.initial
                            openingCheckpoint.location = .idle
                            openingCheckpoint.travel = TravelState.openingJourney()
                            checkpoint = openingCheckpoint
                            showingNewGameStory = false
                            showingGameSession = true
                        }
                    }

                } else if showingGameSession, let character = playerCharacter {
                    GameSessionView(
                        character: character,
                        checkpoint: checkpoint,
                        showsWelcomeMessage: false
                    ) {
                        exitGameSession()
                    }

                } else if showingCharacterSheet, let character = playerCharacter {
                    CharacterSheetView(
                        character: character,
                        onCharacterChange: { updatedCharacter in
                            playerCharacter = updatedCharacter
                            do {
                                try PlayerCharacterStore.save(updatedCharacter)
                                hasSavedGame = true
                            } catch {
                                print("ERRORE DURANTE IL SALVATAGGIO DELLA SCHEDA: \(error.localizedDescription)")
                            }
                        },
                        onBack: {
                            showingCharacterSheet = false
                            showingPlayMenu = true
                        }
                    )

                } else if showingCharacterStatsAllocation {
                    CharacterStatsAllocationView(
                        onConfirm: { attributes, abilities in
                            createPlayerCharacter(
                                attributes: attributes,
                                abilities: abilities
                            )
                        }
                    )

                } else if showingCharacterCountry {
                    CharacterCountryView(
                        region: selectedHistoricalRegion,
                        onBack: {
                            showingCharacterCountry = false

                            if selectedOrigin == .other {
                                showingCharacterRegionSelection = true
                            } else {
                                showingCharacterOrigin = true
                            }
                        }
                    ) { origin in
                        selectedHistoricalOrigin = origin
                        showingCharacterCountry = false
                        showingCharacterIdentity = true
                        print("Provenienza selezionata: \(origin.name)")
                    }

                } else if showingCharacterRegionSelection {
                    CharacterRegionSelectionView(
                        onBack: {
                            showingCharacterRegionSelection = false
                            showingCharacterOrigin = true
                        },
                        onContinue: { region in
                            selectedAdditionalRegion = region
                            showingCharacterRegionSelection = false
                            showingCharacterCountry = true
                        }
                    )

                } else if showingCharacterOrigin {
                    CharacterOriginView { origin in
                        selectedOrigin = origin
                        showingCharacterOrigin = false

                        if origin == .other {
                            selectedAdditionalRegion = nil
                            showingCharacterRegionSelection = true
                        } else {
                            selectedAdditionalRegion = nil
                            showingCharacterCountry = true
                        }
                    }

                } else if showingCharacterIdentity, let historicalOrigin = selectedHistoricalOrigin {
                    CharacterIdentityView(
                        gender: selectedGender,
                        origin: historicalOrigin,
                        onBack: {
                            showingCharacterIdentity = false
                            showingCharacterCountry = true
                        }
                    ) { firstName, lastName in
                        playerFirstName = firstName
                        playerLastName = lastName
                        showingCharacterIdentity = false
                        showingCharacterStatsAllocation = true
                    }

                } else if showingCharacterCreation {
                    CharacterCreationView { gender in
                        selectedGender = gender
                        showingCharacterCreation = false
                        showingCharacterOrigin = true
                    }

                } else if showingIntroduction {
                    IntroductionView {
                        showingIntroduction = false
                        showingCharacterCreation = true
                    }

                } else if showingPlayMenu {
                    PlayMenuView(
                        onNewGame: {
                            showingPlayMenu = false
                            showingIntroduction = true
                        },
                        onLoadGame: {
                            loadPlayerCharacter()
                        },
                        onBack: {
                            showingPlayMenu = false
                        },
                        hasSavedGame: hasSavedGame
                    )

                } else {
                    MenuBackdrop()
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        VStack(spacing: GameLayout.gap) {
                            MenuButton(title: "GIOCA") {
                                refreshSavedCharacterStatus()
                                showingPlayMenu = true
                            }
                            MenuButton(title: "IMPOSTAZIONI") {
                                showingSettings = true
                            }
                            MenuButton(title: "SCOPRI IL GDR CARTACEO") {
                                showingManual = true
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
            checkpoint = .initial

            playerCharacter = character
            hasSavedGame = true
            isStartingNewGame = true

            showingCharacterStatsAllocation = false
            showingNewGameStory = true
            showingGameSession = false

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
                playerCharacter = nil
                hasSavedGame = false
                print("Nessun personaggio salvato.")
                return
            }

            checkpoint = try GameSaveManager.loadSessionCheckpoint() ?? .initial
            playerCharacter = character
            hasSavedGame = true
            isStartingNewGame = false

            showingPlayMenu = false
            showingCharacterSheet = false
            showingGameSession = true

            print("PERSONAGGIO CARICATO: \(character.firstName) \(character.lastName)")

        } catch {
            playerCharacter = nil
            refreshSavedCharacterStatus()
            saveError = "Caricamento non riuscito. " + error.localizedDescription
            print("ERRORE DURANTE IL CARICAMENTO: \(error.localizedDescription)")
        }
    }

    // MARK: - Uscita dalla partita

    private func exitGameSession() {
        do {
            if let character = try PlayerCharacterStore.load() {
                playerCharacter = character
                hasSavedGame = true
            }
        } catch {
            print("ERRORE DURANTE IL RECUPERO DEL PERSONAGGIO: \(error.localizedDescription)")
        }

        showingGameSession = false
        showingCharacterSheet = false
        isStartingNewGame = false
        showingPlayMenu = true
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
