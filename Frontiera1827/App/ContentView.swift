import SwiftUI

/// Coordina il menu principale, la creazione del personaggio e la ripresa della partita.
struct ContentView: View {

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

    @State private var selectedSkinColor = "Medio-chiara"
    @State private var selectedEyeColor = "Marrone"
    @State private var selectedHairColor: String? = "Castano scuro"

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
                Image("MainMenuBackground")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                if showingSettings {
                    SettingsView {
                        showingSettings = false
                    }

                } else if showingManual {
                    ManualPageView {
                        showingManual = false
                    }

                } else if showingNewGameStory {
                    NewGameStoryReaderView {
                        showingNewGameStory = false
                        showingGameSession = true
                    }

                } else if showingGameSession, let character = playerCharacter {
                    GameSessionView(
                        character: character,
                        showsWelcomeMessage: isStartingNewGame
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
                        selectedSkinColor = gender == .male ? "Medio-chiara" : "Chiara"
                        selectedEyeColor = "Marrone"
                        selectedHairColor = gender == .male ? "Castano scuro" : nil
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
                        onDeleteSave: {
                            deleteSavedCharacter()
                        },
                        hasSavedGame: hasSavedGame
                    )

                } else {
                    VStack(spacing: 0) {
                        Spacer()
                        Spacer()
                        VStack(spacing: 12) {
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
                        .frame(maxWidth: 420)
                        .padding(18)
                        .background(.black.opacity(0.58), in: RoundedRectangle(cornerRadius: 10))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(red: 0.88, green: 0.73, blue: 0.48).opacity(0.55), lineWidth: 1)
                        }
                        .padding(.horizontal, 26)
                        .padding(.bottom, max(geometry.safeAreaInsets.bottom, 24) + 18)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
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
            skinColor: selectedSkinColor,
            eyeColor: selectedEyeColor,
            hairColor: selectedHairColor,
            attributes: attributes,
            abilities: abilities
        )

        do {
            try GameSaveManager.deleteAllGameData()
            try PlayerCharacterStore.save(character)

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

            playerCharacter = character
            hasSavedGame = true
            isStartingNewGame = false

            showingPlayMenu = false
            showingCharacterSheet = false
            showingGameSession = true

            print("PERSONAGGIO CARICATO: \(character.firstName) \(character.lastName)")

        } catch {
            playerCharacter = nil
            hasSavedGame = false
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

    // MARK: - Eliminazione del salvataggio

    private func deleteSavedCharacter() {
        do {
            try GameSaveManager.deleteAllGameData()

            playerCharacter = nil
            hasSavedGame = false

            print("SALVATAGGIO ELIMINATO")
            print("TUTTI I DATI DEL MONDO SONO STATI CANCELLATI.")

        } catch {
            print("ERRORE DURANTE L'ELIMINAZIONE DEL SALVATAGGIO: \(error.localizedDescription)")
        }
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
                .foregroundStyle(Color(red: 0.88, green: 0.73, blue: 0.48))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(Color(red: 0.10, green: 0.075, blue: 0.045).opacity(0.90))
                .overlay {
                    RoundedRectangle(cornerRadius: 3)
                        .stroke(
                            Color(red: 0.65, green: 0.45, blue: 0.20),
                            lineWidth: 1.5
                        )
                }
        }
        .buttonStyle(.plain)
    }
}
