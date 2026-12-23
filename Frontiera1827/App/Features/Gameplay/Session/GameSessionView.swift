import SwiftUI

private enum CampMinigameRoute: Identifiable {
    case campWoodcutting
    case forestWoodcutting
    case hunting
    case fireIgnition(WorldObject)
    case grooming
    case waterCollection

    var id: String {
        switch self {
        case .campWoodcutting: "camp-woodcutting"
        case .forestWoodcutting: "forest-woodcutting"
        case .hunting: "hunting"
        case .fireIgnition(let tinder): "fire-ignition-\(tinder.id.uuidString)"
        case .grooming: "grooming"
        case .waterCollection: "water-collection"
        }
    }

    var title: String {
        switch self {
        case .campWoodcutting: "TAGLIA IL CIOCCO"
        case .forestWoodcutting: "USCITA NEI BOSCHI"
        case .hunting: "BATTUTA DI CACCIA"
        case .fireIgnition: "ACCENDI IL FUOCO"
        case .grooming: "STRIGLIA IL CAVALLO"
        case .waterCollection: "RACCOGLI L'ACQUA"
        }
    }

    var woodActivity: WoodcuttingGame.Mode? {
        switch self {
        case .forestWoodcutting: .forest
        case .campWoodcutting: .camp
        default: nil
        }
    }
}

private enum TentRestAction: Equatable {
    case sleep
    case rest

    var hours: Double {
        switch self {
        case .sleep: 8
        case .rest: 1
        }
    }

    var confirmationTitle: String {
        switch self {
        case .sleep: "Dormi per 8 ore?"
        case .rest: "Riposa per 1 ora?"
        }
    }

    var confirmationMessage: String {
        switch self {
        case .sleep: "Il tempo, il fuoco e le condizioni del personaggio avanzeranno di 8 ore."
        case .rest: "Il tempo, il fuoco e le condizioni del personaggio avanzeranno di 1 ora."
        }
    }

    var artworkName: String {
        switch self {
        case .sleep: "TentSleepArtwork"
        case .rest: "TentRestArtwork"
        }
    }

    var activityTitle: String {
        switch self {
        case .sleep: "IL PROTAGONISTA DORME"
        case .rest: "IL PROTAGONISTA SI RIPOSA"
        }
    }

    var recoveryMode: CharacterRecoveryMode {
        switch self {
        case .sleep: .sleeping
        case .rest: .resting
        }
    }
}

private enum CampHotspot: String, CaseIterable, Identifiable {
    case tent, fire, pot, horse, supplies, wood, trail, rifle, axe
    var id: String { rawValue }
    var title: String {
        switch self {
        case .tent: return "LA TENDA"
        case .fire: return "IL FUOCO"
        case .pot: return "LA PENTOLA"
        case .horse: return "IL CAVALLO"
        case .supplies: return "LE PROVVISTE"
        case .wood: return "LA LEGNA"
        case .trail: return "IL SENTIERO"
        case .rifle: return "IL FUCILE"
        case .axe: return "L'ACCETTA"
        }
    }
    var description: String {
        switch self {
        case .tent:
            return
                "Una tenda di tela montata nella radura. Al suo interno si trova un giaciglio e uno spazio riparato dalle intemperie."
        case .fire:
            return "Un focolare per la legna tagliata. Le foglie secche servono da esca per accenderlo."
        case .pot:
            return "Una pentola di ghisa per bollire acqua e preparare pasti sul fuoco."
        case .horse:
            return "Un cavallo sellato pascola poco distante dall'accampamento."
        case .supplies:
            return "Casse, sacchi e borse contenenti materiali e provviste dell'accampamento."
        case .wood:
            return "Nell'hotspot puoi depositare i ciocchi e raccogliere la legna tagliata."
        case .trail:
            return "Un sentiero attraversa la vegetazione e si inoltra nella foresta."
        case .rifle:
            return "Il fucile è appoggiato nel suo punto originario dell'accampamento."
        case .axe:
            return
                "L'accetta è appoggiata nel suo punto originario. Usala per raccogliere legna o tagliare un ciocco depositato nella catasta."
        }
    }
    var symbol: String {
        switch self {
        case .tent: return "tent.fill"
        case .fire: return "flame.fill"
        case .pot: return "frying.pan.fill"
        case .horse: return "pawprint.fill"
        case .supplies: return "shippingbox.fill"
        case .wood: return "tree.fill"
        case .trail: return "arrow.up.forward"
        case .rifle: return "scope"
        case .axe: return "hammer.fill"
        }
    }
    var position: CGPoint {
        switch self {
        case .tent: return CGPoint(x: 0.73, y: 0.52)
        case .fire: return CGPoint(x: 0.51, y: 0.76)
        case .pot: return CGPoint(x: 0.49, y: 0.52)
        case .horse: return CGPoint(x: 0.22, y: 0.49)
        case .supplies: return CGPoint(x: 0.82, y: 0.77)
        case .wood: return CGPoint(x: 0.18, y: 0.77)
        case .trail: return CGPoint(x: 0.50, y: 0.36)
        case .rifle: return CGPoint(x: 0.88, y: 0.55)
        case .axe: return CGPoint(x: 0.30, y: 0.72)
        }
    }
}

private struct CampRecipeBook: View {
    let contents: [WorldObject]
    let cookingLevel: Int
    let burning: Bool
    let ink: Color
    let paper: Color
    @Binding var selection: String
    let readyIDs: Set<String>
    let cook: (CampCookingRecipe) -> Void

    private var water: Double {
        contents.reduce(0) { $0 + (Double($1.customProperties["waterMilliliters"] ?? "") ?? 0) }
    }

    var body: some View {
        let recipes = CampCookingRecipe.all
        if let recipe = recipes.first(where: { $0.id == selection }) ?? recipes.first {
            let locked = cookingLevel < recipe.requiredLevel
            let ready = readyIDs.contains(recipe.id) && burning
            let keys = Set(contents.compactMap { $0.customProperties["campObjectKey"] })
            let missing = recipe.ingredients.filter { !keys.contains($0.rawValue) }.map(\.name)
            let deficit = max(0, Int(recipe.waterMilliliters - water))
            let needed = missing + (deficit > 0 ? ["\(deficit) ml d’acqua"] : [])

            VStack(alignment: .leading, spacing: 9) {
                Menu {
                    if !readyIDs.isEmpty {
                        Menu("Ingredienti pronti (\(readyIDs.count))") {
                            ForEach(recipes.filter { readyIDs.contains($0.id) }) { item in
                                Button(item.name) { selection = item.id }
                            }
                        }
                    }
                    ForEach(CampCookingRecipe.levels, id: \.self) { level in
                        Menu {
                            ForEach(recipes.filter { $0.requiredLevel == level }) { item in
                                Button(item.name) { selection = item.id }
                            }
                        } label: {
                            Label("Cucinare \(level)", systemImage: level > cookingLevel ? "lock.fill" : "book")
                        }
                    }
                } label: {
                    HStack {
                        Text(recipe.name).font(.system(size: 15, weight: .bold, design: .serif))
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityHint("Scegli una ricetta per livello")
                Divider()
                HStack {
                    Label(
                        "Cucinare \(recipe.requiredLevel)", systemImage: locked ? "lock.fill" : "checkmark.circle.fill")
                    Spacer()
                    Text("\(Int(recipe.calories)) kcal")
                }
                .bold()
                Text("\(recipe.description) · \(Int(recipe.waterMilliliters)) ml d’acqua")
                if locked {
                    Text("Per questo piatto serve Cucinare a livello \(recipe.requiredLevel).")
                }
                if !needed.isEmpty {
                    Text("Da aggiungere: \(needed.joined(separator: ", ")).")
                }
                if !burning { Text("Accendi il fuoco per cucinare.") }
                Button {
                    if ready { cook(recipe) }
                } label: {
                    Text("CUOCI")
                        .bold()
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(paper)
                        .background(ink, in: RoundedRectangle(cornerRadius: 5))
                }
                .buttonStyle(.plain)
                .disabled(!ready)
                .opacity(ready ? 1 : 0.5)
            }
            .font(.system(size: 12, design: .serif))
            .foregroundStyle(ink)
            .padding(10)
            .background(paper.opacity(0.65), in: RoundedRectangle(cornerRadius: 6))
        }
    }
}

/// Coordina scena, tutorial e interazioni con la simulazione durante la partita.
struct GameSessionView: View {
    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase

    let initialCharacter: PlayerCharacter
    let onExit: () -> Void

    @State private var world: WorldSimulationCoordinator?
    @State private var simulation: PlayerCharacterSimulationController?
    @State private var campService: CampWorldInteractionService?
    @State private var campfire: CampfireSimulation?
    @State private var cookingChallenge: CookingChallenge?
    @State private var activeMinigame: CampMinigameRoute?
    @State private var activeWoodLogID: UUID?
    @State private var showingTentInterior = false
    @State private var pendingTentRestAction: TentRestAction?
    @State private var activeTentRestAction: TentRestAction?
    @State private var showingTentChest = false
    @State private var isIdleScenePresented = false
    @State private var isCampDismantlingPresented = false
    @State private var travel = TravelState()
    @State private var savedLocation: GameSessionLocation = .camp
    @State private var savedPhaseIndex = 0
    @State private var savedActionProgress = 0
    @State private var selectedSaddlebagID: UUID?
    @State private var isWelcomeMessagePresented: Bool
    @State private var tutorialStep: Int? = nil

    @State private var character: PlayerCharacter
    @State private var selectedActivity: CharacterActivityLevel = .resting

    @State private var showingStatusPanel = false
    @State private var showingCharacterSheet = false
    @State private var showingInventorySheet = false
    @State private var isSuppliesDepositExpanded = false
    @State private var isCarriedSuppliesExpanded = false

    private enum PotTab { case pot, recipes, roast }
    @State private var potTab: PotTab = .pot
    @State private var selectedRecipeID = "venison_broth"
    @State private var selectedHotspot: CampHotspot?

    private var cookingLevel: Int {
        character.abilities[CharacterAbility.cucinare.rawValue, default: 0]
    }
    @State private var hotspotScrollRevision = 0
    @State private var hotspotReturnToTopRevision = 0
    @State private var selectedGroundDeposit: WorldInspectionPoint?

    @State private var objectBeingPlaced: WorldObject?

    @State private var currentDate = Date()
    @State private var clockAnchor = ContinuousClock.now

    private var clockRate: Double {
        guard scenePhase == .active, !isWelcomeMessagePresented, !isIdleScenePresented,
            !isCampDismantlingPresented, activeMinigame == nil, cookingChallenge == nil,
            let clock = world?.timeSimulation.clock, !clock.isPaused else { return 0 }
        return clock.gameSecondsPerRealSecond
    }
    @State private var currentWeather: WorldWeatherState?
    @State private var currentCondition: CharacterPhysiologicalCondition = .normal

    @State private var hydration: Double = 100
    @State private var energy: Double = 100
    @State private var fatigue: Double = 0
    @State private var bodyCleanliness: Double = 100
    @State private var bodyTemperature: Double = 37

    @State private var interactionMessage: String?
    @State private var interactionMessageDismissalTask: Task<Void, Never>?
    @State private var characterThought: CharacterThought?
    @State private var thoughtEngine = CharacterThoughtEngine()
    @State private var errorMessage: String?

    @State private var interactionRevision = 0

    init(
        character: PlayerCharacter,
        showsWelcomeMessage: Bool = false,
        onExit: @escaping () -> Void
    ) {
        let checkpoint = (try? GameSaveManager.loadSessionCheckpoint()) ?? .initial
        self.initialCharacter = character
        self.onExit = onExit
        _isWelcomeMessagePresented = State(initialValue: showsWelcomeMessage)
        _tutorialStep = State(initialValue: showsWelcomeMessage ? nil : checkpoint.tutorialStep)
        _character = State(initialValue: character)
        var route = checkpoint.travel ?? TravelState()
        route.restoreRoute()
        _travel = State(initialValue: route)
        _savedLocation = State(initialValue: checkpoint.location)
        _savedPhaseIndex = State(initialValue: checkpoint.phaseIndex)
        _savedActionProgress = State(initialValue: checkpoint.actionProgress)
        _bodyCleanliness = State(initialValue: checkpoint.bodyCleanliness)
        _selectedActivity = State(initialValue: checkpoint.selectedActivity)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                background

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            header
                                .id("scene-scroll-top")
                            campsiteScene
                            sceneInformationPanel

                            if let errorMessage {
                                Text(errorMessage)
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(.red)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 12)
                            }

                            Color.clear
                                .frame(height: 1)
                                .id("scene-scroll-bottom")
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                        .padding(.bottom, 25)
                        .frame(maxWidth: 650)
                        .frame(maxWidth: .infinity)
                    }
                    .scrollIndicators(.hidden)
                    .onChange(of: hotspotScrollRevision) { _, _ in
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo("scene-scroll-bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: hotspotReturnToTopRevision) { _, _ in
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo("scene-scroll-top", anchor: .top)
                        }
                    }
                }

                if showingStatusPanel {
                    statusOverlay
                        .transition(
                            .opacity.combined(
                                with: .move(edge: .bottom)
                            )
                        )
                        .zIndex(10)
                }

                if showingCharacterSheet {
                    CharacterSheetView(
                        character: character,
                        journalDate: currentDate,
                        campService: campService,
                        canDepositInSupplies: true,
                        onRequestGroundPlacement: { object in
                            showingCharacterSheet = false
                            beginManualGroundPlacement(object)
                        },
                        onRequestSuppliesDeposit: depositSupplyObject,
                        onEat: eatFood,
                        onDrink: drinkWater,
                        onStoreInContainer: storeInventoryObject,
                        onRetrieveFromContainer: retrieveInventoryObject,
                        onMoveToBodySlot: moveInventoryObjectToBody,
                        onMoveToHand: moveInventoryObjectToHand,
                        onRemoveClothing: removeInventoryClothing,
                        onDrawWeapon: drawInventoryWeapon,
                        onReturnToOriginalPosition: returnEquipmentToOrigin,
                        onCharacterChange: { updatedCharacter in
                            simulation?.replaceCharacter(updatedCharacter)
                            character = updatedCharacter
                            saveCharacter()
                        },
                        onBack: {
                            showingCharacterSheet = false
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(12)
                }

                if showingTentInterior {
                    tentInteriorOverlay
                        .zIndex(15)
                }

                if let activeTentRestAction {
                    SessionActivityOverlay(
                        artworkName: activeTentRestAction.artworkName,
                        activityTitle: activeTentRestAction.activityTitle,
                        detail: "Il tempo passa nella quiete della tenda…"
                    )
                        .zIndex(40)
                }

                if showingInventorySheet && showingTentInterior {
                    tentInventoryOverlay
                        .zIndex(17)
                }

                if showingTentChest,
                    let campService,
                    let chest = campService.object(withCampObjectKey: "tent_chest")
                {
                    TentChestPanel(
                        chest: chest,
                        storedObjects: campService.containerContents(of: chest.id),
                        carriedObjects: campService.inventoryObjects().filter {
                            $0.id != chest.id && $0.location.parentObjectID != chest.id
                                && $0.location.kind != .attachedToSupport
                                && InventoryStorageSlots.canStore($0, in: chest)
                        },
                        onStore: { storeInTentChest($0, chest: chest) },
                        onRetrieve: retrieveFromTentChest,
                        onClose: { showingTentChest = false }
                    )
                    .zIndex(18)
                }

                // Pannello del deposito selezionato.
                if let deposit = selectedGroundDeposit,
                    let campService
                {
                    GroundDepositPanel(
                        deposit: deposit,
                        objects: campService.objects(in: deposit.id),
                        onPickUp: { object in
                            pickUpGroundDepositObject(object)
                        },
                        onClose: {
                            selectedGroundDeposit = nil
                        }
                    )
                    .id(interactionRevision)
                    .zIndex(20)
                }

                if isWelcomeMessagePresented {
                    welcomeMessageOverlay
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        .zIndex(30)
                }

                if let tutorialStep, !isWelcomeMessagePresented {
                    tutorialCoachmark(step: tutorialStep)
                        .transition(.opacity)
                        .animation(.easeInOut(duration: 0.25), value: tutorialStep)
                        .zIndex(29)
                }

                if let interactionMessage {
                    Text(interactionMessage)
                        .font(.system(size: 13, weight: .semibold, design: .serif))
                        .foregroundStyle(darkInk)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 11)
                        .background(
                            parchmentLight.opacity(0.96), in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(gold.opacity(0.8), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 28)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                        .allowsHitTesting(false)
                        .zIndex(50)
                }
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .ignoresSafeArea(edges: .bottom)
        .preferredColorScheme(.dark)
        .onAppear {
            AudioManager.shared.beginGameplay(settings: settings)
            showTutorialThoughtExampleIfNeeded()
            startSession()
            restoreSavedLocation()
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase != .active else { return }
            saveCharacter()
        }
        .onChange(of: interactionMessage) { _, message in
            scheduleInteractionMessageDismissal(for: message)
        }
        .onChange(of: tutorialStep) { _, step in
            if step == 21 {
                showTutorialThoughtExampleIfNeeded()
            } else if characterThought?.id == "tutorial-thought-introduction" {
                withAnimation(.easeOut(duration: 0.2)) {
                    characterThought = nil
                }
            }
            persistCheckpoint()
        }
        .onChange(of: selectedSaddlebagID) { _, bagID in
            if tutorialStep == 12 && bagID != nil { tutorialStep = 13 }
        }
        .onChange(of: showingTentInterior) { _, isShowing in
            if tutorialStep == 17 && isShowing { tutorialStep = 18 }
            if tutorialStep == 20 && !isShowing { tutorialStep = 21 }
            if tutorialStep == 25 && !isShowing { tutorialStep = 26 }
        }
        .onChange(of: showingStatusPanel) { _, isShowing in
            if tutorialStep == 22 && isShowing { tutorialStep = 23 }
        }
        .onChange(of: showingCharacterSheet) { _, isShowing in
            if tutorialStep == 23 && isShowing { tutorialStep = 24 }
        }
        .onChange(of: isIdleScenePresented) { _, isPresented in
            if tutorialStep == 26 && isPresented { tutorialStep = 27 }
        }
        .onDisappear {
            saveCharacter()
            AudioManager.shared.endGameplay()
        }
        .task(id: clockRate) {
            let rate = clockRate
            guard rate > 0 else { return }
            clockAnchor = .now
            while !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(1))
                    guard let simulation, rate == clockRate else { return }
                    let now = ContinuousClock.now
                    let hours = clockAnchor.duration(to: now).timeInterval * rate / 3600
                    clockAnchor = now
                    simulation.setActivity(selectedActivity)
                    guard try simulation.advanceHours(hours) != nil else { continue }
                    try campService?.advanceHorse(hours: hours)
                    bodyCleanliness = max(0, bodyCleanliness - hours * 0.5)
                    refreshDisplay()
                } catch is CancellationError {
                    return
                } catch {
                    errorMessage = error.localizedDescription
                    return
                }
            }
        }
        .task(id: campfire?.state.isBurning) {
            guard let campfire, campfire.state.isBurning else { return }
            await runCampfireCountdown(campfire)
        }
        .task {
            await runCharacterThoughts()
        }
        .fullScreenCover(item: $cookingChallenge) { challenge in
            CookingGameView(portrait: portraitImage, challenge: challenge, cancel: { cookingChallenge = nil }) {
                cookingChallenge = nil
                switch challenge {
                case .pot(let recipe): cookPotRecipe(recipe)
                case .roast(let meat): roastMeat(meat)
                }
            }
        }
        .fullScreenCover(item: $activeMinigame) { route in
            if case .grooming = route {
                HorseGroomingView(portrait: portraitImage, close: { activeMinigame = nil }) {
                    guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
                    let before = campService.horseStatus.condition
                    try campService.tendHorse()
                    let after = campService.horseStatus.condition
                    interactionRevision += 1
                    saveCharacter()
                    return (before, after)
                }
            } else if case .hunting = route {
                HuntingGameView(portrait: portraitImage, onReturn: finishHuntingMinigame)
            } else if let mode = route.woodActivity {
                WoodcuttingGameView(mode: mode, portrait: portraitImage, complete: completeWoodActivity) {
                    activeWoodLogID = nil
                    activeMinigame = nil
                }
            } else {
                CampMinigameScreen(
                    portrait: portraitImage,
                    route: route,
                    onClose: { activeMinigame = nil },
                    onCompleteFireIgnition: { tinder in
                        if igniteCampfire(using: tinder) {
                            if tutorialStep == 4 { tutorialStep = 5 }
                            interactionRevision += 1
                            saveCharacter()
                            activeMinigame = nil
                        }
                    },
                    onCompleteWaterCollection: {
                        guard let campService else { return }
                        do {
                            try campService.fillWaterskinFromCreek()
                            if tutorialStep == 9 { tutorialStep = 10 }
                            interactionRevision += 1
                            interactionMessage = "L'otre è stato riempito con un litro d'acqua."
                            errorMessage = nil
                            saveCharacter()
                            activeMinigame = nil
                        } catch {
                            errorMessage = error.localizedDescription
                            activeMinigame = nil
                        }
                    }
                )
            }
        }
        .fullScreenCover(isPresented: $isCampDismantlingPresented) {
            CampDismantlingMinigameView(
                portrait: portraitImage,
                initialTaskIndex: savedPhaseIndex,
                initialActionProgress: savedActionProgress,
                onCancel: {
                    persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
                    isCampDismantlingPresented = false
                },
                onComplete: {
                    do {
                        guard let campService else {
                            throw CampWorldInteractionError.objectNotAvailable
                        }
                        try campService.packCampTentForTravel()
                        saveCharacter()
                    } catch {
                        errorMessage = error.localizedDescription
                        return
                    }
                    persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0)
                    isCampDismantlingPresented = false
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(350))
                        isIdleScenePresented = true
                    }
                },
                onProgress: { phase, progress in
                    persistCheckpoint(location: .dismantling, phaseIndex: phase, actionProgress: progress)
                }
            )
        }
        .fullScreenCover(isPresented: $isIdleScenePresented) {
            IdleSceneView(
                playerPortrait: protagonistPortrait,
                travel: travel,
                status: trailStatus,
                perform: performTravelAction,
                advanceJourney: { chapter, step in
                    _ = try performTravelAction(.ride(chapter, step))
                    guard let journal = travel.journal else { throw CampWorldInteractionError.objectNotAvailable }
                    return (journal, trailStatus)
                },
                portrait: portraitImage,
                characterName: "\(character.firstName) \(character.lastName)",
                showsTutorialIntro: tutorialStep == 27,
                onTutorialCompleted: {
                    tutorialStep = nil
                    persistCheckpoint()
                },
                startsAtSetup: savedLocation == .settingUp,
                setupTaskIndex: savedPhaseIndex,
                setupActionProgress: savedActionProgress,
                onReturnToCamp: {
                    persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
                    isIdleScenePresented = false
                },
                onSetupStarted: {
                    persistCheckpoint(location: .settingUp, phaseIndex: 0, actionProgress: 0)
                },
                onSetupProgress: { phase, progress in
                    persistCheckpoint(location: .settingUp, phaseIndex: phase, actionProgress: progress)
                },
                onSetupCancelled: {
                    persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0)
                },
                onSetupCompleted: {
                    do {
                        try campService?.unpackCampTentFromHorseSaddle()
                        saveCharacter()
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                    persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
                },
                canStartSetup: { campService?.hasTentInHorseSaddle == true }
            )
        }
        .sheet(
            isPresented: Binding(
                get: { showingInventorySheet && !showingTentInterior },
                set: { if !$0 { showingInventorySheet = false } }
            )
        ) {
            NavigationStack {
                ScrollView {
                    CharacterInventoryView(
                        campService: campService,
                        canDepositInSupplies: true,
                        onRequestGroundPlacement: { object in
                            showingInventorySheet = false
                            beginManualGroundPlacement(object)
                        },
                        onRequestSuppliesDeposit: depositSupplyObject,
                        onEat: eatFood,
                        onDrink: drinkWater,
                        onStoreInContainer: storeInventoryObject,
                        onRetrieveFromContainer: retrieveInventoryObject,
                        onMoveToBodySlot: moveInventoryObjectToBody,
                        onMoveToHand: moveInventoryObjectToHand,
                        onRemoveClothing: removeInventoryClothing,
                        onDrawWeapon: drawInventoryWeapon,
                        onReturnToOriginalPosition: returnEquipmentToOrigin
                    )
                    .padding()
                }
                .background(parchment.ignoresSafeArea())
                .navigationTitle("Inventario")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Chiudi") { showingInventorySheet = false }
                    }
                }
            }
        }
        .confirmationDialog(
            pendingTentRestAction?.confirmationTitle ?? "Conferma riposo",
            isPresented: Binding(
                get: { pendingTentRestAction != nil },
                set: { if !$0 { pendingTentRestAction = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let action = pendingTentRestAction {
                Button(action == .sleep ? "Dormi" : "Riposa") {
                    pendingTentRestAction = nil
                    beginTentRest(action)
                }
            }
            Button("Annulla", role: .cancel) {
                pendingTentRestAction = nil
            }
        } message: {
            Text(pendingTentRestAction?.confirmationMessage ?? "")
        }
    }

    // MARK: - Percorso guidato e azioni disponibili

    private func showTutorialThoughtExampleIfNeeded() {
        guard tutorialStep == 21 else { return }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            characterThought = CharacterThought(
                id: "tutorial-thought-introduction",
                text: "Questa nuvoletta mostra ciò che mi passa per la mente mentre viaggio."
            )
        }
    }

    // La guida distingue gli hotspot apribili dalle azioni consentite nel pannello già aperto.
    private func tutorialAllows(_ hotspot: CampHotspot) -> Bool {
        guard let tutorialStep else { return true }

        let allowedHotspots: Set<CampHotspot> =
            switch tutorialStep {
            case 0: [.wood]
            case 1: [.axe]
            case 2: [.axe]
            case 3: [.fire]
            case 4: [.fire, .wood]
            case 5, 6, 7: [.rifle]
            case 8, 9, 10: [.pot, .fire]
            case 11, 12: [.horse]
            case 13, 14: [.supplies]
            case 15: [.axe]
            case 16, 17, 18: [.tent]
            case 24, 25: [.tent]
            case 26: [.trail]
            default: []
            }
        return allowedHotspots.contains(hotspot)
    }

    private func tutorialAllowsActions(for hotspot: CampHotspot) -> Bool {
        guard let tutorialStep else { return true }

        switch (tutorialStep, hotspot) {
        case (1, .axe), (2, .axe), (4, .fire), (4, .wood),
            (6, .rifle), (7, .rifle), (9, .pot), (10, .pot),
            (12, .horse),
            (14, .supplies), (15, .axe), (17, .tent), (18, .tent),
            (24, .tent), (25, .tent),
            (26, .trail):
            return true
        default:
            return false
        }
    }

    private func tutorialAllowsAction(_ title: String) -> Bool {
        guard let tutorialStep else { return true }
        let title = title.uppercased()

        switch tutorialStep {
        case 20:
            return title.contains("ESCI DALLA TENDA")
        case 21:
            return title == "CONTINUA"
        case 1:
            return title.contains("PRENDI L'ACCETTA") || title.contains("ESCI PER RACCOGLIERE LEGNA")
        case 2:
            return title.contains("TAGLIA IL CIOCCO")
        case 4:
            return title.contains("DEPOSITA") || title.contains("ACCENDI IL FUOCO")
        case 6:
            return title.contains("PRENDI IL FUCILE")
        case 7:
            return title.contains("VAI A CACCIA")
        case 9:
            return title.contains("RACCOGLI 1 L")
        case 10:
            return title.contains("CUOCI") || title.contains("PREPARA") || title.contains("ARROSTISCI")
        case 12:
            return title.contains("BISACCIA") || title.contains("SELLA")
        case 14:
            return title.contains("DEPOSITA")
        case 15:
            return title.contains("RIPONI L'ACCETTA")
        case 17:
            return title.contains("ENTRA NELLA TENDA")
        case 18:
            return title.contains("RIPONI") || title.contains("BAULE")
        case 24:
            return title.contains("ENTRA NELLA TENDA") || title.contains("RIPOSA · 1 ORA")
        case 25:
            return title.contains("ESCI DALLA TENDA")
        case 26:
            return title.contains("SMANTELLA L'ACCAMPAMENTO")
        default:
            return false
        }
    }

    private func tutorialCoachmark(step: Int) -> some View {
        let copy: (String, String) =
            switch step {
            case 0:
                (
                    "La catasta è vuota",
                    "Per prima cosa apri LEGNA. In questo tutorial faremo un passaggio alla volta: ti guiderò tra gli hotspot e le azioni essenziali per prendere confidenza con il sistema di gioco."
                )
            case 1:
                (
                    "Raccogliamo la legna",
                    "Apri ACCETTA, prendila e scegli ESCI PER RACCOGLIERE LEGNA. Trova il ramo e tre mucchietti di foglie, poi segui le frecce per ricavare un ciocco."
                )
            case 2:
                (
                    "Taglia il ciocco",
                    "Nell'hotspot ACCETTA scegli TAGLIA IL CIOCCO e centra la venatura. Dosa la forza per spaccarlo in due e alimentare il fuoco."
                )
            case 3: ("Apri il focolare", "Seleziona FUOCO per vedere i materiali necessari e le azioni disponibili.")
            case 4:
                (
                    "Accendi il fuoco",
                    "Deposita nel focolare la legna tagliata e le foglie secche, poi accendi il fuoco completando il minigioco."
                )
            case 5: ("Apri l'hotspot del fucile", "Seleziona FUCILE per vedere l'arma e la sua azione disponibile.")
            case 6: ("Raccogli il fucile", "Premi PRENDI IL FUCILE. L'arma verrà aggiunta al tuo inventario.")
            case 7:
                (
                    "Vai a caccia",
                    "Nell'hotspot FUCILE scegli VAI A CACCIA. Prepara la bisaccia e cattura almeno una preda. Le lepri offrono tre tentativi."
                )
            case 8:
                ("Apri la pentola", "Seleziona PENTOLA. Qui vedrai le azioni per l'acqua e la preparazione del cibo.")
            case 9:
                (
                    "Raccogli l'acqua",
                    "Avvia RACCOGLI 1 L D'ACQUA DAL TORRENTE e completa la raccolta per riempire l'otre."
                )
            case 10:
                (
                    "Prepara un pasto",
                    "Aggiungi acqua e selvaggina nella scheda Pentola. Apri Ricettario, scegli Brodo di selvaggina e premi CUOCI."
                )
            case 11:
                (
                    "Apri l'hotspot del cavallo",
                    "Seleziona CAVALLO per vedere i contenitori e le informazioni sul suo stato."
                )
            case 12:
                (
                    "Esamina una bisaccia",
                    "Apri una bisaccia o la sella. Osserva gli oggetti contenuti e le azioni di trasferimento disponibili."
                )
            case 13:
                (
                    "Apri le provviste",
                    "Seleziona PROVVISTE per distinguere ciò che è depositato al campo da ciò che porti con te."
                )
            case 14:
                ("Deposita una provvista", "Apri OGGETTI TRASPORTATI e deposita una provvista nel deposito del campo.")
            case 15: ("Riponi l'accetta", "Apri ACCETTA e scegli RIPONI L'ACCETTA per rimetterla al suo posto.")
            case 16: ("Apri la tenda", "Seleziona TENDA per scoprire le funzioni del rifugio.")
            case 17: ("Entra nel rifugio", "Premi ENTRA NELLA TENDA per accedere al giaciglio e al baule.")
            case 18: ("Usa il baule", "Apri il baule della tenda e riponi un oggetto compatibile.")
            case 19:
                (
                    "Apri e usa l'inventario",
                    "Nella scena interna, tocca l'icona dello zaino sulla destra per aprire l'inventario. Il baule sulla sinistra resta disattivato durante questo passaggio. Poi tieni premuto su un oggetto, trascinalo sullo slot di una mano nella figura e rilascia."
                )
            case 20:
                (
                    "Esci dalla tenda",
                    "Chiudi prima la schermata dello zaino con CHIUDI. Poi premi ESCI DALLA TENDA per tornare alla scena esterna."
                )
            case 21:
                (
                    "La nuvoletta dei pensieri",
                    "Ora sei fuori dalla tenda. La nuvoletta mostra ciò che passa per la mente del personaggio in base alla situazione. Leggi l'esempio qui sotto, poi premi CONTINUA."
                )
            case 22:
                (
                    "Leggi le condizioni",
                    "Apri il pannello delle condizioni e osserva i valori principali del personaggio."
                )
            case 23: ("Esplora la scheda", "Apri la scheda completa del personaggio, poi torna al campo.")
            case 24:
                (
                    "Riposati un'ora",
                    "Chiudi la scheda del personaggio, apri l'hotspot TENDA ed entra. Scegli RIPOSA · 1 ORA e conferma: così vedrai come il riposo fa avanzare il tempo."
                )
            case 25:
                ("Torna all'accampamento", "Dopo il riposo, premi ESCI DALLA TENDA per tornare alla scena esterna.")
            case 26:
                (
                    "Preparati a ripartire",
                    "Apri SENTIERO e scegli SMANTELLA L'ACCAMPAMENTO E PARTI. Segui le fasi per caricare la tenda sul cavallo."
                )
            case 27:
                (
                    "La strada è aperta",
                    "Nell'Idle Scene esplora la mappa e seleziona un luogo. Hai completato il percorso guidato e ora puoi continuare il viaggio."
                )
            default:
                (
                    "Tutorial completato",
                    "Hai preso confidenza con le azioni fondamentali per gestire l'accampamento e proseguire il viaggio."
                )
            }

        let card = VStack(alignment: .leading, spacing: 8) {
            Text("\(character.firstName.uppercased()) · TUTORIAL")
                .font(.system(size: 10, weight: .black, design: .serif)).tracking(1)
            Text(copy.0).font(.system(size: 18, weight: .bold, design: .serif))
            Text(copy.1).font(.system(size: 13, design: .serif)).fixedSize(horizontal: false, vertical: true)
            if step == 21 {
                characterThoughtBubble(
                    characterThought?.text ?? "Questa nuvoletta mostra ciò che mi passa per la mente mentre viaggio."
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if step == 21 {
                actionButton("CONTINUA") {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        tutorialStep = 22
                    }
                }
            }
            Text("\(min(step + 1, 28)) / 28")
                .font(.system(size: 9, weight: .bold, design: .serif)).frame(maxWidth: .infinity, alignment: .trailing)
        }
        .foregroundStyle(darkInk)
        .padding(14)
        .frame(maxWidth: 440, alignment: .leading)
        .frame(maxWidth: .infinity)
        .background(parchmentLight.opacity(0.97), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold, lineWidth: 1.5))
        .shadow(color: .black.opacity(0.35), radius: 12, y: 5)
        .padding(.horizontal, 16)
        .padding(.top, 8)

        // La scheda intercetta lo scorrimento solo se il testo supera lo spazio disponibile.
        return ViewThatFits(in: .vertical) {
            card
                .fixedSize(horizontal: false, vertical: true)
                .allowsHitTesting(step == 21)
            ScrollView(.vertical) {
                card
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxHeight: 330, alignment: .top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.top, 76)
    }

    // MARK: - Colori

    private var darkInk: Color {
        Color(red: 0.19, green: 0.12, blue: 0.07)
    }

    private var parchment: Color {
        Color(red: 0.88, green: 0.78, blue: 0.59)
    }

    private var parchmentLight: Color {
        Color(red: 0.94, green: 0.86, blue: 0.70)
    }

    private var gold: Color {
        Color(red: 0.66, green: 0.45, blue: 0.21)
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.075, green: 0.065, blue: 0.045),
                Color(red: 0.16, green: 0.105, blue: 0.055),
                Color(red: 0.055, green: 0.045, blue: 0.03)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    // MARK: - Intestazione

    private var header: some View {
        VStack(spacing: 4) {
            Text("FRONTIERA")
                .font(.system(size: 23, weight: .black, design: .serif))
                .tracking(4)
                .foregroundStyle(parchmentLight)

            Text("1827")
                .font(.system(size: 13, weight: .bold, design: .serif))
                .tracking(7)
                .foregroundStyle(gold)

            Text("ACCAMPAMENTO NEL BOSCO")
                .font(.system(size: 9, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(parchment.opacity(0.75))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(darkInk.opacity(0.65))
        .overlay(alignment: .bottom) {
            Rectangle().fill(gold).frame(height: 1)
        }
    }

    // MARK: - Scena del personaggio

    private var campsiteArtworkName: String {
        let hasRifle = campService?.object(withCampObjectKey: "camp_rifle")?.location.kind == .onGround
        let hasAxe = campService?.object(withCampObjectKey: "camp_axe")?.location.kind == .onGround
        let fireIsOut = !(campfire?.state.isBurning ?? false)

        return switch (hasRifle, hasAxe, fireIsOut) {
        case (true, true, false): "ForestCampScene"
        case (false, true, false): "ForestCampSceneNoRifle"
        case (true, false, false): "ForestCampSceneNoAxe"
        case (false, false, false): "ForestCampSceneNoWeapons"
        case (true, true, true): "ForestCampSceneFireOut"
        case (false, true, true): "ForestCampSceneFireOutNoRifle"
        case (true, false, true): "ForestCampSceneFireOutNoAxe"
        case (false, false, true): "ForestCampSceneFireOutNoWeapons"
        }
    }

    private var campsiteScene: some View {
        GeometryReader { geometry in
            ZStack {
                Image(campsiteArtworkName)
                    .resizable()
                    .id(campsiteArtworkName)
                    .scaledToFill()
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()

                LinearGradient(
                    colors: [
                        .black.opacity(0.04),
                        .clear,
                        .black.opacity(0.12)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // MARK: - Hotspot della scena

                ForEach(CampHotspot.allCases) { hotspot in
                    let isOpen = selectedHotspot == hotspot
                    // Il pannello deve potersi chiudere anche se il tutorial è già passato alla fase successiva.
                    let canTap = isOpen || tutorialAllows(hotspot)
                    Button {
                        guard objectBeingPlaced == nil else {
                            return
                        }

                        withAnimation(.easeInOut(duration: 0.2)) {
                            if isOpen {
                                closeHotspotWindow()
                                return
                            }
                            if hotspot == .supplies {
                                isSuppliesDepositExpanded = false
                                isCarriedSuppliesExpanded = false
                            }
                            if hotspot == .pot { potTab = .pot }
                            selectedHotspot = hotspot
                            if tutorialStep == 0 && hotspot == .wood { tutorialStep = 1 }
                            if tutorialStep == 3 && hotspot == .fire { tutorialStep = 4 }
                            if tutorialStep == 5 && hotspot == .rifle { tutorialStep = 6 }
                            if tutorialStep == 8 && hotspot == .pot { tutorialStep = 9 }
                            if tutorialStep == 11 && hotspot == .horse { tutorialStep = 12 }
                            if tutorialStep == 13 && hotspot == .supplies { tutorialStep = 14 }
                            if tutorialStep == 16 && hotspot == .tent { tutorialStep = 17 }
                            hotspotScrollRevision += 1
                            interactionMessage = nil
                        }
                    } label: {
                        Image(systemName: hotspot.symbol)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(parchmentLight)
                            .frame(width: 37, height: 37)
                            .background(
                                Circle()
                                    .fill(
                                        isOpen
                                            ? Color(red: 0.58, green: 0.32, blue: 0.12)
                                            : darkInk.opacity(0.88)
                                    )
                            )
                            .overlay {
                                Circle().stroke(gold, lineWidth: 1.5)
                                if isOpen {
                                    Circle()
                                        .stroke(.red, lineWidth: 2)
                                        .frame(width: 44, height: 44)
                                        .allowsHitTesting(false)
                                }
                            }
                            .shadow(
                                color: .black.opacity(0.55),
                                radius: 5,
                                y: 2
                            )
                            .frame(width: 48, height: 48)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canTap)
                    .allowsHitTesting(canTap && objectBeingPlaced == nil)
                    .opacity(canTap ? 1 : 0.35)
                    .accessibilityAddTraits(isOpen ? .isSelected : [])
                    .position(
                        x: geometry.size.width * hotspot.position.x,
                        y: geometry.size.height * hotspot.position.y
                    )
                    .accessibilityLabel(hotspot.title)
                    .zIndex(10)
                }

                // MARK: - Depositi sulla scena

                GroundDepositSceneOverlay(
                    inspectionPoints: campService?.inspectionPoints() ?? [],
                    isPlacementMode: objectBeingPlaced != nil,
                    onPositionSelected: { position in
                        completeGroundPlacement(at: position)
                    },
                    onDepositSelected: { point in
                        openGroundDeposit(point)
                    }
                )

                // MARK: - Ritratto in primo piano

                VStack {
                    Spacer()

                    HStack(alignment: .bottom) {
                        Button {
                            guard objectBeingPlaced == nil else {
                                return
                            }

                            withAnimation(
                                .spring(
                                    response: 0.35,
                                    dampingFraction: 0.85
                                )
                            ) {
                                showingStatusPanel = true
                            }
                        } label: {
                            HStack(spacing: 9) {
                                protagonistPortrait

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(
                                        "\(character.firstName) \(character.lastName)"
                                    )
                                    .font(
                                        .system(
                                            size: 11,
                                            weight: .bold,
                                            design: .serif
                                        )
                                    )
                                    .foregroundStyle(parchmentLight)
                                    .lineLimit(1)

                                    Text(currentCondition.rawValue)
                                        .font(.caption.bold())
                                        .foregroundStyle(gold)
                                    HStack(spacing: 7) {
                                        Label("\(Int(hydration))%", systemImage: "drop.fill")
                                            .accessibilityLabel("Idratazione \(Int(hydration))%")
                                        Label("\(Int(energy))%", systemImage: "bolt.fill")
                                            .accessibilityLabel("Energia \(Int(energy))%")
                                        Label("\(Int(fatigue))%", systemImage: "bed.double.fill")
                                            .accessibilityLabel("Fatica \(Int(fatigue))%")
                                    }
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(parchmentLight)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.75)
                                }

                                Image(systemName: "chevron.up.circle.fill")
                                    .font(.system(size: 15))
                                    .foregroundStyle(gold)
                            }
                            .padding(7)
                            .background(darkInk.opacity(0.92))
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                            .overlay {
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(gold, lineWidth: 1.3)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(tutorialStep != nil && tutorialStep != 22)
                        .overlay(alignment: .bottomLeading) {
                            Group {
                                if let characterThought, canDisplayCharacterThought, tutorialStep != 21 {
                                    characterThoughtBubble(characterThought.text)
                                        .padding(.bottom, 62)
                                        .transition(
                                            .scale(scale: 0.88, anchor: .bottomLeading).combined(with: .opacity))
                                }
                            }
                            .allowsHitTesting(false)
                        }

                        Spacer()

                        VStack(spacing: 3) {
                            CampClockLabel(date: currentDate, anchor: clockAnchor, rate: clockRate)
                                .foregroundStyle(parchmentLight)
                            Text(travel.locationID?.uppercased() ?? "LUNGO IL SENTIERO")
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: 105)
                            .font(
                                .system(
                                    size: 8,
                                    weight: .bold,
                                    design: .serif
                                )
                            )
                            .tracking(0.8)
                            .foregroundStyle(parchmentLight)
                        }
                            .padding(8)
                            .background(darkInk.opacity(0.85))
                            .overlay {
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(gold, lineWidth: 1)
                            }
                    }
                    .padding(9)
                    .background(
                        LinearGradient(
                            colors: [
                                .clear,
                                .black.opacity(0.9)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
                // Il ritratto e la nuvoletta devono restare sopra gli hotspot della scena.
                .zIndex(11)
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(gold, lineWidth: 1.5)
            }
        }
        .aspectRatio(2.0 / 3.0, contentMode: .fit)
    }

    // MARK: - Ritratto del personaggio

    private var isFemale: Bool {
        let value = character.gender.lowercased()

        return value.contains("female") || value.contains("donna")
    }

    private var portraitImage: String {
        if isFemale {
            return character.skinColor == "Chiara"
                ? "FemaleCharacterSkin1"
                : "FemaleCharacterSkin2"
        }

        switch character.skinColor {
        case "Chiara":
            return "MaleCharacterSkin1"
        case "Olivastra":
            return "MaleCharacterSkin3"
        case "Scura":
            return "MaleCharacterSkin4"
        default:
            return "MaleCharacterSkin2"
        }
    }

    private var eyeColor: Color {
        switch character.eyeColor {
        case "Marrone scuro":
            return Color(red: 0.25, green: 0.13, blue: 0.07)
        case "Marrone":
            return Color(red: 0.43, green: 0.25, blue: 0.11)
        case "Ambra":
            return Color(red: 0.68, green: 0.40, blue: 0.10)
        case "Azzurro":
            return Color(red: 0.22, green: 0.48, blue: 0.70)
        case "Verde":
            return Color(red: 0.34, green: 0.48, blue: 0.22)
        case "Grigio":
            return Color(red: 0.48, green: 0.52, blue: 0.54)
        default:
            return Color(red: 0.43, green: 0.25, blue: 0.11)
        }
    }

    private var hairColor: Color {
        switch character.hairColor {
        case "Nero":
            return Color(red: 0.10, green: 0.075, blue: 0.06)
        case "Castano scuro":
            return Color(red: 0.25, green: 0.14, blue: 0.075)
        case "Castano":
            return Color(red: 0.43, green: 0.25, blue: 0.13)
        case "Castano chiaro":
            return Color(red: 0.58, green: 0.37, blue: 0.20)
        case "Biondo scuro":
            return Color(red: 0.69, green: 0.52, blue: 0.30)
        default:
            return .clear
        }
    }

    private var protagonistPortrait: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    Color(red: 0.19, green: 0.13, blue: 0.08)
                )

            Image(portraitImage)
                .resizable()
                .scaledToFit()

            if isFemale {
                eyeOverlay(mask: "FemaleCharacterBase_EyeMask")
            } else {
                eyeOverlay(mask: "MaleCharacterBase_EyeMask")

                hairColor
                    .mask {
                        Image("MaleCharacterBase_HairMask")
                            .resizable()
                            .scaledToFit()
                    }
                    .blendMode(.color)
            }

            RoundedRectangle(cornerRadius: 4)
                .stroke(gold, lineWidth: 1.5)
        }
        .compositingGroup()
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    private func eyeOverlay(mask: String) -> some View {
        eyeColor
            .mask {
                Image(mask)
                    .resizable()
                    .scaledToFit()
            }
            .blendMode(.color)
    }

    // MARK: - Informazioni sulla scena

    private var sceneInformationPanel: some View {
        VStack(alignment: .leading, spacing: 11) {
            if let hotspot = selectedHotspot {
                HStack {
                    Label(
                        hotspot.title,
                        systemImage: hotspot.symbol
                    )
                    .font(
                        .system(
                            size: 14,
                            weight: .black,
                            design: .serif
                        )
                    )
                    .tracking(0.8)
                    .foregroundStyle(darkInk)

                    Spacer()

                    Button {
                        closeHotspotWindow()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 19))
                            .foregroundStyle(darkInk.opacity(0.7))
                    }
                }

                Rectangle()
                    .fill(gold)
                    .frame(height: 1)

                Text(hotspot.description)
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(darkInk)
                    .fixedSize(horizontal: false, vertical: true)

                Group {
                    switch hotspot {
                    case .wood:
                        woodInteractionSection
                    case .tent:
                        tentInteractionSection
                    case .fire:
                        fireInteractionSection
                    case .pot:
                        potInteractionSection
                    case .axe:
                        axeInteractionSection
                    case .rifle:
                        rifleInteractionSection
                    case .trail:
                        actionButton("SMANTELLA L'ACCAMPAMENTO E PARTI") {
                            persistCheckpoint(location: .dismantling, phaseIndex: 0, actionProgress: 0)
                            isCampDismantlingPresented = true
                            selectedHotspot = nil
                        }
                    case .horse:
                        horseInteractionSection
                    case .supplies:
                        suppliesInteractionSection
                    }
                }
                .allowsHitTesting(tutorialAllowsActions(for: hotspot))
            } else {
                HStack {
                    Label(
                        "LA RADURA DEL BOSCO",
                        systemImage: "trees.fill"
                    )
                    .font(
                        .system(
                            size: 14,
                            weight: .black,
                            design: .serif
                        )
                    )
                    .tracking(0.5)
                    .foregroundStyle(darkInk)

                    Spacer()

                    Text("AMBIENTE")
                        .font(
                            .system(
                                size: 8,
                                weight: .bold,
                                design: .serif
                            )
                        )
                        .tracking(1.2)
                        .foregroundStyle(darkInk.opacity(0.6))
                }

                Rectangle()
                    .fill(gold)
                    .frame(height: 1)

                Text(
                    "Il vento attraversa lentamente le chiome degli alberi. Il fuoco continua a crepitare al centro dell'accampamento. Il cavallo pascola tranquillamente poco distante dalla tenda."
                )
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(darkInk)
                .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "hand.tap.fill")
                        .foregroundStyle(gold)

                    Text(
                        "Osserva l'accampamento e seleziona un elemento della scena per esaminarlo."
                    )
                    .font(
                        .system(
                            size: 11,
                            weight: .medium,
                            design: .serif
                        )
                    )
                    .foregroundStyle(darkInk.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 3)
            }

            if objectBeingPlaced != nil {
                Button {
                    cancelGroundPlacement()
                } label: {
                    HStack {
                        Image(systemName: "xmark.circle.fill")
                        Text("ANNULLA POSIZIONAMENTO")
                    }
                    .font(
                        .system(
                            size: 10,
                            weight: .bold,
                            design: .serif
                        )
                    )
                    .foregroundStyle(parchmentLight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(darkInk)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }

        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.86, blue: 0.70),
                    Color(red: 0.83, green: 0.70, blue: 0.49)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(gold, lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.25), radius: 5, y: 3)
        .animation(
            .easeInOut(duration: 0.2),
            value: selectedHotspot
        )
        .animation(
            .easeInOut(duration: 0.2),
            value: objectBeingPlaced?.id
        )
    }

    private func closeHotspotWindow() {
        selectedHotspot = nil
        interactionMessage = nil
        hotspotReturnToTopRevision += 1
    }

    // MARK: - Cavallo e bisacce

    private var horseInteractionSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let campService {
                if let selectedSaddlebagID,
                    let bag = campService.object(withID: selectedSaddlebagID)
                {
                    HStack {
                        Text(bag.name.uppercased())
                            .font(.system(size: 11, weight: .black, design: .serif))
                            .foregroundStyle(darkInk)
                        Spacer()
                        Button("INDIETRO") { self.selectedSaddlebagID = nil }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                    }
                    ForEach(campService.containerContents(of: bag.id)) { item in
                        HStack {
                            Text(item.name)
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button("PRENDI") {
                                do {
                                    if try campService.storeRetrievedObjectInPersonContainerIfPossible(
                                        objectID: item.id)
                                    {
                                        interactionMessage =
                                            "\(item.name) trasferito nello zaino o nella bisaccia personale."
                                    } else {
                                        _ = try campService.retrieveFromContainer(objectID: item.id)
                                        interactionMessage = "\(item.name) preso in mano."
                                    }
                                    interactionRevision += 1
                                    saveCharacter()
                                } catch { errorMessage = error.localizedDescription }
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .disabled(tutorialStep == 12)
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.7))
                    }
                    Text("RIPONI DAL TUO INVENTARIO")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .foregroundStyle(darkInk.opacity(0.75))
                    ForEach(
                        campService.inventoryObjects().filter {
                            $0.id != bag.id && $0.category != .container && $0.location.parentObjectID != bag.id
                                && $0.customProperties["campObjectKey"] != "camp_horse"
                                && InventoryStorageSlots.canStore(
                                    $0,
                                    in: bag,
                                    compartment: bag.customProperties["storageClass"] == "horseSaddle"
                                        ? "tenda" : "unico"
                                )
                        }
                    ) { item in
                        HStack {
                            Text(item.name)
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button("RIPONI") {
                                do {
                                    try campService.storeInContainer(
                                        objectID: item.id,
                                        containerID: bag.id,
                                        compartment: "unico"
                                    )
                                    interactionRevision += 1
                                    saveCharacter()
                                } catch { errorMessage = error.localizedDescription }
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .disabled(tutorialStep == 12)
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.7))
                    }
                } else {
                    Text("Scegli un contenitore fissato alla sella.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                    ForEach(["left_saddlebag", "right_saddlebag", "horse_saddle"], id: \.self) { key in
                        if let bag = campService.object(withCampObjectKey: key) {
                            let count = campService.containerContents(of: bag.id).count
                            actionButton("\(bag.name.uppercased()) · \(count) OGGETTI") {
                                selectedSaddlebagID = bag.id
                            }
                        }
                    }
                    actionButton("STRIGLIA IL CAVALLO") { activeMinigame = .grooming }
                    let status = campService.horseStatus
                    Text("Cura \(Int(status.condition))% · Cibo \(Int(status.feed))% · Acqua \(Int(status.water))%")
                        .font(.system(size: 10, design: .serif))
                        .foregroundStyle(darkInk)
                }
            }
        }
        .id(interactionRevision)
    }

    // MARK: - Tenda e attrezzi

    private var tentInteractionSection: some View {
        VStack(spacing: 8) {
            actionButton("ENTRA NELLA TENDA") { showingTentInterior = true }
        }
    }

    private var axeInteractionSection: some View {
        VStack(spacing: 8) {
            if let campService,
                let axe = campService.object(withCampObjectKey: "camp_axe")
            {
                if axe.location.kind != .onGround {
                    actionButton("RIPONI L'ACCETTA") {
                        returnEquipmentToOrigin(axe)
                    }
                    if let log = campService.woodLogsInWoodHotspot().first {
                        actionButton("TAGLIA IL CIOCCO · OTTIENI 2 LEGNA") {
                            activeWoodLogID = log.id
                            activeMinigame = .campWoodcutting
                        }
                    } else {
                        Text("Deposita un ciocco nell'hotspot della legna per avviare il taglio.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    }
                    actionButton("ESCI PER RACCOGLIERE LEGNA") {
                        activeMinigame = .forestWoodcutting
                    }
                } else {
                    actionButton("PRENDI L'ACCETTA") { pickUpCampObject(axe) }
                }
            }
        }
    }

    private var rifleInteractionSection: some View {
        VStack(spacing: 8) {
            if let campService,
                let rifle = campService.object(withCampObjectKey: "camp_rifle")
            {
                if rifle.location.kind == .onGround {
                    actionButton("PRENDI IL FUCILE") { pickUpCampObject(rifle) }
                } else {
                    actionButton("RIPONI IL FUCILE") { returnEquipmentToOrigin(rifle) }
                    actionButton("VAI A CACCIA") {
                        startHuntingMinigame()
                    }
                }
            }
        }
    }

    // MARK: - Focolare e combustibile

    private var fireInteractionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("STATO: \(campfire?.state.statusDescription ?? "SPENTO")")
                .font(.system(size: 11, weight: .bold, design: .serif))
                .foregroundStyle(darkInk)

            if let campService, let campfire {
                let depositedObjects = campService.fireHotspotObjects()
                let depositedFuel = depositedObjects.filter {
                    $0.customProperties["campObjectKey"] == "chopped_firewood"
                }
                let depositedTinder = depositedObjects.filter {
                    $0.customProperties["campObjectKey"] == "dry_leaves"
                }
                let woodHotspotFuel = campService.choppedFirewoodInWoodHotspot()

                Text("DURATA RESIDUA: \(formattedFireDuration(campfire.state.remainingFuelSeconds))")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(darkInk)

                Text("MATERIALI NEL FOCOLARE")
                    .font(.system(size: 9, weight: .black, design: .serif))
                    .tracking(1)
                    .foregroundStyle(darkInk.opacity(0.75))

                if depositedObjects.isEmpty {
                    Text("Il focolare è vuoto.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                } else {
                    ForEach(depositedObjects) { item in
                        HStack(spacing: 8) {
                            Image(
                                systemName: item.customProperties["campObjectKey"] == "dry_leaves"
                                    ? "leaf.fill" : "tree.fill"
                            )
                            .foregroundStyle(gold)
                            Text(item.name)
                                .font(.system(size: 11, weight: .semibold, design: .serif))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button("RIPRENDI") {
                                pickUpCampObject(item)
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .foregroundStyle(parchmentLight)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 7)
                            .background(darkInk)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.65))
                    }
                }

                let carriedFireMaterials = campService.inventoryObjectsForFireHotspot()
                if !carriedFireMaterials.isEmpty {
                    Text("DEPOSITA DAL TUO INVENTARIO")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(darkInk.opacity(0.75))

                    ForEach(carriedFireMaterials) { item in
                        HStack(spacing: 8) {
                            Image(
                                systemName: item.customProperties["campObjectKey"] == "dry_leaves"
                                    ? "leaf.fill" : "tree.fill"
                            )
                            .foregroundStyle(gold)
                            Text(item.name)
                                .font(.system(size: 11, weight: .semibold, design: .serif))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button(
                                campfire.state.isBurning && item.customProperties["campObjectKey"] == "chopped_firewood"
                                    ? "ALIMENTA" : "DEPOSITA"
                            ) {
                                if campfire.state.isBurning
                                    && item.customProperties["campObjectKey"] == "chopped_firewood"
                                {
                                    feedCampfire(with: item)
                                } else {
                                    do {
                                        try campService.depositAtFireHotspot(objectID: item.id)
                                        interactionMessage = "\(item.name) depositato nel focolare."
                                        interactionRevision += 1
                                        errorMessage = nil
                                        saveCharacter()
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .foregroundStyle(parchmentLight)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 7)
                            .background(darkInk)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.65))
                    }
                }

                if campfire.state.isBurning {
                    if !woodHotspotFuel.isEmpty {
                        Text("ALIMENTA DALL'HOTSPOT DELLA LEGNA")
                            .font(.system(size: 9, weight: .black, design: .serif))
                            .tracking(1)
                            .foregroundStyle(darkInk.opacity(0.75))
                        ForEach(woodHotspotFuel) { item in
                            HStack {
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                Button("ALIMENTA") { feedCampfire(with: item) }
                                    .font(.system(size: 9, weight: .bold, design: .serif))
                                    .foregroundStyle(parchmentLight)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 7)
                                    .background(darkInk)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .padding(8)
                            .background(parchmentLight.opacity(0.65))
                        }
                    }

                    actionButton("SPEGNI IL FUOCO") {
                        do {
                            try campfire.extinguish()
                            interactionRevision += 1
                            interactionMessage = "Fuoco spento. La durata residua è stata conservata."
                            saveCharacter()
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                    Text("Il fuoco è acceso.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                } else if (campfire.state.remainingFuelSeconds > 0 || !depositedFuel.isEmpty),
                    let leaves = depositedTinder.first
                {
                    actionButton("ACCENDI IL FUOCO") {
                        activeMinigame = .fireIgnition(leaves)
                    }
                } else if campfire.state.remainingFuelSeconds > 0 {
                    Text("Il fuoco conserva brace: aggiungi foglie secche per riaccenderlo.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                } else {
                    Text("Per accendere il fuoco servono legna tagliata e foglie secche depositate qui.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                }
            }
        }
    }

    // MARK: - Pentola e ricettario

    private var potInteractionSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let campService, let campfire {
                let potContents = campService.potHotspotObjects()
                let availableIngredients = campService.inventoryObjectsForPot()
                let hasUtensil = campService.inventoryObjects().contains { object in
                    let key = object.customProperties["campObjectKey"]
                    let catalogID = object.customProperties["objectID"]
                    return key == "starter_hunting_knife" || key == "stick"
                        || catalogID == WorldObjectCatalogID.knife.rawValue
                        || catalogID == WorldObjectCatalogID.huntingKnife.rawValue
                }
                let rawMeats = availableIngredients.filter {
                    let key = $0.customProperties["campObjectKey"]
                    return key == "hunted_meat" || key == "raw_meat"
                }

                HStack {
                    Label(campfire.state.isBurning ? "Fuoco acceso" : "Fuoco spento", systemImage: "flame.fill")
                    Spacer()
                    Text("Cucinare · \(cookingLevel)/\(CampCookingRecipe.levels.upperBound)")
                }
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundStyle(darkInk)

                Picker("Cucina", selection: $potTab) {
                    Text("Pentola").tag(PotTab.pot)
                    Text("Ricettario").tag(PotTab.recipes)
                    Text("Arrosto").tag(PotTab.roast)
                }
                .pickerStyle(.segmented)
                .environment(\.colorScheme, .light)

                switch potTab {
                case .pot:
                    Text("NELLA PENTOLA")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(darkInk.opacity(0.75))

                    if potContents.isEmpty {
                        Text("La pentola è vuota.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        ForEach(potContents) { item in
                            let isWater = item.customProperties["waterMilliliters"] != nil
                            HStack(spacing: 8) {
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                if let water = item.customProperties["waterMilliliters"] {
                                    Text("\(Int(Double(water) ?? 0)) ml")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(darkInk.opacity(0.8))
                                } else {
                                    Text("1 porz.")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(darkInk.opacity(0.8))
                                }
                                if isWater && !campService.canCollectWaterInWaterskin {
                                    Text(campService.equippedWaterskin == nil ? "Equipaggia l’otre" : "Otre pieno")
                                        .font(.system(size: 10, weight: .bold, design: .serif))
                                        .foregroundStyle(darkInk)
                                } else {
                                    Button {
                                        do {
                                            if let amount = try campService.retrieveFromPot(objectID: item.id) {
                                                interactionMessage = "Hai travasato \(Int(amount)) ml nell’otre."
                                            } else {
                                                interactionMessage = "Hai ripreso \(item.name)."
                                            }
                                            interactionRevision += 1
                                            errorMessage = nil
                                            saveCharacter()
                                        } catch {
                                            errorMessage = error.localizedDescription
                                        }
                                    } label: {
                                        Text(isWater ? "NELL’OTRE" : "RIPRENDI")
                                            .font(.system(size: 9, weight: .bold, design: .serif))
                                            .foregroundStyle(parchmentLight)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 7)
                                            .background(darkInk, in: RoundedRectangle(cornerRadius: 4))
                                            .frame(minHeight: 44)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 6)
                            .background(parchmentLight.opacity(0.65))
                        }
                    }

                    Text("AGGIUNGI ACQUA E INGREDIENTI")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(darkInk.opacity(0.75))

                    if campService.equippedWaterskin == nil {
                        Text("Per raccogliere acqua devi avere l'otre equipaggiato.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        Text("Acqua nell'otre: \(Int(campService.waterskinWaterMilliliters)) / 1000 ml")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    }

                    actionButton("RACCOGLI 1 L D'ACQUA DAL TORRENTE") {
                        guard campService.equippedWaterskin != nil else {
                            errorMessage = "Per raccogliere acqua devi avere l'otre equipaggiato."
                            return
                        }
                        guard campService.canCollectWaterInWaterskin else {
                            errorMessage = "L'otre è già pieno: contiene già un litro d'acqua."
                            return
                        }
                        activeMinigame = .waterCollection
                        errorMessage = nil
                    }
                    .disabled(!campService.canCollectWaterInWaterskin)
                    .opacity(campService.canCollectWaterInWaterskin ? 1 : 0.45)

                    if availableIngredients.isEmpty {
                        Text("Non hai acqua o alimenti disponibili nell'inventario.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        ForEach(availableIngredients) { item in
                            HStack(spacing: 8) {
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                if let water = item.customProperties["waterMilliliters"] {
                                    Text("\(Int(Double(water) ?? 0)) ml")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(darkInk.opacity(0.8))
                                } else {
                                    Text("1 porz.")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(darkInk.opacity(0.8))
                                }
                                Button("AGGIUNGI") {
                                    do {
                                        try campService.depositInPot(objectID: item.id)
                                        interactionRevision += 1
                                        interactionMessage = "\(item.name) aggiunto alla pentola."
                                        errorMessage = nil
                                        saveCharacter()
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                                .font(.system(size: 8, weight: .bold, design: .serif))
                                .foregroundStyle(parchmentLight)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 7)
                                .background(darkInk)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .padding(.horizontal, 6)
                            .background(parchmentLight.opacity(0.65))
                        }
                    }
                case .recipes:
                    CampRecipeBook(
                        contents: potContents,
                        cookingLevel: cookingLevel,
                        burning: campfire.state.isBurning,
                        ink: darkInk,
                        paper: parchmentLight,
                        selection: $selectedRecipeID,
                        readyIDs: Set(
                            CampCookingRecipe.all.filter {
                                campService.canCook($0, from: potContents, cookingLevel: cookingLevel)
                            }.map(\.id)),
                        cook: { cookingChallenge = .pot($0) }
                    )
                    .disabled(tutorialStep != nil && tutorialStep != 10)
                case .roast:
                    Text("ARROSTISCI LA CARNE")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(darkInk.opacity(0.75))
                    Text(
                        hasUtensil
                            ? "Serve il fuoco acceso e un bastoncino o un coltello per infilzare la carne."
                            : "Per infilzare la carne serve un bastoncino o un coltello da caccia."
                    )
                    .font(.system(size: 10, design: .serif))
                    .foregroundStyle(darkInk)

                    if rawMeats.isEmpty {
                        Text("Non hai carne cruda da arrostire.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        ForEach(rawMeats) { meat in
                            HStack {
                                Text(meat.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                actionButton("ARROSTISCI") {
                                    cookingChallenge = .roast(meat)
                                }
                                .disabled(!campfire.state.isBurning || !hasUtensil)
                                .opacity(!campfire.state.isBurning || !hasUtensil ? 0.45 : 1)
                            }
                            .padding(8)
                            .background(parchmentLight.opacity(0.65))
                        }
                    }
                }
            }
        }
    }

    // MARK: - Consumo e gestione degli oggetti

    private func eatFood(_ object: WorldObject) {
        guard let campService, let simulation else { return }
        do {
            let nutrition = try campService.consumeProvision(objectID: object.id, for: .food)
            simulation.eat(calories: nutrition.calories)
            refreshDisplay()
            completeInventoryAction("Hai mangiato: \(object.name).")
        } catch {
            failInventoryAction(error)
        }
    }

    private func storeInventoryObject(_ object: WorldObject, in container: WorldObject, compartment: String) {
        guard let campService else { return }
        do {
            try campService.storeInContainer(objectID: object.id, containerID: container.id, compartment: compartment)
            let compartmentTitle = InventoryStorageSlots.title(for: compartment, in: container)
            completeInventoryAction("\(object.name) riposto in \(container.name) · \(compartmentTitle).")
        } catch {
            failInventoryAction(error)
        }
    }

    private func retrieveInventoryObject(_ object: WorldObject) {
        guard let campService else { return }
        do {
            let hand = try campService.retrieveFromContainer(objectID: object.id)
            let handTitle = hand == .left ? "sinistra" : "destra"
            completeInventoryAction("\(object.name) recuperato nella mano \(handTitle).")
        } catch {
            failInventoryAction(error)
        }
    }

    private func moveInventoryObjectToBody(_ object: WorldObject, slot: String) {
        guard let campService else { return }
        do {
            try campService.moveToBodySlot(objectID: object.id, slot: slot)
            let updatedObject = campService.object(withID: object.id) ?? object

            if updatedObject.location.kind == .insideContainer,
                let containerID = updatedObject.location.parentObjectID,
                let container = campService.object(withID: containerID)
            {
                let compartment = updatedObject.customProperties["storageCompartment"]
                let destination =
                    compartment.map {
                        "\(container.name) · \(InventoryStorageSlots.title(for: $0, in: container))"
                    } ?? container.name
                completeInventoryAction("\(object.name) riposto in \(destination).")
            } else {
                let destination = bodyPositionTitle(updatedObject.location.bodyPosition ?? slot)
                completeInventoryAction("\(object.name) equipaggiato: \(destination).")
            }
        } catch {
            failInventoryAction(error)
        }
    }

    private func moveInventoryObjectToHand(_ object: WorldObject, hand: WorldObjectHand) {
        guard let campService else { return }
        do {
            try campService.moveObjectToHand(objectID: object.id, hand: hand)
            let handTitle = hand == .left ? "sinistra" : "destra"
            completeInventoryAction("\(object.name) spostato nella mano \(handTitle).")
        } catch {
            failInventoryAction(error)
        }
    }

    private func removeInventoryClothing(_ object: WorldObject, into container: WorldObject) {
        guard let campService else { return }
        do {
            try campService.removeClothingFromBody(objectID: object.id, into: container.id)
            completeInventoryAction("\(object.name) tolto e riposto in \(container.name).")
        } catch {
            failInventoryAction(error)
        }
    }

    private func bodyPositionTitle(_ position: String) -> String {
        switch position {
        case "head": "in testa"
        case "neck": "al collo"
        case "torso": "sul torso"
        case "waist": "in vita"
        case "leftHand": "sulla mano sinistra"
        case "rightHand": "sulla mano destra"
        case "leftFoot": "sul piede sinistro"
        case "rightFoot": "sul piede destro"
        case "shoulderSling": "sulla tracolla"
        default: "nello slot \(position)"
        }
    }

    private func drawInventoryWeapon(_ object: WorldObject) {
        guard let campService else { return }
        do {
            _ = try campService.drawWeaponFromShoulder(objectID: object.id)
            completeInventoryAction("\(object.name) impugnato.")
        } catch {
            failInventoryAction(error)
        }
    }

    private func scheduleInteractionMessageDismissal(for message: String?) {
        interactionMessageDismissalTask?.cancel()
        interactionMessageDismissalTask = nil

        guard let message else { return }

        interactionMessageDismissalTask = Task { @MainActor in
            do {
                try await Task.sleep(for: .seconds(3))
            } catch {
                return
            }

            guard interactionMessage == message else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                interactionMessage = nil
            }
            interactionMessageDismissalTask = nil
        }
    }

    private func completeInventoryAction(_ message: String) {
        interactionMessage = message
        if tutorialStep == 19 { tutorialStep = 20 }
        errorMessage = nil
        interactionRevision += 1
        saveCharacter()
    }

    private func failInventoryAction(_ error: Error) {
        interactionMessageDismissalTask?.cancel()
        interactionMessageDismissalTask = nil
        interactionMessage = nil
        errorMessage = error.localizedDescription
        showingCharacterSheet = false
        showingInventorySheet = false
    }

    private func drinkWater(_ object: WorldObject) {
        guard let campService, let simulation else { return }
        do {
            let nutrition = try campService.consumeProvision(
                objectID: object.id,
                for: .water
            )
            simulation.drink(milliliters: nutrition.waterMilliliters)
            refreshDisplay()
            completeInventoryAction("Hai bevuto \(Int(nutrition.waterMilliliters)) ml d'acqua dall'otre.")
        } catch {
            failInventoryAction(error)
        }
    }

    // MARK: - Cottura e arrosto

    private func cookPotRecipe(_ recipe: CampCookingRecipe) {
        guard let campService, let campfire else { return }
        do {
            try campService.cookInPot(recipeID: recipe.id, campfire: campfire, cookingLevel: cookingLevel)
            if tutorialStep == 10 { tutorialStep = 11 }
            interactionMessage = "\(recipe.name) è pronto e riposto nello zaino."
            interactionRevision += 1
            errorMessage = nil
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func roastMeat(_ meat: WorldObject) {
        guard let campService, let campfire, campfire.state.isBurning else {
            errorMessage = "Il fuoco si è spento. Riaccendilo per arrostire la carne."
            return
        }
        let hasUtensil = campService.inventoryObjects().contains { object in
            let key = object.customProperties["campObjectKey"]
            let catalogID = object.customProperties["objectID"]
            return key == "starter_hunting_knife" || key == "stick" || catalogID == WorldObjectCatalogID.knife.rawValue
                || catalogID == WorldObjectCatalogID.huntingKnife.rawValue
        }
        guard hasUtensil else {
            errorMessage = "Serve un bastoncino o un coltello per arrostire la carne."
            return
        }
        do {
            try campService.cookProvision(objectID: meat.id)
            interactionMessage = "La carne è stata arrostita sul fuoco."
            interactionRevision += 1
            errorMessage = nil
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func returnEquipmentToOrigin(_ object: WorldObject) {
        guard let campService else { return }
        do {
            guard try campService.dropAtOriginalWoodPosition(objectID: object.id) else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            if tutorialStep == 15 && object.customProperties["campObjectKey"] == "camp_axe" { tutorialStep = 16 }
            completeInventoryAction("\(object.name) riposto al suo posto.")
        } catch { errorMessage = error.localizedDescription }
    }

    // MARK: - Deposito delle provviste

    private var suppliesInteractionSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let campService {
                let storedItems = campService.objects(in: .supplies).filter {
                    $0.category == .food || $0.category == .drink
                }
                let carriedItems = campService.inventoryObjects().filter {
                    $0.category == .food || $0.category == .drink
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isSuppliesDepositExpanded.toggle()
                    }
                } label: {
                    suppliesSectionHeader("NEL DEPOSITO", isExpanded: isSuppliesDepositExpanded)
                }
                .buttonStyle(.plain)

                if isSuppliesDepositExpanded {
                    if storedItems.isEmpty {
                        Text("Le provviste sono vuote.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        ForEach(storedItems) { item in
                            HStack(spacing: 8) {
                                Image(systemName: "shippingbox.fill")
                                    .foregroundStyle(gold)
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer(minLength: 4)
                                Button("PRENDI") { retrieveSupplyObject(item) }
                                    .font(.system(size: 9, weight: .bold, design: .serif))
                                    .buttonStyle(.bordered)
                            }
                            .padding(7)
                            .background(parchmentLight.opacity(0.55))
                        }
                    }
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isCarriedSuppliesExpanded.toggle()
                    }
                } label: {
                    suppliesSectionHeader("OGGETTI TRASPORTATI", isExpanded: isCarriedSuppliesExpanded)
                }
                .buttonStyle(.plain)
                .padding(.top, 3)

                if isCarriedSuppliesExpanded {
                    if carriedItems.isEmpty {
                        Text("Non hai oggetti da depositare.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    } else {
                        ForEach(carriedItems) { item in
                            HStack(spacing: 8) {
                                Image(systemName: "shippingbox")
                                    .foregroundStyle(gold)
                                Text(item.name)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer(minLength: 4)
                                Button("DEPOSITA") { depositSupplyObject(item) }
                                    .font(.system(size: 9, weight: .bold, design: .serif))
                                    .buttonStyle(.bordered)
                            }
                            .padding(7)
                            .background(parchmentLight.opacity(0.55))
                        }
                    }
                }
            }
        }
        .id(interactionRevision)
    }

    private func suppliesSectionHeader(_ title: String, isExpanded: Bool) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 9, weight: .black, design: .serif))
                .tracking(1.1)
            Spacer()
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .font(.system(size: 10, weight: .bold))
        }
        .foregroundStyle(darkInk.opacity(0.75))
        .contentShape(Rectangle())
    }

    private func depositSupplyObject(_ object: WorldObject) {
        guard let campService else { return }
        do {
            try campService.depositInSupplies(objectID: object.id)
            if tutorialStep == 14 { tutorialStep = 15 }
            interactionMessage = "\(object.name) depositato nelle provviste."
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            interactionMessage = error.localizedDescription
        }
    }

    private func retrieveSupplyObject(_ object: WorldObject) {
        guard let campService else { return }
        do {
            _ = try campService.storeGroundObjectInFirstEquippedContainer(objectID: object.id)
            interactionMessage = "\(object.name) riposto nello zaino."
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            pickUpCampObject(object)
        }
    }

    // MARK: - Cassa della tenda

    private func storeInTentChest(_ object: WorldObject, chest: WorldObject) {
        guard let campService else { return }
        do {
            try campService.storeInContainer(
                objectID: object.id,
                containerID: chest.id,
                compartment: "unico"
            )
            if tutorialStep == 18 {
                tutorialStep = 19
                showingTentChest = false
            }
            interactionMessage = "\(object.name) riposto nel baule della tenda."
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func retrieveFromTentChest(_ object: WorldObject) {
        guard let campService else { return }
        do {
            if try campService.storeRetrievedObjectInPersonContainerIfPossible(objectID: object.id) {
                interactionMessage = "\(object.name) trasferito nello zaino o nella bisaccia personale."
            } else {
                _ = try campService.retrieveFromContainer(objectID: object.id)
                interactionMessage = "\(object.name) preso in mano dal baule."
            }
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Interazione con la legna

    private var woodInteractionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("OGGETTI DISPONIBILI")
                .font(
                    .system(
                        size: 9,
                        weight: .black,
                        design: .serif
                    )
                )
                .tracking(1.3)
                .foregroundStyle(darkInk.opacity(0.7))

            if let campService {
                let objects = campService.objects(in: .wood).filter { object in
                    object.customProperties["inspectionPointID"] == nil
                }

                if objects.isEmpty {
                    Text(
                        "Non rimane legna da raccogliere in questo punto."
                    )
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(darkInk)
                } else {
                    ForEach(objects) { object in
                        HStack(spacing: 10) {
                            Image(systemName: "leaf.fill")
                                .foregroundStyle(gold)
                                .frame(width: 24)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(object.name)
                                    .font(
                                        .system(
                                            size: 12,
                                            weight: .bold,
                                            design: .serif
                                        )
                                    )
                                    .foregroundStyle(darkInk)

                                Text("Materiale · A terra")
                                    .font(
                                        .system(
                                            size: 9,
                                            design: .serif
                                        )
                                    )
                                    .foregroundStyle(darkInk.opacity(0.65))
                            }

                            Spacer()

                            Button {
                                pickUpCampObject(object)
                            } label: {
                                Text("RACCOGLI")
                                    .font(
                                        .system(
                                            size: 9,
                                            weight: .bold,
                                            design: .serif
                                        )
                                    )
                                    .tracking(0.5)
                                    .foregroundStyle(parchmentLight)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(darkInk)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(9)
                        .background(parchmentLight.opacity(0.65))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }

                let carriedLogs = campService.inventoryObjects().filter {
                    $0.customProperties["campObjectKey"] == "wood_log"
                }
                Text("CIOCHI NEL TUO INVENTARIO")
                    .font(.system(size: 9, weight: .black, design: .serif))
                    .tracking(1.1)
                    .foregroundStyle(darkInk.opacity(0.7))

                if carriedLogs.isEmpty {
                    Text("Non hai ciocchi nello zaino o in mano da depositare.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                } else {
                    ForEach(carriedLogs) { log in
                        HStack(spacing: 8) {
                            Image(systemName: "tree.fill")
                                .foregroundStyle(gold)
                            Text(log.name)
                                .font(.system(size: 11, weight: .semibold, design: .serif))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button("DEPOSITA") {
                                do {
                                    try campService.depositWoodLogInWoodHotspot(objectID: log.id)
                                    interactionMessage = "Ciocco depositato nella catasta."
                                    interactionRevision += 1
                                    errorMessage = nil
                                    saveCharacter()
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .foregroundStyle(parchmentLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(darkInk)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                        .padding(9)
                        .background(parchmentLight.opacity(0.65))
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }

            } else {
                Text("Il sistema di interazione non è disponibile.")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(darkInk)
            }
        }
        .id(interactionRevision)
    }

    // MARK: - Oggetti in mano

    private func heldObjectsSection(
        _ service: CampWorldInteractionService,
        allowsDrop: Bool = true
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Rectangle()
                .fill(gold.opacity(0.6))
                .frame(height: 1)

            HStack {
                Text("OGGETTI IN MANO")
                    .font(
                        .system(
                            size: 9,
                            weight: .black,
                            design: .serif
                        )
                    )
                    .tracking(1.2)
                    .foregroundStyle(darkInk.opacity(0.7))

                Spacer()

                Text("Mani libere: \(service.availableHands.count)")
                    .font(
                        .system(
                            size: 9,
                            weight: .semibold,
                            design: .serif
                        )
                    )
                    .foregroundStyle(darkInk.opacity(0.7))
            }

            let heldObjects = service.heldObjects()

            if heldObjects.isEmpty {
                Text("Non stai trasportando oggetti.")
                    .font(.system(size: 11, design: .serif))
                    .foregroundStyle(darkInk.opacity(0.8))
            } else {
                ForEach(heldObjects) { object in
                    HStack {
                        Image(systemName: "hand.raised.fill")
                            .foregroundStyle(gold)

                        Text(object.name)
                            .font(
                                .system(
                                    size: 11,
                                    weight: .semibold,
                                    design: .serif
                                )
                            )
                            .foregroundStyle(darkInk)

                        Spacer()

                        if allowsDrop {
                            Button {
                                dropCampObject(object)
                            } label: {
                                Text("LASCIA")
                                    .font(.system(size: 9, weight: .bold, design: .serif))
                                    .foregroundStyle(parchmentLight)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(darkInk)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        } else if object.customProperties["campObjectKey"] == "wood_log" {
                            Button {
                                do {
                                    try service.depositWoodLogInWoodHotspot(objectID: object.id)
                                    interactionMessage = "Ciocco depositato nella catasta."
                                    interactionRevision += 1
                                    saveCharacter()
                                } catch { errorMessage = error.localizedDescription }
                            } label: {
                                Text("DEPOSITA")
                                    .font(.system(size: 9, weight: .bold, design: .serif))
                                    .foregroundStyle(parchmentLight)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .background(darkInk)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(8)
                    .background(parchmentLight.opacity(0.65))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
        }
    }

    // MARK: - Raccolta di un oggetto

    private func pickUpCampObject(_ object: WorldObject) {
        guard let campService else {
            return
        }

        do {
            // Aggiornamento della posizione logica interna.
            // La scena illustrata rimane statica.
            if let objectPosition = object.location.worldPosition {
                campService.characterController.move(to: objectPosition)
            }

            if try campService.storeGroundObjectInPersonContainerIfPossible(objectID: object.id) {
                if tutorialStep == 6 && object.customProperties["campObjectKey"] == "camp_rifle" { tutorialStep = 7 }
                interactionMessage = "\(object.name) riposto direttamente nello zaino."
                errorMessage = nil
                interactionRevision += 1
                saveCharacter()
                return
            }

            let hand = try campService.pickUp(objectID: object.id)
            if tutorialStep == 6 && object.customProperties["campObjectKey"] == "camp_rifle" { tutorialStep = 7 }
            interactionMessage =
                "\(object.name) raccolto. Lo tieni nella mano \(hand == .right ? "destra" : "sinistra")."

            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            interactionMessage = error.localizedDescription
        }
    }

    // MARK: - Apertura di un deposito a terra

    private func openGroundDeposit(_ point: WorldInspectionPoint) {
        guard objectBeingPlaced == nil else {
            return
        }

        selectedHotspot = nil
        interactionMessage = nil
        selectedGroundDeposit = point
    }

    // MARK: - Raccolta da un deposito a terra

    private func pickUpGroundDepositObject(_ object: WorldObject) {
        guard let campService else {
            return
        }

        guard let depositID = selectedGroundDeposit?.id else {
            return
        }

        do {
            // La raccolta dal deposito è un'interazione esplicita.
            // Aggiorniamo solo la posizione logica interna.
            if let objectPosition = object.location.worldPosition {
                campService.characterController.move(to: objectPosition)
            }

            if try campService.storeGroundObjectInPersonContainerIfPossible(objectID: object.id) {
                interactionMessage = "\(object.name) riposto direttamente nello zaino."
                errorMessage = nil
                interactionRevision += 1
                let remainingObjects = campService.objects(in: depositID)
                if remainingObjects.isEmpty { selectedGroundDeposit = nil }
                saveCharacter()
                return
            }

            let hand = try campService.pickUp(objectID: object.id)
            interactionMessage =
                "\(object.name) raccolto dal deposito. Lo tieni nella mano \(hand == .right ? "destra" : "sinistra")."

            errorMessage = nil
            interactionRevision += 1

            let remainingObjects = campService.objects(in: depositID)

            if remainingObjects.isEmpty {
                selectedGroundDeposit = nil
            }

            saveCharacter()
        } catch {
            interactionMessage = error.localizedDescription
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Avvio del posizionamento

    private func dropCampObject(_ object: WorldObject) {

        guard let campService else {
            return
        }

        guard objectBeingPlaced == nil else {
            return
        }

        // Il pulsante LASCIA della catasta prova prima
        // a ripristinare la posizione originaria della legna.
        do {

            let returnedToOrigin = try campService.dropAtOriginalWoodPosition(
                objectID: object.id
            )

            if returnedToOrigin {

                interactionMessage =
                    "\(object.name) riposto nella posizione originaria."

                errorMessage = nil
                interactionRevision += 1

                saveCharacter()

                return
            }

        } catch {

            interactionMessage = error.localizedDescription
            errorMessage = nil

            return
        }

        // Se l'oggetto non ha una posizione originaria registrata,
        // si procede con il posizionamento manuale.
        beginManualGroundPlacement(object)
    }

    private func beginManualGroundPlacement(_ object: WorldObject) {

        guard objectBeingPlaced == nil else {
            return
        }

        objectBeingPlaced = object
        selectedHotspot = nil
        selectedGroundDeposit = nil

        interactionMessage =
            "Tocca il punto della scena in cui vuoi lasciare \(object.name)."

        errorMessage = nil
    }

    // MARK: - Conferma del posizionamento

    private func completeGroundPlacement(
        at scenePosition: WorldScenePosition
    ) {
        guard let object = objectBeingPlaced,
            let campService
        else {
            return
        }

        let worldPosition = WorldPosition(
            x: scenePosition.x,
            y: 0,
            z: scenePosition.y,
            regionID: "forest_camp"
        )

        do {
            try campService.drop(
                objectID: object.id,
                at: worldPosition,
                scenePosition: scenePosition
            )

            objectBeingPlaced = nil
            selectedGroundDeposit = nil

            interactionMessage =
                "\(object.name) lasciato a terra nel punto scelto."

            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            interactionMessage = error.localizedDescription
        }
    }

    // MARK: - Annullamento del posizionamento

    private func cancelGroundPlacement() {
        objectBeingPlaced = nil
        interactionMessage = "Posizionamento annullato."
        errorMessage = nil
    }

    // MARK: - Pannello di stato del personaggio

    private var statusOverlay: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        showingStatusPanel = false
                    }
                }

            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(parchmentLight)
                        .frame(width: 46, height: 46)
                        .background(darkInk, in: RoundedRectangle(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 3) {
                        Text("IL PROTAGONISTA")
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(darkInk.opacity(0.62))

                        Text("\(character.firstName) \(character.lastName)")
                            .font(.system(size: 20, weight: .black, design: .serif))
                            .foregroundStyle(darkInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(character.country.uppercased())
                            .font(.system(size: 9, weight: .semibold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(darkInk.opacity(0.62))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    Button {
                        withAnimation {
                            showingStatusPanel = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(darkInk.opacity(0.72))
                            .frame(width: 34, height: 34)
                            .background(darkInk.opacity(0.09), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chiudi pannello del protagonista")
                }
                .padding(12)
                .background(parchmentLight.opacity(0.56), in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(gold.opacity(0.48), lineWidth: 1)
                }

                Rectangle()
                    .fill(gold)
                    .frame(height: 1)

                ScrollView {
                    VStack(spacing: 15) {
                        worldStatusSection
                        physiologyStatusSection

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 13)
                    .padding(.bottom, 8)
                }
                .scrollIndicators(.hidden)

                Button {
                    showingStatusPanel = false
                    showingCharacterSheet = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "person.text.rectangle")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(parchmentLight)
                            .frame(width: 44, height: 44)
                            .background(darkInk, in: RoundedRectangle(cornerRadius: 10))

                        VStack(alignment: .leading, spacing: 3) {
                            Text("SCHEDA DEL PERSONAGGIO")
                                .font(.system(size: 12, weight: .black, design: .serif))
                                .tracking(0.7)
                                .foregroundStyle(darkInk)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)

                            Text("Attributi, abilità e diario")
                                .font(.system(size: 10, design: .serif))
                                .foregroundStyle(darkInk.opacity(0.68))
                        }

                        Spacer(minLength: 4)

                        Image(systemName: "arrow.right")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(darkInk)
                    }
                    .padding(11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(parchmentLight.opacity(0.78), in: RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(gold, lineWidth: 1.2)
                    }
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep != nil && tutorialStep != 23)
                .accessibilityLabel("Apri la scheda completa del personaggio")
            }
            .padding(18)
            .frame(maxWidth: 480)
            .frame(maxHeight: 700)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.96, green: 0.90, blue: 0.77),
                        Color(red: 0.87, green: 0.76, blue: 0.57)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(gold, lineWidth: 1.5)
                    .padding(3)
            }
            .shadow(color: .black.opacity(0.52), radius: 24, y: 10)
            .padding(16)
        }
    }

    // MARK: - Stato del mondo

    private var worldStatusSection: some View {
        statusSection(title: "IL MONDO") {
            VStack(spacing: 9) {
                informationRow(
                    "DATA",
                    value: currentDate.formatted(
                        date: .long,
                        time: .omitted
                    )
                )

                informationRow(
                    "ORA",
                    value: CampClockLabel.timeString(currentDate)
                )

                if let weather = currentWeather {
                    informationRow(
                        "METEO",
                        value: weather.condition.rawValue
                    )

                    informationRow(
                        "TEMPERATURA",
                        value: String(
                            format: "%.1f °C",
                            weather.temperatureCelsius
                        )
                    )

                    informationRow(
                        "UMIDITÀ",
                        value: "\(Int(weather.humidityPercentage))%"
                    )

                    informationRow(
                        "VENTO",
                        value: String(
                            format: "%.1f km/h",
                            weather.windSpeedKilometersPerHour
                        )
                    )
                }
            }
        }
    }
    // MARK: - Fisiologia

    private var physiologyStatusSection: some View {
        statusSection(title: "CONDIZIONI FISICHE") {
            VStack(spacing: 11) {
                physiologyCircularRow(title: "IDRATAZIONE", value: hydration, icon: "drop.fill")
                physiologyCircularRow(title: "ENERGIA", value: energy, icon: "bolt.fill")
                physiologyCircularRow(title: "FATICA", value: fatigue, icon: "bed.double.fill", inverse: true)
                physiologyCircularRow(
                    title: "LIVELLO DI FAME",
                    value: 100 - energy,
                    icon: "fork.knife",
                    inverse: true,
                    valueDescription: hungerDescription
                )
                Text("La fame aumenta quando diminuisce l'energia.")
                    .font(.system(size: 10, design: .serif))
                    .foregroundStyle(darkInk.opacity(0.7))
                    .frame(maxWidth: .infinity, alignment: .leading)
                physiologyCircularRow(
                    title: "PULIZIA DEL CORPO", value: bodyCleanliness, icon: "sparkles", inverse: true)

                informationRow(
                    "TEMPERATURA CORPOREA",
                    value: String(format: "%.1f °C", bodyTemperature)
                )

                informationRow("CONDIZIONE", value: currentCondition.rawValue)

                HStack(spacing: 10) {
                    intakeMetric(
                        title: "CALORIE ASSUNTE",
                        value: character.physiologyState.caloriesConsumed,
                        unit: "kcal",
                        icon: "flame.fill"
                    )

                    intakeMetric(
                        title: "ACQUA ASSUNTA",
                        value: character.physiologyState.waterConsumedMilliliters,
                        unit: "ml",
                        icon: "drop.fill"
                    )
                }
            }
        }
    }

    private func intakeMetric(
        title: String,
        value: Double,
        unit: String,
        icon: String
    ) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(gold)

            Text(String(format: "%.0f", value))
                .font(.system(size: 18, weight: .black, design: .serif))
                .foregroundStyle(darkInk)

            Text(unit)
                .font(.system(size: 9, weight: .bold, design: .serif))
                .foregroundStyle(gold)

            Text(title)
                .font(.system(size: 8, weight: .bold, design: .serif))
                .tracking(0.5)
                .foregroundStyle(darkInk.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(parchmentLight.opacity(0.55), in: RoundedRectangle(cornerRadius: 9))
        .overlay {
            RoundedRectangle(cornerRadius: 9)
                .stroke(gold.opacity(0.35), lineWidth: 1)
        }
    }

    // MARK: - Attività e tempo

    private var activityAndTimeSection: some View {
        statusSection(title: "ATTIVITÀ E TEMPO") {
            VStack(spacing: 11) {
                Picker(
                    "Attività",
                    selection: $selectedActivity
                ) {
                    Text("Riposo")
                        .tag(CharacterActivityLevel.resting)

                    Text("Leggera")
                        .tag(CharacterActivityLevel.light)

                    Text("Moderata")
                        .tag(CharacterActivityLevel.moderate)

                    Text("Intensa")
                        .tag(CharacterActivityLevel.intense)

                    Text("Estrema")
                        .tag(CharacterActivityLevel.extreme)
                }
                .tint(darkInk)

                actionButton("AVANZA DI 1 ORA") {
                    advanceTime(hours: 1)
                }

                actionButton("AVANZA DI 4 ORE") {
                    advanceTime(hours: 4)
                }

                actionButton("AVANZA DI 12 ORE") {
                    advanceTime(hours: 12)
                }
            }
        }
    }

    // MARK: - Avvio della sessione

    private func startSession() {
        guard simulation == nil else {
            refreshDisplay()
            return
        }

        do {
            var components = DateComponents()
            components.year = 1827
            components.month = 1
            components.day = 1
            components.hour = 8

            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone =
                TimeZone(secondsFromGMT: 0) ?? .current

            let startingDate =
                calendar.date(from: components) ?? Date()

            let worldCoordinator = try WorldSimulationCoordinator(
                startingDate: startingDate
            )

            let playerController =
                PlayerCharacterSimulationController(
                    world: worldCoordinator,
                    character: character
                )

            let interactionService =
                try CampWorldInteractionService(
                    world: worldCoordinator,
                    characterID: character.id
                )

            world = worldCoordinator
            simulation = playerController
            campService = interactionService
            campfire = try CampfireSimulation(characterID: character.id)

            refreshDisplay()
        } catch {
            errorMessage =
                "Impossibile inizializzare il mondo: \(error.localizedDescription)"
        }
    }

    // MARK: - Avanzamento del tempo

    // Usa un orologio monotono per evitare che una modifica all’ora del dispositivo alteri il consumo.
    @MainActor
    private func runCampfireCountdown(_ fire: CampfireSimulation) async {
        let clock = ContinuousClock()
        var lastTick = clock.now
        while !Task.isCancelled && fire.state.isBurning {
            do {
                try await clock.sleep(until: lastTick.advanced(by: .seconds(1)))
            } catch {
                return
            }

            guard !Task.isCancelled, fire.state.isBurning else { return }
            // Recupera i secondi persi senza accumulare il ritardo di ogni aggiornamento.
            let elapsed = lastTick.duration(to: clock.now).components.seconds
            guard elapsed > 0 else { continue }
            lastTick = lastTick.advanced(by: .seconds(elapsed))
            do {
                try fire.advance(seconds: Double(elapsed))
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func advanceTime(
        hours: Double,
        recovery: CharacterRecoveryMode = .none
    ) {
        guard let simulation else {
            errorMessage =
                "La sessione di gioco non è inizializzata."
            return
        }

        do {
            simulation.setActivity(
                recovery == .none ? selectedActivity : .resting
            )

            guard try simulation.advanceHours(hours, recovery: recovery) != nil else {
                errorMessage =
                    "Impossibile far avanzare il tempo."
                return
            }

            try campService?.advanceHorse(hours: hours)
            bodyCleanliness = max(0, bodyCleanliness - hours * 0.5)
            try campfire?.advance(seconds: hours * 3_600)
            interactionRevision += 1

            character = simulation.currentCharacter()
            try PlayerCharacterStore.save(character)
            try world?.saveWorld()
            persistCheckpoint()

            errorMessage = nil
            refreshDisplay()
            if tutorialStep == 24 { tutorialStep = 25 }
        } catch {
            errorMessage =
                "Errore durante la simulazione: \(error.localizedDescription)"
        }
    }

    // MARK: - Visualizzazione

    private func refreshDisplay() {
        guard let world, let simulation else {
            return
        }

        currentDate = world.currentDate
        currentWeather = world.currentWeather
        character = simulation.currentCharacter()

        hydration = character.physiologyState.hydration
        energy = character.physiologyState.energy
        fatigue = character.physiologyState.fatigue

        bodyTemperature =
            character.physiologyState.bodyTemperatureCelsius

        currentCondition =
            character.physiologyState.condition
    }

    // MARK: - Salvataggio

    private func restoreSavedLocation() {
        switch savedLocation {
        case .camp:
            break
        case .idle:
            isIdleScenePresented = true
        case .dismantling:
            isCampDismantlingPresented = true
        case .settingUp:
            isIdleScenePresented = true
        }
    }

    private var trailStatus: TrailStatus {
        let weather = currentWeather.map { "\($0.condition.italianName) · \(Int($0.temperatureCelsius)) °C" } ?? "—"
        return TrailStatus(
            time: currentDate.formatted(Date.FormatStyle(timeZone: .gmt).day().month(.abbreviated)) + " · " + CampClockLabel.timeString(currentDate), weather: weather,
            sky: currentWeather?.condition ?? .clear, night: world?.timeSimulation.clock.isNight ?? false,
            hydration: Int(hydration), energy: Int(energy), fatigue: Int(fatigue),
            water: Int(campService?.waterskinWaterMilliliters ?? 0),
            horse: campService?.horseStatus ?? (0, 0, 0)
        )
    }

    private func performTravelAction(_ action: TravelAction) throws -> String {
        guard savedLocation == .idle, let simulation, let campService, let world else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        let message: String
        switch action {
        case .pause(let point):
            let previous = travel
            try travel.pause(at: point)
            do {
                try writeCheckpoint()
            } catch {
                travel = previous
                throw error
            }
            return "In sosta"
        case .plan(let id):
            travel.plan(id)
            message = id == nil ? "Itinerario annullato." : "Itinerario pronto. Parti quando vuoi."
        case .drink:
            guard let water = campService.waterskinWaterObject else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            let portion = try campService.consumeProvision(objectID: water.id, for: .water)
            simulation.drink(milliliters: portion.waterMilliliters)
            message = "Hai bevuto \(Int(portion.waterMilliliters)) ml dall’otre."
        case .ride, .rest:
            let hours: Double
            let next: TravelState
            let recovery: CharacterRecoveryMode
            if case .ride(let chapter, let step) = action {
                guard let leg = travel.advancing(chapter: chapter, step: step) else { throw CampWorldInteractionError.objectNotAvailable }
                hours = Double(leg.minutes) / 60
                var updated = leg.state
                if let book = travel.journal, updated.journal?.chapter != chapter {
                    let linger: Bool
                    if case .choice(true) = step { linger = true } else { linger = false }
                    updated.appendPage(book.page(status: trailStatus, linger: linger),
                                       illustration: book.note(status: trailStatus).artwork)
                }
                next = updated
                recovery = .none
                message = next.locationID.map { "Hai raggiunto \($0)." } ?? "Tappa conclusa. Il diario conserva il tuo cammino."
            } else {
                hours = 1
                next = travel
                recovery = .resting
                message = "Hai riposato per un’ora."
            }
            if case .ride(_, .minute) = action {
                simulation.setActivity(.riding)
            } else {
                simulation.setActivity(recovery == .resting ? .resting : .light)
            }
            defer { simulation.setActivity(selectedActivity) }
            if hours > 0, try simulation.advanceHours(hours, recovery: recovery) == nil {
                throw CampWorldInteractionError.objectNotAvailable
            }
            travel = next
            bodyCleanliness = max(0, bodyCleanliness - hours * 0.5)
            try campService.advanceHorse(hours: hours)
        }
        refreshDisplay()
        try PlayerCharacterStore.save(character)
        try world.saveWorld()
        try writeCheckpoint()
        return message
    }

    private func persistCheckpoint(
        location: GameSessionLocation? = nil,
        phaseIndex: Int? = nil,
        actionProgress: Int? = nil
    ) {
        if let location {
            savedLocation = location
        }
        if let phaseIndex {
            savedPhaseIndex = phaseIndex
        }
        if let actionProgress {
            savedActionProgress = actionProgress
        }

        do {
            try writeCheckpoint()
        } catch {
            errorMessage = "Errore durante il salvataggio: \(error.localizedDescription)"
        }
    }

    private func writeCheckpoint() throws {
        try GameSaveManager.saveSessionCheckpoint(
            GameSessionCheckpoint(
                location: savedLocation,
                phaseIndex: savedPhaseIndex,
                actionProgress: savedActionProgress,
                bodyCleanliness: bodyCleanliness,
                selectedActivity: selectedActivity,
                tutorialStep: tutorialStep,
                travel: travel
            )
        )
    }

    private func saveCharacter() {
        guard let simulation else {
            return
        }

        do {
            character = simulation.currentCharacter()
            try PlayerCharacterStore.save(character)
            try world?.saveWorld()
            persistCheckpoint()
        } catch {
            errorMessage =
                "Errore durante il salvataggio: \(error.localizedDescription)"
        }
    }

    // MARK: - Componenti dell’interfaccia

    private func statusSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: title == "IL MONDO" ? "globe" : "heart.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(gold)

                Text(title)
                    .font(
                        .system(
                            size: 11,
                            weight: .black,
                            design: .serif
                        )
                    )
                    .tracking(1)
                    .foregroundStyle(darkInk)

                Spacer()
            }

            Rectangle()
                .fill(gold)
                .frame(height: 1)

            content()
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(parchmentLight.opacity(0.72), in: RoundedRectangle(cornerRadius: 11))
        .overlay {
            RoundedRectangle(cornerRadius: 11)
                .stroke(gold.opacity(0.48), lineWidth: 1)
        }
    }

    private func informationRow(
        _ title: String,
        value: String
    ) -> some View {
        HStack {
            Text(title)
                .font(
                    .system(
                        size: 9,
                        weight: .bold,
                        design: .serif
                    )
                )
                .foregroundStyle(darkInk.opacity(0.75))

            Spacer(minLength: 8)

            Text(value)
                .font(
                    .system(
                        size: 11,
                        weight: .semibold,
                        design: .serif
                    )
                )
                .foregroundStyle(darkInk)
                .multilineTextAlignment(.trailing)
        }
    }

    private var hungerDescription: String {
        let hunger = 100 - energy
        return switch hunger {
        case ..<1: "Nessuna fame"
        case ..<26: "Fame lieve"
        case ..<51: "Fame moderata"
        case ..<76: "Fame forte"
        default: "Fame estrema"
        }
    }

    private func physiologyCircularRow(
        title: String,
        value: Double,
        icon: String,
        inverse: Bool = false,
        valueDescription: String? = nil
    ) -> some View {
        let clampedValue = min(max(value, 0), 100)
        let tint =
            inverse
            ? gold
            : Color(red: 0.35, green: 0.48, blue: 0.28)

        return HStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(darkInk.opacity(0.12), lineWidth: 5)

                Circle()
                    .trim(from: 0, to: clampedValue / 100)
                    .stroke(tint, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(darkInk)
            }
            .frame(width: 42, height: 42)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(0.5)
                    .foregroundStyle(darkInk)

                Text(valueDescription ?? "\(Int(clampedValue))%")
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundStyle(darkInk.opacity(0.75))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(parchmentLight.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(valueDescription ?? "\(Int(clampedValue)) percent")")
    }

    // Il valore nil identifica una partita libera anche dopo il caricamento.
    private func dismissWelcome(startTutorial: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            tutorialStep = startTutorial ? 0 : nil
            isWelcomeMessagePresented = false
        }
        persistCheckpoint()
    }

    private var welcomeMessageOverlay: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 17) {
                    Image(systemName: "signpost.right.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(gold)

                    Text("BENVENUTO A FRONTIERA")
                        .font(.system(size: 22, weight: .black, design: .serif))
                        .tracking(1.4)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(darkInk)

                    Rectangle()
                        .fill(gold)
                        .frame(height: 1)

                    Text(
                        "Vuoi una guida per i primi passi? Il tutorial ti mostrerà come usare le risorse dell’accampamento, gestire l’inventario e prenderti cura del personaggio. A ogni passaggio saranno disponibili solo le azioni necessarie.\n\nSe preferisci esplorare in autonomia, puoi saltare il tutorial e iniziare subito a giocare."
                    )
                    .font(.system(size: 15, design: .serif))
                    .lineSpacing(5)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(darkInk)
                    .fixedSize(horizontal: false, vertical: true)

                    actionButton("INIZIA IL TUTORIAL") {
                        dismissWelcome(startTutorial: true)
                    }
                    .padding(.top, 4)

                    actionButton("SALTA IL TUTORIAL") {
                        dismissWelcome(startTutorial: false)
                    }
                }
                .padding(22)
                .frame(maxWidth: 430)
                .background(
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.86, blue: 0.70),
                            Color(red: 0.83, green: 0.70, blue: 0.49)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(gold, lineWidth: 2)
                }
                .shadow(color: .black.opacity(0.45), radius: 16, y: 7)
                .padding(22)
            }
            .scrollIndicators(.hidden)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    @MainActor
    private func runCharacterThoughts() async {
        var nextThoughtDelay = Double.random(in: 4...7)

        while !Task.isCancelled {
            do {
                try await Task.sleep(for: .seconds(nextThoughtDelay))
            } catch {
                return
            }

            guard !Task.isCancelled else { return }
            guard canShowCharacterThought else {
                nextThoughtDelay = 5
                continue
            }

            let thought = thoughtEngine.nextThought(for: characterThoughtContext)
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                characterThought = thought
            }

            do {
                try await Task.sleep(for: .seconds(7))
            } catch {
                return
            }

            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                if characterThought?.id == thought.id {
                    characterThought = nil
                }
            }
            nextThoughtDelay = Double.random(in: 22...38)
        }
    }

    private var canShowCharacterThought: Bool {
        scenePhase == .active && !isWelcomeMessagePresented && (tutorialStep.map { $0 > 21 } ?? true)
            && !showingStatusPanel && !showingCharacterSheet && !showingInventorySheet && !showingTentInterior
            && !showingTentChest && selectedGroundDeposit == nil && activeMinigame == nil && !isCampDismantlingPresented
            && !isIdleScenePresented
    }

    private var canDisplayCharacterThought: Bool {
        !isWelcomeMessagePresented && (tutorialStep.map { $0 >= 21 } ?? true)
    }

    private var characterThoughtContext: CharacterThoughtContext {
        CharacterThoughtContext(
            hydration: hydration,
            energy: energy,
            fatigue: fatigue,
            bodyTemperature: bodyTemperature,
            bodyCleanliness: bodyCleanliness,
            activity: selectedActivity,
            weather: currentWeather?.condition ?? .clear,
            outdoorTemperature: currentWeather?.temperatureCelsius ?? 20,
            isNight: world?.timeSimulation.clock.isNight ?? false,
            isInsideTent: showingTentInterior,
            isCampfireBurning: campfire?.state.isBurning ?? false,
            selectedHotspot: selectedHotspot?.rawValue
        )
    }

    private func characterThoughtBubble(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 9) {
                Image(systemName: "quote.opening")
                    .font(.system(size: 14, weight: .black))
                    .foregroundStyle(parchmentLight)
                    .frame(width: 30, height: 30)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.55, green: 0.31, blue: 0.14),
                                Color(red: 0.34, green: 0.19, blue: 0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Circle()
                    )

                VStack(alignment: .leading, spacing: 1) {
                    Text("PENSIERO")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1.5)
                        .foregroundStyle(Color(red: 0.48, green: 0.29, blue: 0.15))
                    Text("Una voce interiore")
                        .font(.system(size: 10, weight: .medium, design: .serif))
                        .foregroundStyle(darkInk.opacity(0.62))
                }
                Spacer(minLength: 0)
            }

            Rectangle()
                .fill(gold.opacity(0.55))
                .frame(height: 1)
                .padding(.vertical, 9)

            Text(text)
                .font(.system(size: 13, weight: .medium, design: .serif))
                .lineSpacing(3)
                .foregroundStyle(darkInk)
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
        .padding(14)
        .frame(maxWidth: 255, alignment: .leading)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.99, green: 0.96, blue: 0.87).opacity(0.78),
                    Color(red: 0.90, green: 0.81, blue: 0.63).opacity(0.78)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 15, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(gold, lineWidth: 1.4)
                .padding(1)
        }
        .overlay(alignment: .bottomLeading) {
            HStack(spacing: 3) {
                Circle()
                    .fill(Color(red: 0.99, green: 0.96, blue: 0.87))
                    .frame(width: 10, height: 10)
                    .overlay(Circle().stroke(gold, lineWidth: 1))
                Circle()
                    .fill(Color(red: 0.99, green: 0.96, blue: 0.87))
                    .frame(width: 6, height: 6)
                    .overlay(Circle().stroke(gold.opacity(0.8), lineWidth: 0.8))
            }
            .offset(x: 12, y: 10)
        }
        .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Pensiero del protagonista: \(text)")
    }

    private func beginTentRest(_ action: TentRestAction) {
        guard action != .sleep || fatigue >= 70 else {
            pendingTentRestAction = nil
            return
        }

        activeTentRestAction = action
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(5))
            advanceTime(hours: action.hours, recovery: action.recoveryMode)
            activeTentRestAction = nil
        }
    }

    private var tentInventoryOverlay: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.opacity(0.65)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { showingInventorySheet = false }

                NavigationStack {
                    ScrollView {
                        CharacterInventoryView(
                            campService: campService,
                            canDepositInSupplies: true,
                            tentCharacter: character,
                            onRequestGroundPlacement: { object in
                                showingInventorySheet = false
                                beginManualGroundPlacement(object)
                            },
                            onRequestSuppliesDeposit: depositSupplyObject,
                            onEat: eatFood,
                            onDrink: drinkWater,
                            onStoreInContainer: storeInventoryObject,
                            onRetrieveFromContainer: retrieveInventoryObject,
                            onMoveToBodySlot: moveInventoryObjectToBody,
                            onMoveToHand: moveInventoryObjectToHand,
                            onRemoveClothing: removeInventoryClothing,
                            onDrawWeapon: drawInventoryWeapon,
                            onReturnToOriginalPosition: returnEquipmentToOrigin
                        )
                        .padding()
                    }
                    .background(parchment.ignoresSafeArea())
                    .navigationTitle("Inventario")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Chiudi") { showingInventorySheet = false }
                        }
                    }
                }
                .frame(maxWidth: 650, maxHeight: geometry.size.height * 0.9)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: .black.opacity(0.4), radius: 16, y: 7)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
    }

    private var tentInteriorOverlay: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                Image("TentInteriorScene")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                VStack(spacing: 11) {
                    Text("DENTRO LA TENDA")
                        .font(.system(size: 19, weight: .black, design: .serif))
                        .tracking(2)
                        .foregroundStyle(parchmentLight)
                    actionButton("DORMI · 8 ORE") {
                        pendingTentRestAction = .sleep
                    }
                    .disabled(fatigue < 70)
                    .opacity(fatigue < 70 ? 0.45 : 1)
                    if fatigue < 70 {
                        Text("Il personaggio non è abbastanza affaticato per dormire otto ore.")
                            .font(.system(size: 10, design: .serif))
                            .foregroundStyle(parchmentLight.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                    actionButton("RIPOSA · 1 ORA") {
                        pendingTentRestAction = .rest
                    }
                    actionButton("ESCI DALLA TENDA") { showingTentInterior = false }
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 30)
                .background(.black.opacity(0.72))
                Button {
                    showingTentChest = true
                } label: {
                    Image(systemName: "backpack.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(parchmentLight)
                        .frame(width: 37, height: 37)
                        .background(darkInk.opacity(0.88), in: Circle())
                        .overlay(Circle().stroke(gold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep == 19)
                .opacity(tutorialStep == 19 ? 0.35 : 1)
                .position(
                    x: geometry.size.width * 0.25,
                    y: geometry.size.height * 0.69
                )
                .accessibilityLabel("Apri il baule della tenda")

                Button {
                    showingInventorySheet = true
                } label: {
                    Image(systemName: "backpack.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(parchmentLight)
                        .frame(width: 37, height: 37)
                        .background(darkInk.opacity(0.88), in: Circle())
                        .overlay(Circle().stroke(gold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep != nil && tutorialStep != 19)
                .position(
                    x: geometry.size.width * 0.70,
                    y: geometry.size.height * 0.73
                )
                .accessibilityLabel("Apri l'inventario dallo zaino nella tenda")
            }
            .ignoresSafeArea()
        }
    }

    // La ricompensa viene assegnata una sola volta, dopo l’ultimo colpo valido.
    private func completeWoodActivity(_ mode: WoodcuttingGame.Mode) throws -> Bool {
        guard let campService, let axe = campService.object(withCampObjectKey: "camp_axe"),
            axe.location.kind != .onGround
        else { throw CampWorldInteractionError.objectNotAvailable }

        switch mode {
        case .forest:
            _ = try campService.grantWoodcuttingReward()
            if tutorialStep == 1 { tutorialStep = 2 }
            interactionMessage = "Un ciocco e le foglie secche sono nella catasta."
        case .camp:
            guard let logID = activeWoodLogID else { throw CampWorldInteractionError.objectNotAvailable }
            _ = try campService.completeWoodcuttingMinigame(logID: logID, using: axe.id)
            if tutorialStep == 2 { tutorialStep = 3 }
            activeWoodLogID = campService.woodLogsInWoodHotspot().first?.id
            interactionMessage = "Hai ottenuto 2 unità di legna tagliata."
        }

        interactionRevision += 1
        errorMessage = nil
        saveCharacter()
        return mode == .camp && activeWoodLogID != nil && tutorialStep == nil
    }

    private func startHuntingMinigame() {
        activeMinigame = .hunting
    }

    private func finishHuntingMinigame(quantity: Int) throws {
        if quantity > 0 {
            guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
            _ = try campService.grantHuntingReward(quantity: quantity)
            if tutorialStep == 7 { tutorialStep = 8 }
            interactionMessage = "Hai riposto nella bisaccia \(quantity) unità di selvaggina."
            interactionRevision += 1
            saveCharacter()
        } else {
            interactionMessage = "Sei rientrato al campo."
        }
        activeMinigame = nil
    }

    private func formattedFireDuration(_ seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded(.up)))
        let hours = totalSeconds / 3_600
        let minutes = (totalSeconds % 3_600) / 60
        let remainingSeconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, remainingSeconds)
    }

    private func feedCampfire(with fuel: WorldObject) {
        guard let campfire, let campService else { return }
        do {
            try campService.addFuelToCampfire(objectID: fuel.id, campfire: campfire)
            interactionMessage = "Hai alimentato il fuoco con legna tagliata."
            interactionRevision += 1
            errorMessage = nil
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func igniteCampfire(using tinder: WorldObject) -> Bool {
        guard let campfire, let campService else { return false }
        let fuelIDs = campService.fireHotspotObjects()
            .filter { $0.customProperties["campObjectKey"] == "chopped_firewood" }
            .map(\.id)
        guard campfire.state.remainingFuelSeconds > 0 || !fuelIDs.isEmpty else {
            errorMessage = "Deposita la legna tagliata nel focolare prima di accenderlo."
            return false
        }
        do {
            try campService.igniteCampfire(
                using: tinder.id,
                fuelIDs: fuelIDs,
                campfire: campfire
            )
            interactionMessage = "Il fuoco è acceso. Legna ed esca sono state consumate."
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }


    private func actionButton(
        _ title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(
                    .system(
                        size: 10,
                        weight: .bold,
                        design: .serif
                    )
                )
                .tracking(1)
                .foregroundStyle(parchmentLight)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(darkInk)
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(gold, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .disabled(!tutorialAllowsAction(title))
        .opacity(tutorialAllowsAction(title) ? 1 : 0.45)
    }

}

private struct CampMinigameScreen: View {
    let portrait: String
    let route: CampMinigameRoute
    let onClose: () -> Void
    let onCompleteFireIgnition: (WorldObject) -> Void
    let onCompleteWaterCollection: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var waterFillProgress = 0.0
    @State private var isHoldingWaterButton = false
    @State private var waterFillTask: Task<Void, Never>?
    @State private var lastWaterHapticStep = 0

    @MainActor
    private func startWaterCollection() {
        guard waterFillTask == nil, waterFillProgress < 1 else { return }
        isHoldingWaterButton = true
        HapticManager.shared.waterCollectionStarted(settings: settings)

        waterFillTask = Task {
            while waterFillProgress < 1 {
                do {
                    try await Task.sleep(for: .milliseconds(100))
                } catch {
                    return
                }

                guard !Task.isCancelled, isHoldingWaterButton else {
                    waterFillTask = nil
                    return
                }

                waterFillProgress = min(1, waterFillProgress + 0.035)
                let step = Int(waterFillProgress * 10)
                if step > lastWaterHapticStep {
                    lastWaterHapticStep = step
                    HapticManager.shared.waterCollectionProgress(settings: settings)
                }
            }

            HapticManager.shared.waterCollectionCompleted(settings: settings)
            waterFillTask = nil
            isHoldingWaterButton = false
            onCompleteWaterCollection()
        }
    }

    @MainActor
    private func stopWaterCollection() {
        isHoldingWaterButton = false
        waterFillTask?.cancel()
        waterFillTask = nil
    }

    var body: some View {
        if case .fireIgnition(let tinder) = route {
            IgnitionGameView(portrait: portrait, cancel: onClose) { onCompleteFireIgnition(tinder) }
        } else {
            waterScreen
        }
    }

    private var waterScreen: some View {
        ZStack {
            Color(red: 0.10, green: 0.08, blue: 0.06).ignoresSafeArea()
            VStack(spacing: 20) {
                Text(route.title)
                    .font(.system(size: 24, weight: .bold, design: .serif))
                    .foregroundStyle(Color(red: 0.90, green: 0.78, blue: 0.55))
                if case .waterCollection = route {
                    Image("WaterCollectionScene")
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 340)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(red: 0.72, green: 0.56, blue: 0.32), lineWidth: 1.5)
                        }

                    Text("Immergi l'otre nel torrente e tieni premuto per riempirlo.")
                        .font(.system(size: 13, design: .serif))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.9))

                    ProgressView(value: waterFillProgress)
                        .tint(.blue)
                        .scaleEffect(x: 1, y: 1.8, anchor: .center)
                        .padding(.horizontal, 4)
                        .overlay(alignment: .trailing) {
                            Text("\(Int(waterFillProgress * 100))%")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                                .padding(.trailing, 8)
                        }

                    Text(
                        isHoldingWaterButton
                            ? "L'otre si sta riempiendo…"
                            : "Tieni premuto il pulsante finché la barra blu è piena."
                    )
                    .font(.system(size: 12, design: .serif))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.8))

                    Text(waterFillProgress >= 1 ? "OTRE RIEMPITO" : "TIENI PREMUTO")
                        .font(.system(size: 15, weight: .black, design: .serif))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Color.blue.opacity(isHoldingWaterButton ? 0.9 : 0.68), in: RoundedRectangle(cornerRadius: 8)
                        )
                        .onLongPressGesture(
                            minimumDuration: 0,
                            maximumDistance: 60,
                            pressing: { isPressing in
                                if isPressing {
                                    startWaterCollection()
                                } else {
                                    stopWaterCollection()
                                }
                            },
                            perform: {}
                        )
                        .accessibilityLabel("Tieni premuto per riempire l'otre")
                        .accessibilityHint("La barra blu avanza finché tieni premuto.")

                }
                Button("CHIUDI") {
                    stopWaterCollection()
                    onClose()
                }
                .foregroundStyle(.white.opacity(0.8))
            }
            .padding(22)
        }
        .onDisappear {
            stopWaterCollection()
        }
    }
}

private extension Duration {
    var timeInterval: Double {
        Double(components.seconds) + Double(components.attoseconds) / 1e18
    }
}

private struct CampClockLabel: View {
    let date: Date
    let anchor: ContinuousClock.Instant
    let rate: Double

    static func timeString(_ date: Date) -> String {
        let seconds = (Int(floor(date.timeIntervalSince1970)) % 86400 + 86400) % 86400
        return String(format: "%02d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60)
    }

    var body: some View {
        // Interpola tra gli aggiornamenti della simulazione senza salvare a ogni fotogramma.
        TimelineView(.animation(minimumInterval: 1 / max(1, rate), paused: rate == 0)) { _ in
            let elapsed = anchor.duration(to: .now).timeInterval
            Text(Self.timeString(date.addingTimeInterval(elapsed * rate)))
                .font(.system(.caption, design: .monospaced).bold())
                .fixedSize()
        }
    }
}

struct SessionActivityOverlay: View {
    let artworkName: String
    let activityTitle: String
    let detail: String
    private let darkInk = Color(red: 0.19, green: 0.12, blue: 0.07)
    private let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    private let gold = Color(red: 0.66, green: 0.45, blue: 0.21)

    var body: some View {
        GeometryReader { geometry in
            let cardHeight = min(geometry.size.height * 0.84, 760)
            let cardWidth = min(geometry.size.width - 32, min(cardHeight * 0.67, 460))

            ZStack {
                Color.black.opacity(0.82)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    Image(artworkName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: cardWidth, height: cardHeight * 0.76)
                        .clipped()

                    VStack(spacing: 12) {
                        Text(activityTitle)
                            .font(.system(size: 16, weight: .black, design: .serif))
                            .tracking(1.2)
                            .foregroundStyle(darkInk)
                            .multilineTextAlignment(.center)

                        ProgressView()
                            .tint(gold)
                            .scaleEffect(1.15)

                        Text(detail)
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk.opacity(0.72))
                            .multilineTextAlignment(.center)
                    }
                    .frame(width: cardWidth, height: cardHeight * 0.24)
                    .background(parchmentLight)
                }
                .frame(width: cardWidth, height: cardHeight)
                .clipShape(RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .stroke(gold, lineWidth: 1.5)
                }
                .shadow(color: .black.opacity(0.5), radius: 18, y: 8)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(activityTitle)
    }
}
