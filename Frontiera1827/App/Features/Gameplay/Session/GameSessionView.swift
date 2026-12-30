import SwiftUI

private struct TravelNeedsRestError: LocalizedError {
    let reason: String

    var errorDescription: String? { "Prima di proseguire devi fare una sosta. \(reason)" }
}

private enum CampMinigameRoute: Identifiable {
    case campWoodcutting
    case forestWoodcutting
    case hunting(Int)
    case riflePractice(Int, guided: Bool)
    case fireIgnition(WorldObject)
    case grooming
    case waterCollection

    var id: String {
        switch self {
        case .campWoodcutting: "camp-woodcutting"
        case .forestWoodcutting: "forest-woodcutting"
        case .riflePractice: "rifle-practice"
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
        case .riflePractice: "ADDESTRAMENTO AL TIRO"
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

    func artworkName(isFemale: Bool) -> String {
        let baseName: String
        switch self {
        case .sleep: baseName = "TentSleepArtwork"
        case .rest: baseName = "TentRestArtwork"
        }
        return isFemale ? "\(baseName)Female" : baseName
    }

    func activityTitle(isFemale: Bool) -> String {
        switch self {
        case .sleep: isFemale ? "LA PROTAGONISTA DORME" : "IL PROTAGONISTA DORME"
        case .rest: isFemale ? "LA PROTAGONISTA SI RIPOSA" : "IL PROTAGONISTA SI RIPOSA"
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
            return "Qui puoi depositare i ciocchi e raccogliere la legna tagliata."
        case .trail:
            return "Un sentiero attraversa la vegetazione e si inoltra nella foresta."
        case .rifle:
            return "Usa il fucile per allenarti al bersaglio o andare a caccia."
        case .axe:
            return
                "Usa l’accetta per raccogliere legna nel bosco o spaccare un ciocco della catasta."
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
    let guided: Bool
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
                .disabled(guided)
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
    @State private var tentActionsOpen = false
    @State private var showingTentInterior = false
    @State private var pendingTentRestAction: TentRestAction?
    @State private var activeTentRestAction: TentRestAction?
    @State private var showingTentChest = false
    @State private var opensInventoryAtChest = false
    @State private var showingHorseMemories = false
    @State private var restActionAfterMemories: TentRestAction?
    @State private var isIdleScenePresented = false
    @State private var isCampDismantlingPresented = false
    @State private var showsIdleSceneArtwork = false
    @State private var travel = TravelState()
    @State private var ranchProgress = RanchProgress.initial
    @State private var savedLocation: GameSessionLocation = .camp
    @State private var savedPhaseIndex = 0
    @State private var savedActionProgress = 0
    @State private var selectedSaddlebagID: UUID?
    @State private var isWelcomeMessagePresented: Bool
    @State private var showingQuestLesson = false
    @State private var reviewedQuestJournal = false
    @State private var isMessengerPresented = false
    @State private var isDepartureSequencePresented = false
    @State private var departureSequenceCompleted: Bool
    @State private var tutorialStep: TutorialStep? = nil
    @State private var automaticTutorial = false
    @State private var automaticDeparture = false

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
    @State private var panelContentHeight: CGFloat = 0

    private var cookingLevel: Int {
        character.abilities[CharacterAbility.cucinare.rawValue, default: 0]
    }
    @State private var showingClearingDetails = false
    @State private var selectedGroundDeposit: WorldInspectionPoint?

    @State private var objectBeingPlaced: WorldObject?

    @State private var currentDate = Date()
    @State private var clockAnchor = ContinuousClock.now
    @State private var isJourneyAdvancing = false

    private var clockRate: Double {
        guard scenePhase == .active, !isJourneyAdvancing,
            let clock = world?.timeSimulation.clock else { return 0 }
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
        checkpoint: GameSessionCheckpoint = .initial,
        showsWelcomeMessage: Bool = false,
        onExit: @escaping () -> Void
    ) {
        self.initialCharacter = character
        self.onExit = onExit
        _isWelcomeMessagePresented = State(initialValue: showsWelcomeMessage)
        _departureSequenceCompleted = State(initialValue: checkpoint.departureSequenceCompleted == true)
        _tutorialStep = State(initialValue: showsWelcomeMessage ? nil : checkpoint.tutorialStep.flatMap { TutorialStep.restore($0) })
        _character = State(initialValue: character)
        var route = checkpoint.travel ?? TravelState()
        route.restoreRoute()
        if checkpoint.departureSequenceCompleted == true {
            route.unlockOpeningQuestDestinations()
        }
        _travel = State(initialValue: route)
        _ranchProgress = State(initialValue: checkpoint.ranchProgress ?? .initial)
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

                guidedCamp(size: geometry.size)

                characterOverlays

                if showingTentInterior {
                    tentInteriorOverlay
                        .zIndex(15)
                }

                if let activeTentRestAction {
                    SessionActivityOverlay(
                        artworkName: activeTentRestAction.artworkName(isFemale: isFemale),
                        activityTitle: activeTentRestAction.activityTitle(isFemale: isFemale),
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
                    tentChestPanel(chest: chest, campService: campService)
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

                if automaticTutorial, !isIdleScenePresented, let step = tutorialStep {
                    ZStack {
                        Color.black.opacity(0.7).ignoresSafeArea()
                        VStack(spacing: 16) {
                            Text("Tutorial automatico").font(.headline)
                            Text(tutorialLesson(step).title).font(.title2.bold())
                            ProgressView(value: Double(step.number), total: Double(TutorialStep.count))
                                .tint(darkInk)
                            Button("Passa al manuale") { stopAutomaticTutorial() }
                                .buttonStyle(.bordered)
                        }
                        .fontDesign(.serif)
                        .foregroundStyle(darkInk)
                        .padding(24)
                        .frame(maxWidth: 400)
                        .background(parchmentLight, in: RoundedRectangle(cornerRadius: 16))
                        .padding()
                    }
                    .zIndex(60)
                    .task { await runAutomaticTutorial() }
                }

                if isWelcomeMessagePresented {
                    welcomeMessageOverlay
                        .transition(.opacity.combined(with: .scale(scale: 0.96)))
                        .zIndex(30)
                }

                if tutorialStep == .thoughts {
                    tutorialThoughtsOverlay(maxHeight: geometry.size.height)
                }

                interactionMessageOverlay
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .preferredColorScheme(.dark)
        .onAppear {
            AudioManager.shared.beginGameplay(settings: settings)
            showTutorialThoughtExampleIfNeeded()
            startSession()
            restoreSavedLocation()
            restoreTutorialProgress()
            if let tutorialStep, tutorialStep.insideTent {
                showingTentInterior = true
                tentActionsOpen = tutorialStep == .exit || tutorialStep == .wake
            }
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase != .active else { return }
            saveCharacter()
        }
        .onChange(of: interactionRevision) { _, _ in
            if tutorialStep == .fire, let selectedHotspot, !tutorialAllows(selectedHotspot) {
                closeHotspotWindow()
            }
        }
        .onChange(of: selectedHotspot) { _, _ in
            panelContentHeight = 0
        }
        .onChange(of: interactionMessage) { _, message in
            scheduleInteractionMessageDismissal(for: message)
        }
        .onChange(of: showingInventorySheet) { _, isShowing in
            handleInventorySheetChange(isShowing)
        }
        .onChange(of: tutorialStep) { _, step in
            handleTutorialStepChange(step)
        }
        .onChange(of: showingTentInterior) { _, isShowing in
            if tutorialStep == .tent && isShowing { tutorialStep = .chest }
            if tutorialStep == .exit && !isShowing { tutorialStep = .thoughts }
            if tutorialStep == .wake && !isShowing { tutorialStep = .pack }
        }
        .onChange(of: showingStatusPanel) { _, isShowing in
            if tutorialStep == .status && isShowing { tutorialStep = .sheet }
        }
        .onChange(of: showingCharacterSheet) { _, isShowing in
            if tutorialStep == .sheet && isShowing { tutorialStep = .rest }
        }
        .onChange(of: isIdleScenePresented) { _, isPresented in
            if tutorialStep == .pack && isPresented { tutorialStep = .map }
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
                HorseGroomingView(
                    portrait: portraitImage,
                    status: horseCareStatus,
                    feedOptions: horseFeedOptions,
                    waterOptions: horseWaterOptions,
                    carriedItems: carriedHorseItems,
                    saddlebags: horseSaddlebags,
                    saddlebagContents: horseSaddlebagContents,
                    apply: performHorseCareAction,
                    onCoatCareCompleted: { if tutorialStep == .groom { tutorialStep = .deposit } },
                    storeInSaddlebag: storeInHorseSaddlebag,
                    retrieveFromSaddlebag: retrieveFromHorseSaddlebag,
                    close: { activeMinigame = nil }
                )
            } else if case .riflePractice(let rounds, let guided) = route {
                RiflePracticeView(portrait: protagonistPortrait, rounds: rounds, guided: guided, fire: fireRifle) {
                    activeMinigame = nil
                }
            } else if case .hunting(let rounds) = route {
                HuntingGameView(
                    portrait: portraitImage, initialRounds: rounds, tutorial: tutorialStep != nil,
                    onDepart: recordHunt, onFire: fireRifle, onReturn: finishHuntingMinigame
                )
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
                            if tutorialStep == .fire { tutorialStep = .rifle }
                            interactionRevision += 1
                            saveCharacter()
                        }
                        activeMinigame = nil
                    },
                    onCompleteWaterCollection: completeWaterCollection
                )
            }
        }
        .fullScreenCover(isPresented: $showingHorseMemories) {
            HorseMemoriesView(portrait: portraitImage, isFemale: isFemale) {
                showingHorseMemories = false
                if let action = restActionAfterMemories {
                    restActionAfterMemories = nil
                    pendingTentRestAction = action
                }
            }
        }
        .fullScreenCover(isPresented: $isCampDismantlingPresented, onDismiss: {
            if savedLocation == .idle {
                showsIdleSceneArtwork = true
                isIdleScenePresented = true
            }
        }) {
            CampDismantlingMinigameView(
                portrait: portraitImage,
                initialTaskIndex: savedPhaseIndex,
                initialActionProgress: savedActionProgress,
                onCancel: {
                    persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
                    isCampDismantlingPresented = false
                },
                onComplete: finishCampDismantling,
                onProgress: updateCampDismantlingProgress
            )
        }
        .fullScreenCover(isPresented: $isIdleScenePresented) {
            idleSceneContent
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
                        character: character,
                        onBatchTransfer: completeInventoryAction,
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
                Button("Prima, ripensa ai ricordi") {
                    pendingTentRestAction = nil
                    restActionAfterMemories = action
                    showingHorseMemories = true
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
        guard tutorialStep == .thoughts else { return }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            characterThought = CharacterThought(
                id: "tutorial-thought-introduction",
                text: "Dopo tutta questa strada mi fermerei volentieri un’ora nella tenda…"
            )
        }
    }

    private func tutorialAllows(_ hotspot: CampHotspot) -> Bool {
        guard let tutorialStep else { return true }
        switch tutorialStep {
        case .wood: return hotspot == .wood
        case .axe, .split, .stowAxe: return hotspot == .axe
        case .fire: return hotspot == (tutorialFireNeeds.collect.isEmpty ? .fire : .wood)
        case .rifle, .practice, .hunt: return hotspot == .rifle
        case .water, .pack: return hotspot == .trail
        case .cook, .decant: return hotspot == .pot
        case .cargo, .groom: return hotspot == .horse
        case .deposit, .recover: return hotspot == .supplies
        case .tent, .rest: return hotspot == .tent
        default: return false
        }
    }

    private var tutorialFireNeeds: (missing: [String], collect: [String]) {
        let stored = campService?.fireHotspotObjects() ?? []
        let carried = campService?.inventoryObjectsForFireHotspot() ?? []
        let needsFuel = (campfire?.state.remainingFuelSeconds ?? 0) <= 0
        let missing = ["chopped_firewood", "dry_leaves"].filter { key in
            (key != "chopped_firewood" || needsFuel) && !stored.contains { $0.customProperties["campObjectKey"] == key }
        }
        let collect = missing.filter { key in !carried.contains { $0.customProperties["campObjectKey"] == key } }
        return (missing, collect)
    }

    private func tutorialLesson(_ step: TutorialStep) -> TutorialLesson {
        switch step {
        case .wood:
            return .init("Cerca la catasta", "Scegli «La legna» nei comandi della sosta.", "Ogni comando apre un pannello con le azioni disponibili. Tocca questa guida per leggere un consiglio in qualsiasi momento.")
        case .axe:
            if campService?.object(withCampObjectKey: "camp_axe")?.location.kind == .onGround {
                return .init("Procurati un’accetta", "La catasta è vuota. Apri Accetta e premi «Prendi l’accetta».", "Il pannello delle azioni si apre in basso. Puoi scorrerlo e chiuderlo toccando il titolo con la X.")
            }
            return .init("Entra nel bosco", "In Accetta scegli «Esci per raccogliere legna».", "Cerca un ramo e tre mucchietti di foglie, poi segui le frecce. Il ciocco e le foglie finiranno nella catasta.")
        case .split:
            return .init("Spacca il ciocco", "In Accetta scegli «Taglia il ciocco». Allinea il colpo alla venatura.", "Dosa la forza del colpo. Troverai i due pezzi di legna nella catasta insieme alle foglie.")
        case .fire:
            let (missing, collect) = tutorialFireNeeds
            let tip = "Bastano un pezzo di legna e le foglie. Chiudi il pannello con la X per tornare ai comandi."
            if !collect.isEmpty {
                let name = collect.count == 2 ? "legna tagliata e foglie secche" : collect.first == "dry_leaves" ? "le foglie secche" : "la legna tagliata"
                return .init("Recupera il materiale", "Apri Legna e premi «Raccogli» per \(name).", tip)
            }
            if !missing.isEmpty {
                let name = missing.count == 2 ? "legna e foglie" : missing.first == "dry_leaves" ? "le foglie" : "la legna"
                return .init("Prepara il focolare", "Apri Fuoco e premi «Deposita» per \(name).", tip)
            }
            return .init("Accendi la prima fiamma", "In Fuoco scorri fino al pulsante «Accendi il fuoco» e completa la prova.", "Segui due volte la traccia con il dito, poi soffia verso il microfono oppure fai vento a mano. La fiamma resta accesa fino alla lezione di cucina.")
        case .rifle:
            return .init("Porta con te il fucile", "Apri «Il fucile» e premi «Prendi il fucile».", "Alla partenza il fucile si carica da solo, anche dalle scatole nello zaino. Il fucile contiene fino a cinque colpi. Le cartucce della pistola non sono compatibili.")
        case .practice:
            return .init("Prova il fucile", "Apri Fucile e scegli «Addestramento al tiro». Trascina il mirino e spara una volta. Consumerai un colpo.", "Il fucile si carica dalle tue scorte. Non serve fare centro. Nella caccia guidata, invece, i tentativi sono gratuiti.")
        case .hunt:
            return .init("Caccia la tua prima preda", "In Fucile scegli «Vai a caccia», prepara la bisaccia e riporta una preda. Con le lepri hai tre tentativi.", "Memorizza gli oggetti in ordine. Avanza quando la preda non guarda e trattieni il fiato per mirare. Qui puoi riprovare senza consumare colpi. Poi serviranno 12 ore tra le battute e un colpo per sparo.")
        case .water:
            return .init("Riempi l’otre", "In Sentiero scegli «Riempi l’otre al torrente». Tieni premuto per riempire l’otre.", "L’otre è agganciato al cinturone. L’acqua del torrente va bollita prima di berla.")
        case .cook:
            let contents = campService?.potHotspotObjects() ?? []
            let water = contents.reduce(0.0) { $0 + (Double($1.customProperties["waterMilliliters"] ?? "") ?? 0) }
            let meat = contents.contains { $0.customProperties["campObjectKey"] == "hunted_meat" }
            let tip = "Per il brodo bastano 400 ml d’acqua e una porzione di selvaggina. Scorri il pannello per vedere tutti gli ingredienti."
            if water < 400 || !meat {
                let ingredient = water < 400 ? "all’acqua del torrente" : "alla carne di selvaggina"
                return .init("Prepara il brodo", "Apri Pentola. Nella scheda Pentola premi «Aggiungi» accanto \(ingredient).", tip)
            }
            return .init("Cuoci il brodo", "In Pentola apri Ricettario. Scegli «Brodo di selvaggina» e premi «Cuoci».", tip)
        case .decant:
            return .init("Recupera l’acqua", "In Pentola premi «Nell’otre» accanto all’acqua rimasta.", "Il brodo usa 400 ml. Porta con te il resto per il viaggio. In gioco libero puoi anche arrostire la carne con un coltello o un bastoncino.")
        case .groom:
            return .init("Striglia il cavallo", "In Cavallo scegli «Striglia il cavallo». Segui la direzione delle frecce su ogni zona.", "Scegli Mantello e completa una passata per zona. Puoi anche usare «Esegui il gesto guidato».")
        case .recover:
            return .init("Riprendi la scorta", "In Provviste apri «Nel deposito» e premi «Prendi» sul brodo.", "Nel viaggio porterai con te il contenuto dello zaino. Per mangiare, apri la scheda del cibo nell’inventario.")
        case .cargo:
            return .init("Esamina il carico", selectedSaddlebagID == nil ? "Apri una bisaccia o la sella nel pannello Cavallo." : "Osserva il contenuto, poi premi «Ho controllato il carico».", "Le bisacce trasportano oggetti. La sella ospita la tenda smontata durante il viaggio.")
        case .deposit:
            return .init("Metti da parte una scorta", isCarriedSuppliesExpanded ? "Premi «Deposita» accanto al brodo di selvaggina." : "In Provviste apri «Oggetti trasportati».", "Per recuperare una provvista apri «Nel deposito» e scegli «Prendi».")
        case .stowAxe:
            return .init("Rimetti in ordine", "Apri Accetta e scegli «Riponi l’accetta».", "Riporre un attrezzo lo riporta al suo posto nella radura e libera spazio nell’inventario.")
        case .tent:
            return .init("Entra nella tenda", "Apri Tenda e scegli «Entra nella tenda».", "Il baule a sinistra conserva gli oggetti. Lo zaino a destra apre l’inventario.")
        case .chest:
            return .init("Usa il baule", "Tocca il baule a sinistra. Apri «Oggetti trasportati» e riponi un capo, per esempio il cappello.", "Puoi recuperare il capo da «Nel baule». Le provviste hanno un deposito separato.")
        case .inventory:
            return .init("Consulta l’inventario", "Tocca lo zaino a destra per aprire l’inventario.", "Puoi cercare un oggetto per nome o posizione e passare dal personaggio al baule.")
        case .mission:
            return .init("La prima missione", "Apri il Diario nella scheda del personaggio.", "Le missioni sono sotto le note personali.")
        case .exit:
            return .init("Torna all’aperto", "Apri «Azioni della tenda» in basso e scegli «Esci dalla tenda».", "Puoi richiudere la barra toccando di nuovo il suo titolo.")
        case .thoughts:
            return .init("I pensieri del personaggio", "Le nuvolette vicino al ritratto danno indizi sui bisogni del personaggio e sul mondo intorno a lui.", "Controlla le condizioni dal ritratto per decidere come intervenire.")
        case .status:
            return .init("Leggi le condizioni", "Tocca il ritratto accanto ai valori di idratazione, energia e fatica.", "Controlla fame, sete, temperatura e fatica. Nel gioco libero puoi scegliere l’intensità dell’attività e far passare 1, 4 o 12 ore.")
        case .sheet:
            return .init("Consulta la scheda", "Tocca il ritratto, poi «Scheda del personaggio» in fondo al pannello.", "Qui trovi inventario e diario. Dalla scheda di un oggetto puoi usarlo o appoggiarlo nella radura e recuperarlo dal deposito a terra.")
        case .rest:
            return .init("Recupera le forze", showingTentInterior ? "In «Azioni della tenda» scegli «Riposa · 1 ora» e conferma." : "Apri Tenda e scegli «Entra nella tenda» per riposare.", "Il riposo fa avanzare l’orologio di un’ora. Per dormire otto ore serve almeno il 70% di fatica.")
        case .wake:
            return .init("Il riposo è finito", "Scegli «Esci dalla tenda» nella barra in basso.", "Controlla come sono cambiati l’orario e i valori accanto al ritratto.")
        case .pack:
            return .init("Smonta il campo", "Apri Sentiero e scegli «Smantella l’accampamento e parti».", "Spegni le braci, ripiega la tenda e sistema le provviste prima di metterti in viaggio.")
        case .map, .route:
            return .init("In viaggio", "Apri la mappa e scegli una località.", "I luoghi con il lucchetto non sono accessibili.")
        }
    }

    private func guide(_ step: TutorialStep) -> some View {
        VStack(spacing: 0) {
            CampTutorialView(step: step, lesson: tutorialLesson(step))
            if step == .wood && !automaticTutorial {
                Button("Esegui in automatico", systemImage: "forward.fill") {
                    automaticTutorial = true
                }
                .buttonStyle(.borderedProminent)
                .tint(darkInk)
            }
        }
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

    private let tutorialGold = Color(red: 0.97, green: 0.77, blue: 0.42)

    private var gold: Color {
        Color(red: 0.66, green: 0.45, blue: 0.21)
    }

    private var background: some View {
        Color(red: 0.055, green: 0.045, blue: 0.03)
            .overlay {
                Image(campsiteArtworkName)
                    .resizable()
                    .scaledToFill()
                    .blur(radius: 24)
                    .opacity(0.24)
                    .accessibilityHidden(true)
            }
            .clipped()
            .ignoresSafeArea()
    }

    private func guidedCamp(size: CGSize) -> some View {
        VStack(spacing: 0) {
            if let tutorialStep, tutorialStep != .thoughts, tutorialStep.chapter != .journey || tutorialStep == .pack,
                size.width <= size.height {
                guide(tutorialStep)
            }
            campLayout
        }
    }

    @ViewBuilder
    private var characterOverlays: some View {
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
            makeCharacterSheet(opensOnInventory: false) {
                showingCharacterSheet = false
            }
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
            .zIndex(12)
        }
    }

    private func clearingScene(
        resume: @escaping () -> Void,
        openMap: @escaping () -> Void,
        departureFinished: @escaping () -> Void
    ) -> some View {
        IllustratedSceneLayout(
            backdropArtwork: "ForestClearingScene",
            header: { IllustratedSceneHeader() },
            characterBar: { characterStrip },
            artwork: { ForestClearingArtwork(ranchProgress: ranchProgress) },
            controls: { height in
                ForestClearingControls(
                    height: height,
                    resume: {
                        if tutorialStep == .mission {
                            tutorialStep = nil
                            persistCheckpoint()
                        }
                        if departureSequenceCompleted {
                            openMap()
                            resume()
                        } else if !character.hasMessengerLetter {
                            isMessengerPresented = true
                        } else {
                            isDepartureSequencePresented = true
                        }
                    },
                    guidesDeparture: tutorialStep == .mission || (!departureSequenceCompleted && !character.hasMessengerLetter),
                    reviewedQuestJournal: reviewedQuestJournal,
                    openQuestJournal: { showingQuestLesson = true },
                    ranchProgress: ranchProgress,
                    campService: campService,
                    onRanchProgressChanged: { updatedProgress in
                        ranchProgress = updatedProgress
                        persistCheckpoint()
                    }
                )
            }
        )
        .overlay { characterOverlays }
        .overlay {
            if isMessengerPresented {
                OpeningMessengerStoryView(onLetterDelivered: {
                    deliverMessengerLetter()
                    isMessengerPresented = false
                    isDepartureSequencePresented = true
                }, characterName: character.firstName, isFemaleCharacter: isFemale)
            } else if isDepartureSequencePresented {
                DepartureSequenceView(isFemale: isFemale) {
                    travel.unlockOpeningQuestDestinations()
                    departureSequenceCompleted = true
                    persistCheckpoint()
                    isDepartureSequencePresented = false
                    departureFinished()
                    openMap()
                    resume()
                }
                .transition(.opacity)
                .zIndex(70)
            }
        }
        .fullScreenCover(isPresented: $showingQuestLesson, onDismiss: {
            reviewedQuestJournal = true
        }) {
            CharacterSheetView(
                character: character,
                journalDate: currentDate,
                teachesQuestJournal: true,
                onCharacterChange: { updateMissionCharacter($0) },
                onBack: { showingQuestLesson = false }
            )
        }
        .interactiveDismissDisabled()
    }

    private var campLayout: some View {
        IllustratedSceneLayout(
            headerHeight: tutorialStep == nil ? 52 : 0,
            errorMessage: errorMessage,
            backdropArtwork: campsiteArtworkName,
            header: {
                if let tutorialStep {
                    guide(tutorialStep)
                } else {
                    header
                }
            },
            characterBar: { characterStrip },
            artwork: { campsiteScene },
            controls: { height in sceneControls(height: height) }
        )
    }

    private var characterStrip: some View {
        IllustratedCharacterBar(
            name: "\(character.firstName) \(character.lastName)",
            condition: currentCondition.italianName,
            location: travel.locationID ?? "LUNGO IL SENTIERO",
            hydration: Int(hydration),
            energy: Int(energy),
            fatigue: Int(fatigue),
            showStatus: {
                guard objectBeingPlaced == nil else { return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                    showingStatusPanel = true
                }
            },
            portrait: { protagonistPortrait },
            clock: { CampClockLabel(date: currentDate, anchor: clockAnchor, rate: clockRate) }
        )
        .overlay {
            if tutorialStep == .status || tutorialStep == .sheet {
                RoundedRectangle(cornerRadius: 8).stroke(gold, lineWidth: 2).allowsHitTesting(false)
            }
        }
        .disabled(tutorialStep != nil && tutorialStep != .status && tutorialStep != .sheet)
    }

    // MARK: - Intestazione

    private var header: some View { IllustratedSceneHeader() }

    private var sceneDock: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                if objectBeingPlaced != nil {
                    cancelGroundPlacement()
                } else if selectedHotspot != nil {
                    closeHotspotWindow()
                } else {
                    showingClearingDetails.toggle()
                }
            }
        } label: {
            HStack(spacing: 9) {
                Image(systemName: objectBeingPlaced != nil ? "xmark.circle" : selectedHotspot?.symbol ?? "trees.fill")
                    .foregroundStyle(parchment)
                Text(objectBeingPlaced != nil ? "ANNULLA POSIZIONAMENTO" : selectedHotspot?.title ?? "LA RADURA DEL BOSCO")
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(0.8)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if objectBeingPlaced == nil {
                    Image(systemName: selectedHotspot != nil ? "xmark" : showingClearingDetails ? "chevron.down" : "chevron.up")
                        .font(.system(size: 14, weight: .bold))
                }
            }
            .foregroundStyle(parchmentLight)
            .padding(.horizontal, 12)
            .frame(minHeight: 44)
            .background(
                LinearGradient(colors: [darkInk, .black.opacity(0.5)], startPoint: .top, endPoint: .bottom),
                in: RoundedRectangle(cornerRadius: 6)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 6).strokeBorder(gold.opacity(0.6))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(selectedHotspot != nil ? "Chiudi scheda" : objectBeingPlaced != nil ? "" : showingClearingDetails ? "Nascondi descrizione" : "Mostra descrizione")
    }

    private var campCommandBoard: some View {
        IllustratedSceneCommandBoard(
            title: "Comandi della sosta",
            commands: CampHotspot.allCases.map { hotspot in
                let isOpen = selectedHotspot == hotspot
                return IllustratedSceneCommand(
                    id: hotspot.id,
                    title: hotspot.title,
                    symbol: hotspot.symbol,
                    isSelected: isOpen,
                    isEnabled: tutorialAllows(hotspot) && objectBeingPlaced == nil
                ) {
                    guard objectBeingPlaced == nil else { return }
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if isOpen {
                            closeHotspotWindow()
                        } else {
                            if hotspot == .horse && tutorialStep == .cargo { selectedSaddlebagID = nil }
                            if hotspot == .supplies {
                                isSuppliesDepositExpanded = false
                                isCarriedSuppliesExpanded = false
                            }
                            if hotspot == .pot { potTab = .pot }
                            selectedHotspot = hotspot
                            showingClearingDetails = false
                            interactionMessage = nil
                            if tutorialStep == .wood && hotspot == .wood { tutorialStep = .axe }
                        }
                    }
                }
            }
        )
    }

    private func sceneControls(height: CGFloat) -> some View {
        VStack(spacing: 8) {
            campCommandBoard
            if objectBeingPlaced == nil && (showingClearingDetails || selectedHotspot != nil) {
                ScrollView {
                    sceneInformationPanel
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .onGeometryChange(for: CGFloat.self) { proxy in
                            proxy.size.height.rounded(.up)
                        } action: { measuredHeight in
                            panelContentHeight = measuredHeight
                        }
                }
                .scrollBounceBehavior(.basedOnSize)
                .foregroundStyle(darkInk)
                .id(selectedHotspot?.rawValue)
                .frame(maxHeight: min(selectedHotspot == nil ? 160 : height,
                                      panelContentHeight > 0 ? panelContentHeight : height))
                .background(
                    LinearGradient(colors: [parchmentLight, parchment], startPoint: .top, endPoint: .bottom)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10).strokeBorder(gold, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .shadow(color: .black.opacity(0.5), radius: 12, y: -4)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            sceneDock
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
                    let guided = tutorialStep != nil && tutorialAllows(hotspot)
                    Button {
                        guard objectBeingPlaced == nil else {
                            return
                        }

                        withAnimation(.easeInOut(duration: 0.2)) {
                            if isOpen {
                                closeHotspotWindow()
                                return
                            }
                            if hotspot == .horse && tutorialStep == .cargo { selectedSaddlebagID = nil }
                            if hotspot == .supplies {
                                isSuppliesDepositExpanded = false
                                isCarriedSuppliesExpanded = false
                            }
                            if hotspot == .pot { potTab = .pot }
                            selectedHotspot = hotspot
                            if tutorialStep == .wood && hotspot == .wood { tutorialStep = .axe }
                            showingClearingDetails = false
                            interactionMessage = nil
                        }
                    } label: {
                        Image(systemName: hotspot.symbol)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(guided ? darkInk : parchmentLight)
                            .frame(width: 37, height: 37)
                            .background(
                                Circle()
                                    .fill(
                                        guided ? tutorialGold : isOpen
                                            ? Color(red: 0.58, green: 0.32, blue: 0.12)
                                            : darkInk.opacity(0.88)
                                    )
                            )
                            .overlay {
                                Circle().stroke(gold, lineWidth: 1.5)
                                if isOpen || guided {
                                    Circle()
                                        .stroke(parchmentLight, lineWidth: 2)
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
                    .accessibilityLabel(hotspot.title)
                    .accessibilityHint(isOpen ? "Chiudi scheda" : "Apri le azioni")
                    .accessibilityAddTraits(isOpen ? .isSelected : [])
                    .overlay(alignment: .top) {
                        if guided || isOpen {
                            Text(hotspot.title)
                                .font(.system(size: 10, weight: .black, design: .serif))
                                .fixedSize().padding(.horizontal, 7).padding(.vertical, 4)
                                .foregroundStyle(darkInk).background(parchmentLight, in: Capsule())
                                .offset(x: hotspot == .rifle ? -12 : 0, y: -22)
                                .allowsHitTesting(false).accessibilityHidden(true)
                        }
                    }
                    .position(
                        x: geometry.size.width * hotspot.position.x,
                        y: geometry.size.height * hotspot.position.y
                    )
                    .accessibilityLabel(hotspot.title)
                    .zIndex(10)
                }
                .hidden()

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

            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(LinearGradient(
                        colors: [parchment, gold, darkInk, gold],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ), lineWidth: 2)
                    .allowsHitTesting(false)
            }
            .shadow(color: .black.opacity(0.65), radius: 8, y: 4)
        }
        .aspectRatio(IllustratedScenePalette.artworkAspectRatio, contentMode: .fit)
        .overlay(alignment: .topLeading) {
            if let characterThought, canDisplayCharacterThought, tutorialStep != .thoughts {
                characterThoughtBubble(characterThought.text)
                    .frame(maxWidth: 250, alignment: .leading)
                    .padding(12)
                    .transition(.scale(scale: 0.88, anchor: .topLeading).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .zIndex(20)
            }
        }
    }

    // MARK: - Ritratto del personaggio

    private var isFemale: Bool {
        let value = character.gender.lowercased()

        return value.contains("female") || value.contains("donna")
    }

    private var portraitImage: String {
        isFemale ? "FemaleCharacterBase" : "MaleCharacterBase"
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

            RoundedRectangle(cornerRadius: 4)
                .stroke(gold, lineWidth: 1.5)
        }
        .compositingGroup()
        .frame(width: 48, height: 48)
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }

    // MARK: - Informazioni sulla scena

    private var sceneInformationPanel: some View {
        VStack(alignment: .leading, spacing: 11) {
            if let hotspot = selectedHotspot {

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
                        if let campService {
                            if campService.equippedWaterskin == nil {
                                Text("Per raccogliere acqua devi avere l'otre equipaggiato.")
                                    .font(.system(size: 11, design: .serif))
                                    .foregroundStyle(darkInk)
                            } else {
                                Text("Acqua nell'otre: \(Int(campService.waterskinWaterMilliliters)) / 1000 ml")
                                    .font(.system(size: 11, design: .serif))
                                    .foregroundStyle(darkInk)
                            }

                            actionButton("RIEMPI L’OTRE AL TORRENTE", lessons: [.water]) {
                                guard campService.equippedWaterskin != nil else {
                                    errorMessage = "Per raccogliere acqua devi avere l'otre equipaggiato."
                                    return
                                }
                                guard campService.canCollectWaterInWaterskin else {
                                    errorMessage = "L’otre è pieno. Contiene un litro d’acqua."
                                    return
                                }
                                activeMinigame = .waterCollection
                                errorMessage = nil
                            }
                            .disabled(!campService.canCollectWaterInWaterskin)
                            .opacity(campService.canCollectWaterInWaterskin ? 1 : 0.45)
                        }
                        actionButton("SMANTELLA L'ACCAMPAMENTO E PARTI", lessons: [.pack]) {
                            persistCheckpoint(location: .dismantling, phaseIndex: 0, actionProgress: 0)
                            isCampDismantlingPresented = true
                            selectedHotspot = nil
                        }
                        .disabled(tutorialStep == .water)
                    case .horse:
                        horseInteractionSection
                    case .supplies:
                        suppliesInteractionSection
                    }
                }
                .allowsHitTesting(tutorialAllows(hotspot))
            } else {
                Text(campfire?.state.isBurning == true
                     ? "Il vento attraversa le chiome degli alberi. Al centro della radura crepita il fuoco."
                     : "Il vento attraversa le chiome degli alberi. Al centro della radura resta la cenere del focolare.")
                    .font(.system(size: 15, design: .serif))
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
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    private func closeHotspotWindow() {
        selectedHotspot = nil
        interactionMessage = nil
        showingClearingDetails = false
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
                    if tutorialStep == .cargo {
                        Button("Ho controllato il carico · Continua") {
                            self.selectedSaddlebagID = nil
                            tutorialStep = .groom
                        }
                        .buttonStyle(.borderedProminent).tint(darkInk)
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
                                            "Nell’inventario · \(item.name)"
                                    } else {
                                        _ = try campService.retrieveFromContainer(objectID: item.id)
                                        interactionMessage = "In mano · \(item.name)"
                                    }
                                    interactionRevision += 1
                                    saveCharacter()
                                } catch { errorMessage = error.localizedDescription }
                            }
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .disabled(tutorialStep == .cargo)
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.7))
                    }
                    if tutorialStep == nil {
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
                                .disabled(tutorialStep == .cargo)
                            }
                            .padding(8)
                            .background(parchmentLight.opacity(0.7))
                        }
                    }
                } else {
                    Text(tutorialStep == .groom ? "Controlla la cura del cavallo e avvia la strigliatura." : "Scegli un contenitore fissato alla sella.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(darkInk)
                    ForEach(["left_saddlebag", "right_saddlebag", "horse_saddle"], id: \.self) { key in
                        if let bag = campService.object(withCampObjectKey: key) {
                            let count = campService.containerContents(of: bag.id).count
                            actionButton("\(bag.name.uppercased()) · \(count) OGGETTI", lessons: [.cargo]) {
                                selectedSaddlebagID = bag.id
                            }
                        }
                    }
                    actionButton("STRIGLIA IL CAVALLO", lessons: [.groom]) { activeMinigame = .grooming }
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
            actionButton("ENTRA NELLA TENDA", lessons: [.tent, .rest]) {
                tentActionsOpen = tutorialStep == .rest
                showingTentInterior = true
            }
        }
    }

    private var axeInteractionSection: some View {
        VStack(spacing: 8) {
            if let campService,
                let axe = campService.object(withCampObjectKey: "camp_axe")
            {
                if axe.location.kind != .onGround {
                    actionButton("RIPONI L'ACCETTA", lessons: [.stowAxe]) {
                        returnEquipmentToOrigin(axe)
                    }
                    if let log = campService.woodLogsInWoodHotspot().first {
                        actionButton("TAGLIA IL CIOCCO · 2 PEZZI DI LEGNA", lessons: [.split]) {
                            activeWoodLogID = log.id
                            activeMinigame = .campWoodcutting
                        }
                    } else {
                        Text("Metti un ciocco sulla catasta per iniziare a tagliarlo.")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(darkInk)
                    }
                    actionButton("ESCI PER RACCOGLIERE LEGNA", lessons: [.axe]) {
                        activeMinigame = .forestWoodcutting
                    }
                } else {
                    actionButton("PRENDI L'ACCETTA", lessons: [.axe]) { pickUpCampObject(axe) }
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
                    actionButton("PRENDI IL FUCILE", lessons: [.rifle]) { pickUpCampObject(rifle) }
                } else {
                    actionButton("RIPONI IL FUCILE") { returnEquipmentToOrigin(rifle) }
                    if campService.carriedRifle != nil {
                        let wait = tutorialStep == nil ? campService.huntingWait(at: currentDate) : 0
                        let count = campService.rifleRoundCount
                        Text("Colpi per fucile disponibili · \(count)")
                        if count == 0 && (tutorialStep == .practice || tutorialStep == .hunt) {
                            Text("Non hai cartucce da fucile. Puoi proseguire con la cura del cavallo.")
                            Button("Prosegui senza caccia e cucina") {
                                tutorialStep = .cargo
                            }
                            .buttonStyle(.borderedProminent).tint(darkInk)
                        }
                        actionButton("VAI A CACCIA", lessons: [.hunt]) { startRifleActivity(practice: false) }
                            .disabled(wait > 0 || count == 0)
                            .opacity(wait > 0 || count == 0 ? 0.45 : 1)
                        if wait > 0 {
                            Text("Prossima caccia tra \(Int(ceil(wait / 60))) minuti di gioco.")
                        }
                        actionButton("ADDESTRAMENTO AL TIRO", lessons: [.practice]) { startRifleActivity(practice: true) }
                            .disabled(count == 0)
                            .opacity(count == 0 ? 0.45 : 1)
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
                    .font(.system(.caption, design: .serif, weight: .bold))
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
                                .font(.system(.subheadline, design: .serif, weight: .semibold))
                                .foregroundStyle(darkInk)
                            Spacer()
                            Button("RIPRENDI") {
                                pickUpCampObject(item)
                            }
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .foregroundStyle(parchmentLight)
                            .padding(.horizontal, 9)
                            .frame(minHeight: 44)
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
                        .font(.system(.caption, design: .serif, weight: .bold))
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
                                .font(.system(.subheadline, design: .serif, weight: .semibold))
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
                                        interactionMessage = "Nel focolare · \(item.name)"
                                        interactionRevision += 1
                                        errorMessage = nil
                                        saveCharacter()
                                    } catch {
                                        errorMessage = error.localizedDescription
                                    }
                                }
                            }
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .foregroundStyle(parchmentLight)
                            .padding(.horizontal, 9)
                            .frame(minHeight: 44)
                            .background(darkInk)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                        .padding(8)
                        .background(parchmentLight.opacity(0.65))
                    }
                }

                if campfire.state.isBurning {
                    if !woodHotspotFuel.isEmpty {
                        Text("LEGNA DALLA CATASTA")
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(darkInk.opacity(0.75))
                        ForEach(woodHotspotFuel) { item in
                            HStack {
                                Text(item.name)
                                    .font(.system(.subheadline, design: .serif, weight: .semibold))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                Button("ALIMENTA") { feedCampfire(with: item) }
                                    .font(.system(.caption, design: .serif, weight: .bold))
                                    .foregroundStyle(parchmentLight)
                                    .padding(.horizontal, 9)
                                    .frame(minHeight: 44)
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
                    actionButton("ACCENDI IL FUOCO", lessons: [.fire]) {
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
                let availableIngredients = campService.inventoryObjectsForPot().filter { item in
                    guard tutorialStep != nil else { return true }
                    guard tutorialStep == .cook else { return false }
                    if item.customProperties["waterMilliliters"] != nil { return true }
                    return item.customProperties["campObjectKey"] == "hunted_meat"
                        && !potContents.contains { $0.customProperties["campObjectKey"] == "hunted_meat" }
                }
                let hasUtensil = campService.inventoryObjects().contains { object in
                    let key = object.customProperties["campObjectKey"]
                    let catalogID = object.customProperties["objectID"]
                    return key == "starter_hunting_knife" || key == "stick"
                        || catalogID == WorldObjectCatalogID.knife.rawValue
                        || catalogID == WorldObjectCatalogID.huntingKnife.rawValue
                }
                let rawMeats = availableIngredients.filter {
                    let key = $0.customProperties["campObjectKey"]
                    return key == "hunted_meat" || key == "raw_meat" || key == "lake_trout"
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
                    if tutorialStep != .decant { Text("Ricettario").tag(PotTab.recipes) }
                    if tutorialStep == nil { Text("Arrosto").tag(PotTab.roast) }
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
                                                if tutorialStep == .decant { tutorialStep = .cargo }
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

                    if tutorialStep == .decant {
                        Text("Il brodo è nello zaino. Recupera l’acqua per il viaggio.")
                            .foregroundStyle(darkInk)
                    } else {
                        Text("AGGIUNGI ACQUA E INGREDIENTI")
                            .font(.system(size: 9, weight: .black, design: .serif))
                            .tracking(1)
                            .foregroundStyle(darkInk.opacity(0.75))

                        let potIngredients = availableIngredients.filter { $0.customProperties["campObjectKey"] != "lake_trout" }
                        if potIngredients.isEmpty {
                            Text(tutorialStep == .cook ? "Apri Ricettario per preparare il brodo." : "Non hai acqua o alimenti disponibili nell'inventario.")
                                .font(.system(size: 11, design: .serif))
                                .foregroundStyle(darkInk)
                        } else {
                            ForEach(potIngredients) { item in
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
                                            interactionMessage = "Nella pentola · \(item.name)"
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
                    }
                case .recipes:
                    CampRecipeBook(
                        contents: potContents,
                        cookingLevel: cookingLevel,
                        burning: campfire.state.isBurning,
                        ink: darkInk,
                        paper: parchmentLight,
                        selection: $selectedRecipeID,
                        guided: tutorialStep == .cook,
                        readyIDs: Set(
                            CampCookingRecipe.all.filter {
                                campService.canCook($0, from: potContents, cookingLevel: cookingLevel)
                            }.map(\.id)),
                        cook: { cookingChallenge = .pot($0) }
                    )
                    .disabled(tutorialStep != nil && tutorialStep != .cook)
                case .roast:
                    Text("ARROSTISCI CARNE O PESCE")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(darkInk.opacity(0.75))
                    Text(
                        hasUtensil
                            ? "Serve il fuoco acceso e un bastoncino o un coltello per infilzare il cibo."
                            : "Per arrostire serve un bastoncino o un coltello da caccia."
                    )
                    .font(.system(size: 10, design: .serif))
                    .foregroundStyle(darkInk)

                    if rawMeats.isEmpty {
                        Text("Non hai carne o pesce da arrostire.")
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
        errorMessage = nil
        interactionRevision += 1
        saveCharacter()
    }

    @ViewBuilder
    private var interactionMessageOverlay: some View {
        if let interactionMessage, tutorialStep == nil || !showingTentInterior {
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
                .padding(.bottom, tutorialStep == nil ? 68 : 0)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: tutorialStep == nil ? .bottom : .center)
                .allowsHitTesting(false)
                .zIndex(50)
        }
    }

    @ViewBuilder
    private func tutorialThoughtsOverlay(maxHeight: CGFloat) -> some View {
        Color.black.opacity(0.65).ignoresSafeArea().zIndex(28)
        ScrollView {
            VStack(spacing: 16) {
                protagonistPortrait
                Text(tutorialLesson(.thoughts).title).font(.title2.bold())
                Text(tutorialLesson(.thoughts).instruction)
                characterThoughtBubble(characterThought?.text ?? "Mi farebbe bene un po’ di riposo.")
                actionButton("CONTINUA", lessons: [.thoughts]) { tutorialStep = .status }
            }
            .fontDesign(.serif).foregroundStyle(darkInk)
            .padding(20).frame(maxWidth: 420)
            .background(parchmentLight, in: RoundedRectangle(cornerRadius: 16))
            .padding()
        }
        .frame(maxHeight: min(440, maxHeight))
        .zIndex(29)
    }

    private func handleInventorySheetChange(_ isShowing: Bool) {
        if !isShowing && tutorialStep == .inventory { tutorialStep = .exit }
    }

    private func handleTutorialStepChange(_ step: TutorialStep?) {
        if let hotspot = selectedHotspot, !tutorialAllows(hotspot) {
            closeHotspotWindow()
        }
        if step == .exit || step == .wake { tentActionsOpen = true }
        if step == .inventory { tentActionsOpen = false }
        if step == .cook { selectedRecipeID = "venison_broth" }
        if step == .decant { potTab = .pot }
        if step == .recover { isCarriedSuppliesExpanded = false }
        if step == .thoughts {
            showTutorialThoughtExampleIfNeeded()
        } else if characterThought?.id == "tutorial-thought-introduction" {
            withAnimation(.easeOut(duration: 0.2)) {
                characterThought = nil
            }
        }
        persistCheckpoint()
    }

    private var idleSceneContent: some View {
        IdleSceneView(
            playerPortrait: protagonistPortrait,
            clearingScene: clearingScene,
            isFemaleCharacter: isFemale,
            travel: travel,
            status: trailStatus,
            perform: performTravelAction,
            advanceJourney: advanceJourneyForIdleScene,
            onJourneyAdvancingChanged: { isAdvancing in
                clockAnchor = .now
                isJourneyAdvancing = isAdvancing
            },
            horseCareStatus: horseCareStatus,
            horseFeedOptions: horseFeedOptions,
            horseWaterOptions: horseWaterOptions,
            carriedHorseItems: carriedHorseItems,
            horseSaddlebags: horseSaddlebags,
            horseSaddlebagContents: horseSaddlebagContents,
            onHorseCareAction: performHorseCareAction,
            storeInHorseSaddlebag: storeInHorseSaddlebag,
            retrieveFromHorseSaddlebag: retrieveFromHorseSaddlebag,
            startsAtStopArtwork: showsIdleSceneArtwork,
            portrait: portraitImage,
            ranchDeedNeedsRegistration: character.quests.contains(where: { $0.quest == .ranch && !$0.isCompleted && ($0.completedSteps ?? 0) == 0 }),
            ranchDeedRegistered: character.quests.contains(where: { $0.quest == .ranch && ($0.completedSteps ?? 0) > 0 }),
            onRegisterRanchDeed: registerRanchDeed,
            characterName: "\(character.firstName) \(character.lastName)",
            characterCountry: character.country,
            showsTutorialIntro: tutorialStep == .map || tutorialStep == .route,
            resumesQuestLesson: tutorialStep == .mission,
            onMapLessonCompleted: beginQuestLesson,
            onOpeningCampStoryCompleted: completeOpeningCampStory,
            onAutomaticTutorial: { automaticTutorial = true },
            automaticDeparture: automaticDeparture,
            startsAtSetup: savedLocation == .settingUp,
            setupTaskIndex: savedPhaseIndex,
            setupActionProgress: savedActionProgress,
            onReturnToCamp: returnToCampFromIdleScene,
            makeCharacterSheet: { close in
                AnyView(makeCharacterSheet(opensOnInventory: true, onBack: close))
            },
            onSetupStarted: { persistCheckpoint(location: .settingUp, phaseIndex: 0, actionProgress: 0) },
            onSetupProgress: updateCampSetupProgress,
            onSetupCancelled: { persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0) },
            onSetupCompleted: completeCampSetup,
            canStartSetup: { campService?.hasTentInHorseSaddle == true }
        )
    }

    private func advanceJourneyForIdleScene(_ chapter: Int, _ step: JourneyStep) throws -> (Journey, TrailStatus) {
        _ = try performTravelAction(.ride(chapter, step))
        guard let journal = travel.journal else { throw CampWorldInteractionError.objectNotAvailable }
        return (journal, trailStatus)
    }

    private func deliverMessengerLetter() {
        guard let simulation else { return }
        var player = simulation.currentCharacter()
        automaticDeparture = false
        player.startQuest(.messengerLetter)
        simulation.replaceCharacter(player)
        saveCharacter()
    }

    private func updateMissionCharacter(_ updated: PlayerCharacter?) {
        guard let updated, let simulation else { return }
        var player = simulation.currentCharacter()
        player.journalEntries = updated.journalEntries
        simulation.replaceCharacter(player)
        saveCharacter()
    }

    private func beginQuestLesson() {
        travel.finishMapTutorial()
        automaticDeparture = false
        tutorialStep = .mission
        persistCheckpoint()
    }

    private func completeOpeningCampStory() {
        if let simulation {
            var player = simulation.currentCharacter()
            player.startQuest(.ranch)
            simulation.replaceCharacter(player)
            saveCharacter()
        }
        tutorialStep = .wood
        persistCheckpoint()
    }

    private func registerRanchDeed() {
        guard let simulation else { return }
        var player = simulation.currentCharacter()
        player.completeCurrentQuestStep(.ranch)
        simulation.replaceCharacter(player)
        saveCharacter()
    }

    private func returnToCampFromIdleScene() {
        showsIdleSceneArtwork = false
        persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
        isIdleScenePresented = false
    }

    private func updateCampSetupProgress(_ phase: Int, _ progress: Int) {
        persistCheckpoint(location: .settingUp, phaseIndex: phase, actionProgress: progress)
    }

    private func completeCampSetup() throws {
        guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
        try campService.unpackCampTentFromHorseSaddle()
        persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
        saveCharacter()
    }

    private func finishCampDismantling() {
        do {
            guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
            try campService.packCampTentForTravel()
        } catch {
            errorMessage = error.localizedDescription
            persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
            isCampDismantlingPresented = false
            return
        }
        if tutorialStep == .pack { tutorialStep = .map }
        persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0)
        saveCharacter()
        isCampDismantlingPresented = false
    }

    private func updateCampDismantlingProgress(phase: Int, progress: Int) {
        persistCheckpoint(location: .dismantling, phaseIndex: phase, actionProgress: progress)
    }

    private func completeWaterCollection() throws -> String {
        guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
        let before = campService.waterskinWaterMilliliters
        try campService.fillWaterskinFromCreek()
        let total = campService.waterskinWaterMilliliters
        if tutorialStep == .water { tutorialStep = .cook }
        completeInventoryAction("Otre pieno · \(Int(total)) ml")
        let summary = "Raccolti \(Int(total - before)) ml · Otre \(Int(total)) / 1000 ml"
        return summary + (errorMessage.map { "\n" + $0 } ?? "")
    }

    private func tentChestPanel(chest: WorldObject, campService: CampWorldInteractionService) -> some View {
        TentChestPanel(
            chest: chest,
            feedback: errorMessage ?? interactionMessage,
            storedObjects: campService.containerContents(of: chest.id),
            carriedObjects: campService.inventoryObjects().filter {
                campService.isCarried($0)
                    && (tutorialStep == nil
                        || (tutorialStep == .chest && $0.category == .clothing && $0.location.kind == .onBody))
                    && $0.id != chest.id && $0.location.parentObjectID != chest.id
                    && $0.location.kind != .attachedToSupport
                    && InventoryStorageSlots.canStore($0, in: chest)
            },
            onStore: { storeInTentChest($0, chest: chest) },
            onRetrieve: retrieveFromTentChest,
            onEquip: equipFromTentChest,
            onClose: { showingTentChest = false }
        )
    }

    private func makeCharacterSheet(opensOnInventory: Bool, onBack: @escaping () -> Void) -> CharacterSheetView {
        CharacterSheetView(
            character: character,
            journalDate: currentDate,
            opensOnInventory: opensOnInventory,
            campService: campService,
            canDepositInSupplies: !isIdleScenePresented,
            onRequestGroundPlacement: isIdleScenePresented ? nil : { object in
                showingCharacterSheet = false
                beginManualGroundPlacement(object)
            },
            onRequestSuppliesDeposit: depositSupplyObject,
            onEat: eatFood,
            onDrink: drinkWater,
            onBatchTransfer: completeInventoryAction,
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
            onBack: onBack
        )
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
            if tutorialStep == .cook {
                tutorialStep = campService.potHotspotObjects().contains { $0.customProperties["waterMilliliters"] != nil } ? .decant : .cargo
            }
            interactionMessage = "Cottura completata · \(recipe.name)"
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
            interactionMessage = "Cottura completata: " + meat.name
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
            if tutorialStep == .stowAxe && object.customProperties["campObjectKey"] == "camp_axe" { tutorialStep = .tent }
            completeInventoryAction("Al suo posto · \(object.name)")
        } catch { errorMessage = error.localizedDescription }
    }

    // MARK: - Deposito delle provviste

    private var suppliesInteractionSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            if let campService {
                let storedItems = campService.objects(in: .supplies).filter {
                    tutorialStep == nil ? ($0.category == .food || $0.category == .drink)
                        : $0.customProperties["campObjectKey"] == "meal_venison_broth"
                }
                let carriedItems = campService.inventoryObjects().filter {
                    tutorialStep == nil ? ($0.category == .food || $0.category == .drink)
                        : $0.customProperties["campObjectKey"] == "meal_venison_broth"
                }
                if tutorialStep == .deposit && carriedItems.isEmpty {
                    Button("Brodo non disponibile · Prosegui") { tutorialStep = .stowAxe }
                        .buttonStyle(.borderedProminent).tint(darkInk)
                }

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        isSuppliesDepositExpanded.toggle()
                    }
                } label: {
                    suppliesSectionHeader("NEL DEPOSITO", isExpanded: isSuppliesDepositExpanded)
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep == .deposit)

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

                .disabled(tutorialStep == .recover)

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
            if tutorialStep == .deposit { tutorialStep = .recover }
            interactionMessage = "Nelle provviste · \(object.name)"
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
            if tutorialStep == .recover { tutorialStep = .stowAxe }
            interactionMessage = "Nello zaino · \(object.name)"
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            pickUpCampObject(object)
            if tutorialStep == .recover, let picked = campService.object(withID: object.id),
                picked.location.kind == .held || picked.location.kind == .insideContainer {
                tutorialStep = .stowAxe
            }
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
            if tutorialStep == .chest {
                tutorialStep = .inventory
                showingTentChest = false
            }
            interactionMessage = "Nel baule · \(object.name)"
            errorMessage = nil
            interactionRevision += 1
            saveCharacter()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func equipFromTentChest(_ object: WorldObject, slot: String) {
        guard let campService else { return }
        do {
            try campService.moveToBodySlot(objectID: object.id, slot: slot)
            completeInventoryAction("Hai equipaggiato: \(object.name).")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func retrieveFromTentChest(_ object: WorldObject) {
        guard let campService else { return }
        do {
            if try campService.storeRetrievedObjectInPersonContainerIfPossible(objectID: object.id) {
                interactionMessage = "Nell’inventario · \(object.name)"
            } else {
                _ = try campService.retrieveFromContainer(objectID: object.id)
                interactionMessage = "In mano · \(object.name)"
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
                let needed = tutorialStep == .fire ? tutorialFireNeeds.collect : nil
                let objects = campService.objects(in: .wood).filter { object in
                    object.customProperties["inspectionPointID"] == nil
                        && (needed?.contains(object.customProperties["campObjectKey"] ?? "") ?? true)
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
                if tutorialStep == .rifle && object.customProperties["campObjectKey"] == "camp_rifle" { tutorialStep = campService.rifleRoundCount > 1 ? .practice : .hunt }
                interactionMessage = "Nell’inventario · \(object.name)"
                errorMessage = nil
                interactionRevision += 1
                saveCharacter()
                return
            }

            let hand = try campService.pickUp(objectID: object.id)
            if tutorialStep == .rifle && object.customProperties["campObjectKey"] == "camp_rifle" { tutorialStep = campService.rifleRoundCount > 1 ? .practice : .hunt }
            interactionMessage =
                "Mano \(hand == .right ? "destra" : "sinistra") · \(object.name)"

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
                interactionMessage = "Nell’inventario · \(object.name)"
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

    private var statusOverlayLegacy: some View {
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

                if tutorialStep == .sheet {
                    Text("Controlla energia e fatica, poi apri la scheda qui sotto.")
                        .font(.subheadline.bold()).foregroundStyle(darkInk)
                }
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
                .disabled(tutorialStep != nil && tutorialStep != .sheet)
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

    private var statusOverlay: some View {
        CharacterStatusOverlay(
            characterName: "\(character.firstName) \(character.lastName)",
            country: character.country,
            portrait: protagonistPortrait,
            close: {
                withAnimation { showingStatusPanel = false }
            },
            openCharacterSheet: {
                showingStatusPanel = false
                showingCharacterSheet = true
            }
        ) {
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
                        value: weather.condition.italianName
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

                informationRow("CONDIZIONE", value: currentCondition.italianName)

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
            // La prima fiamma resta disponibile mentre si imparano caccia e cucina.
            if let tutorialStep, tutorialStep.chapter == .hunt || tutorialStep == .water || tutorialStep == .cook { continue }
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
            if tutorialStep == .rest { tutorialStep = .wake }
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

    // Alcuni vecchi salvataggi precedono l’equipaggiamento iniziale o usano una ricetta diversa.
    private func restoreTutorialProgress() {
        guard let campService, let step = tutorialStep else { return }
        switch step {
        case .practice where campService.rifleRoundCount < 2:
            tutorialStep = .hunt
        case .water where campService.waterskinWaterMilliliters >= 1_000:
            tutorialStep = .cook
        case .decant where !campService.potHotspotObjects().contains(where: { $0.customProperties["waterMilliliters"] != nil }):
            tutorialStep = .cargo
        case .deposit, .recover:
            if campService.objects(in: .supplies).contains(where: { $0.customProperties["campObjectKey"] == "meal_venison_broth" }) {
                tutorialStep = .recover
            } else if step == .recover {
                tutorialStep = .stowAxe
            }
        case .map, .route:
            if character.hasMessengerLetter && savedLocation == .idle {
                tutorialStep = .mission
            } else if travel.destination == nil {
                tutorialStep = .map
            }
        default: break
        }
    }

    private func restoreSavedLocation() {
        // Il registro può già contenere il trasferimento della tenda se l’app si è
        // chiusa prima della scrittura del checkpoint dell’ultimo gesto.
        if savedLocation == .dismantling, campService?.hasTentInHorseSaddle == true {
            if tutorialStep == .pack { tutorialStep = .map }
            persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0)
        } else if savedLocation == .settingUp,
                  campService?.object(withCampObjectKey: "camp_tent")?.location.kind == .onGround {
            persistCheckpoint(location: .camp, phaseIndex: 0, actionProgress: 0)
        }
        switch savedLocation {
        case .camp:
            if tutorialStep?.requiresTravelScene == true {
                tutorialStep = nil
                persistCheckpoint()
            }
        case .idle:
            showsIdleSceneArtwork = true
            isIdleScenePresented = true
        case .dismantling:
            isCampDismantlingPresented = true
        case .settingUp:
            isIdleScenePresented = true
        }
    }

    private var horseCareStatus: HorseCareStatus {
        campService?.horseCareStatus ?? HorseCareStatus(feed: 0, water: 0, condition: 0, coat: 0, hooves: 0, tack: 0, trust: 0)
    }

    private var horseFeedOptions: [WorldObject] {
        guard let campService else { return [] }
        let supplies = campService.horseFeedSupplies
        return savedLocation == .camp ? supplies : supplies.filter { $0.location.kind != .onGround }
    }

    private var horseWaterOptions: [WorldObject] { campService?.horseWaterSupplies ?? [] }

    private var carriedHorseItems: [WorldObject] {
        guard let campService else { return [] }
        return campService.inventoryObjects().filter { campService.isCarried($0) }
    }

    private var horseSaddlebags: [WorldObject] { campService?.horseSaddlebags ?? [] }

    private var horseSaddlebagContents: [UUID: [WorldObject]] {
        guard let campService else { return [:] }
        return Dictionary(uniqueKeysWithValues: horseSaddlebags.map { ($0.id, campService.containerContents(of: $0.id)) })
    }

    private var trailStatus: TrailStatus {
        let weather = currentWeather.map { "\($0.condition.italianName) · \(Int($0.temperatureCelsius)) °C" } ?? "—"
        return TrailStatus(
            time: currentDate.formatted(Date.FormatStyle(timeZone: .gmt).day().month(.abbreviated)) + " · " + CampClockLabel.timeString(currentDate), weather: weather,
            sky: currentWeather?.condition ?? .clear, night: world?.timeSimulation.clock.isNight ?? false,
            hydration: Int(hydration), energy: Int(energy), fatigue: Int(fatigue),
            water: Int(campService?.waterskinWaterMilliliters ?? 0),
            horse: campService?.horseStatus ?? (0, 0, 0), condition: currentCondition, date: currentDate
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
            if tutorialStep == .map, let id {
                guard travel.destinationID == id, travel.journal != nil else {
                    throw CampWorldInteractionError.objectNotAvailable
                }
                tutorialStep = .route
            }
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
                if let reason = trailStatus.travelStopReason {
                    throw TravelNeedsRestError(reason: reason)
                }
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
            if case .ride(_, .advance) = action, travel.journal?.aboardFerry != true {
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

    private func performHorseCareAction(_ action: HorseCareAction) throws -> String {
        guard let campService, let simulation else { throw CampWorldInteractionError.objectNotAvailable }
        let result: String
        switch action {
        case .brushCoat:
            try campService.improveHorseCare(.coat)
            result = "Passata completata sul mantello."
        case .brushMane:
            try campService.improveHorseCare(.mane)
            result = "Passata completata. Hai sciolto i nodi senza tirare."
        case .pickHoof:
            try campService.improveHorseCare(.hoof)
            result = "Lo zoccolo è pulito e la ferratura controllata."
        case .feed(let objectID):
            guard let horseID = campService.horseObjectID else { throw CampWorldInteractionError.objectNotAvailable }
            try campService.careForHorse(using: objectID, targeting: horseID)
            result = "Razione consumata dalle provviste selezionate."
        case .water(let objectID):
            guard let horseID = campService.horseObjectID else { throw CampWorldInteractionError.objectNotAvailable }
            try campService.waterHorse(using: objectID, targeting: horseID)
            result = "Acqua versata. L’eventuale residuo è rimasto nel contenitore."
        case .cleanTack:
            try campService.improveHorseCare(.tack)
            result = "Sella, sottopancia e redini sono stati controllati."
        case .calm:
            try campService.improveHorseCare(.calm)
            result = "Il cavallo si è calmato e si fida di più della tua presenza."
        case .rest:
            simulation.setActivity(.resting)
            defer { simulation.setActivity(selectedActivity) }
            guard try simulation.advanceHours(0.5, recovery: .resting) != nil else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            try campService.advanceHorse(hours: 0.5)
            try campService.improveHorseCare(.rest)
            bodyCleanliness = max(0, bodyCleanliness - 0.25)
            result = "Mezz’ora di quiete è passata. Il cavallo è riposato e il tempo è avanzato."
        }
        interactionRevision += 1
        refreshDisplay()
        saveCharacter()
        return result
    }

    private func storeInHorseSaddlebag(_ objectID: UUID, _ bagID: UUID) throws -> String {
        guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
        try campService.storeInContainer(objectID: objectID, containerID: bagID, compartment: "unico")
        interactionRevision += 1
        saveCharacter()
        return "Oggetto riposto nella bisaccia del cavallo."
    }

    private func retrieveFromHorseSaddlebag(_ objectID: UUID) throws -> String {
        guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
        if try campService.storeRetrievedObjectInPersonContainerIfPossible(objectID: objectID) {
            interactionRevision += 1
            saveCharacter()
            return "Oggetto trasferito nello zaino o nella bisaccia personale."
        }
        _ = try campService.retrieveFromContainer(objectID: objectID)
        interactionRevision += 1
        saveCharacter()
        return "Oggetto preso in mano."
    }

    private func persistCheckpoint(
        location: GameSessionLocation? = nil,
        phaseIndex: Int? = nil,
        actionProgress: Int? = nil
    ) {
        if let location {
            savedLocation = location
            // Le lezioni della mappa e del diario non hanno comandi nella radura.
            if location == .camp && tutorialStep?.requiresTravelScene == true {
                tutorialStep = nil
            }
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
                tutorialStep: tutorialStep?.rawValue,
                travel: travel,
                ranchProgress: ranchProgress,
                departureSequenceCompleted: departureSequenceCompleted
            )
        )
        PlayerCharacterStore.didSaveCheckpoint()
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
        CircularStatusMetric(
            title: title,
            value: value,
            icon: icon,
            inverse: inverse,
            valueDescription: valueDescription
        )
    }

    private func stopAutomaticTutorial() {
        automaticTutorial = false
        if savedLocation == .idle {
            showsIdleSceneArtwork = true
            isIdleScenePresented = true
            return
        }
        if let step = tutorialStep {
            showingTentInterior = step.insideTent
            tentActionsOpen = step == .exit || step == .wake
        }
    }

    @MainActor
    private func runAutomaticTutorial() async {
        while automaticTutorial, let step = tutorialStep {
            do {
                try await Task.sleep(for: .milliseconds(500))
                guard automaticTutorial, scenePhase == .active, tutorialStep == step else { continue }
                try performAutomaticStep(step)
                interactionRevision += 1
                saveCharacter()
                if errorMessage != nil {
                    stopAutomaticTutorial()
                    return
                }
            } catch is CancellationError {
                return
            } catch {
                stopAutomaticTutorial()
                errorMessage = "\(tutorialLesson(step).title) — \(error.localizedDescription)"
                return
            }
        }
    }

    private func performAutomaticStep(_ step: TutorialStep) throws {
        guard let campService, let campfire else { throw CampWorldInteractionError.objectNotAvailable }
        let unavailable = CampWorldInteractionError.objectNotAvailable
        func collect(_ item: WorldObject) throws {
            guard item.location.kind == .onGround else { return }
            if let position = item.location.worldPosition {
                campService.characterController.move(to: position)
            }
            if try !campService.storeGroundObjectInPersonContainerIfPossible(objectID: item.id) {
                try campService.pickUp(objectID: item.id)
            }
        }

        // Le attività modificano gli stessi oggetti della modalità manuale.
        // Le lezioni di sola consultazione non richiedono l’apertura dei pannelli.
        switch step {
        case .wood:
            tutorialStep = .axe
        case .axe:
            guard let axe = campService.object(withCampObjectKey: "camp_axe") else { throw unavailable }
            try collect(axe)
            if campService.woodLogsInWoodHotspot().isEmpty {
                _ = try campService.grantWoodcuttingReward()
            }
            tutorialStep = .split
        case .split:
            guard let log = campService.woodLogsInWoodHotspot().first,
                  let axe = campService.object(withCampObjectKey: "camp_axe") else { throw unavailable }
            _ = try campService.completeWoodcuttingMinigame(logID: log.id, using: axe.id)
            tutorialStep = .fire
        case .fire:
            for key in tutorialFireNeeds.missing {
                let materials = campService.inventoryObjectsForFireHotspot() + campService.objects(in: .wood)
                guard let item = materials.first(where: {
                    $0.customProperties["campObjectKey"] == key && $0.customProperties["inspectionPointID"] == nil
                }) else { throw unavailable }
                try collect(item)
                try campService.depositAtFireHotspot(objectID: item.id)
            }
            let items = campService.fireHotspotObjects()
            guard let leaves = items.first(where: { $0.customProperties["campObjectKey"] == "dry_leaves" })
            else { throw unavailable }
            let fuel = items.filter { $0.customProperties["campObjectKey"] == "chopped_firewood" }
            try campService.igniteCampfire(using: leaves.id, fuelIDs: fuel.map(\.id), campfire: campfire)
            tutorialStep = .rifle
        case .rifle:
            guard let rifle = campService.object(withCampObjectKey: "camp_rifle") else { throw unavailable }
            try collect(rifle)
            tutorialStep = try campService.loadRifle() > 1 ? .practice : .hunt
        case .practice:
            _ = try campService.fireRifle()
            tutorialStep = .hunt
        case .hunt:
            _ = try campService.grantHuntingReward(quantity: 1)
            tutorialStep = .water
        case .water:
            if campService.waterskinWaterMilliliters < 1_000 {
                try campService.fillWaterskinFromCreek()
            }
            tutorialStep = .cook
        case .cook:
            guard let water = campService.waterskinWaterObject,
                  let meat = campService.inventoryObjectsForPot().first(where: {
                      $0.customProperties["campObjectKey"] == "hunted_meat"
                  }) else { throw unavailable }
            try campService.depositInPot(objectID: water.id)
            try campService.depositInPot(objectID: meat.id)
            try campService.cookInPot(recipeID: "venison_broth", campfire: campfire, cookingLevel: cookingLevel)
            tutorialStep = .decant
        case .decant:
            if let water = campService.potHotspotObjects().first(where: { $0.customProperties["waterMilliliters"] != nil }) {
                _ = try campService.retrieveFromPot(objectID: water.id)
            }
            tutorialStep = .cargo
        case .cargo:
            tutorialStep = .groom
        case .groom:
            try campService.improveHorseCare(.coat)
            tutorialStep = .deposit
        case .deposit:
            if let broth = campService.inventoryObjects().first(where: { $0.customProperties["campObjectKey"] == "meal_venison_broth" }) {
                try campService.depositInSupplies(objectID: broth.id)
                tutorialStep = .recover
            } else {
                tutorialStep = .stowAxe
            }
        case .recover:
            guard let broth = campService.objects(in: .supplies).first(where: { $0.customProperties["campObjectKey"] == "meal_venison_broth" }) else { throw unavailable }
            try collect(broth)
            tutorialStep = .stowAxe
        case .stowAxe:
            guard let axe = campService.object(withCampObjectKey: "camp_axe"),
                  try campService.dropAtOriginalWoodPosition(objectID: axe.id) else { throw unavailable }
            tutorialStep = .tent
        case .tent:
            tutorialStep = .chest
        case .chest:
            guard let chest = campService.object(withCampObjectKey: "tent_chest"),
                  let item = campService.object(withCampObjectKey: "starter_hat"),
                  item.location.kind == .onBody else { throw unavailable }
            try campService.storeInContainer(objectID: item.id, containerID: chest.id, compartment: "unico")
            tutorialStep = .inventory
        case .inventory: tutorialStep = .exit
        case .exit: tutorialStep = .thoughts
        case .thoughts: tutorialStep = .status
        case .status: tutorialStep = .sheet
        case .sheet: tutorialStep = .rest
        case .rest:
            advanceTime(hours: 1, recovery: .resting)
        case .wake: tutorialStep = .pack
        case .pack:
            try campService.packCampTentForTravel()
            tutorialStep = .map
            persistCheckpoint(location: .idle, phaseIndex: 0, actionProgress: 0)
        case .map:
            let choices = travel.visibleMarkers.filter { !$0.isExpansionLocked && $0.coordinate != travel.position }
            if let target = choices.min(by: { travel.kilometers(to: $0.coordinate) < travel.kilometers(to: $1.coordinate) }) {
                _ = try performTravelAction(.plan(target.id))
                automaticDeparture = true
            }
            automaticTutorial = false
            showsIdleSceneArtwork = true
            isIdleScenePresented = true
        case .route, .mission:
            automaticTutorial = false
        }
    }

    private func dismissWelcome(startTutorial: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            tutorialStep = startTutorial ? .wood : nil
            isWelcomeMessagePresented = false
        }
        persistCheckpoint()
    }

    private var welcomeMessageOverlay: some View {
        TutorialWelcomeView(artwork: campsiteArtworkName, name: character.firstName, choose: dismissWelcome)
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
        scenePhase == .active && !isWelcomeMessagePresented && (tutorialStep.map { $0.number > TutorialStep.thoughts.number } ?? true)
            && !showingStatusPanel && !showingCharacterSheet && !showingInventorySheet && !showingTentInterior
            && !showingTentChest && selectedGroundDeposit == nil && activeMinigame == nil && !isCampDismantlingPresented
            && !isIdleScenePresented
    }

    private var canDisplayCharacterThought: Bool {
        !isWelcomeMessagePresented && (tutorialStep.map { $0.number >= TutorialStep.thoughts.number } ?? true)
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
                        if tutorialStep == .inventory {
                            Label("Cerca un oggetto per nome o posizione. Toccalo per vedere le azioni disponibili, poi premi «Chiudi».", systemImage: "magnifyingglass")
                                .font(.system(.subheadline, design: .serif).bold())
                                .padding().foregroundStyle(parchmentLight)
                                .frame(maxWidth: .infinity).background(darkInk)
                        }
                        CharacterInventoryView(
                            campService: campService,
                            canDepositInSupplies: true,
                            character: character,
                            onBatchTransfer: completeInventoryAction,
                            includesTentChest: true,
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
                            onReturnToOriginalPosition: returnEquipmentToOrigin,
                            opensChest: opensInventoryAtChest,
                            onTakeFromChest: retrieveFromTentChest
                        )
                        .padding(GameLayout.margin)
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
                .frame(maxWidth: 650, maxHeight: geometry.size.height * 0.94)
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
                Button {
                    if tutorialStep != nil {
                        showingTentChest = true
                    } else {
                        opensInventoryAtChest = true
                        showingInventorySheet = true
                    }
                } label: {
                    Image(systemName: "archivebox.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(tutorialStep?.chestLesson == true ? darkInk : parchmentLight)
                        .frame(width: 37, height: 37)
                        .background(tutorialStep?.chestLesson == true ? tutorialGold : darkInk.opacity(0.88), in: Circle())
                        .overlay(Circle().stroke(gold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep != nil && tutorialStep?.chestLesson != true)
                .opacity(tutorialStep != nil && tutorialStep?.chestLesson != true ? 0.35 : 1)
                .position(
                    x: geometry.size.width * 0.25,
                    y: geometry.size.height * 0.69
                )
                .accessibilityLabel("Apri il baule della tenda")

                Button {
                    opensInventoryAtChest = false
                    showingInventorySheet = true
                } label: {
                    Image(systemName: "backpack.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(tutorialStep?.inventoryLesson == true ? darkInk : parchmentLight)
                        .frame(width: 37, height: 37)
                        .background(tutorialStep?.inventoryLesson == true ? tutorialGold : darkInk.opacity(0.88), in: Circle())
                        .overlay(Circle().stroke(gold, lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
                }
                .buttonStyle(.plain)
                .disabled(tutorialStep != nil && tutorialStep?.inventoryLesson != true)
                .opacity(tutorialStep != nil && tutorialStep?.inventoryLesson != true ? 0.35 : 1)
                .position(
                    x: geometry.size.width * 0.70,
                    y: geometry.size.height * 0.73
                )
                .accessibilityLabel("Apri l'inventario dallo zaino nella tenda")
                if let tutorialStep, !showingTentChest && !showingInventorySheet {
                    guide(tutorialStep)
                        .frame(maxWidth: 520)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, geometry.safeAreaInsets.top + 6)
                }
                VStack(spacing: 8) {
                    Button {
                        tentActionsOpen.toggle()
                    } label: {
                        Label("AZIONI DELLA TENDA", systemImage: tentActionsOpen ? "chevron.down" : "chevron.up")
                            .font(.system(.subheadline, design: .serif).bold())
                            .foregroundStyle(gold)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityValue(tentActionsOpen ? "Aperta" : "Chiusa")
                    if tentActionsOpen {
                        ScrollView {
                            VStack(spacing: 8) {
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
                                actionButton("RIPOSA · 1 ORA", lessons: [.rest]) {
                                    pendingTentRestAction = .rest
                                }
                                actionButton("ESCI DALLA TENDA", lessons: [.exit, .wake]) { showingTentInterior = false }
                            }
                        }
                        .frame(height: min(185, geometry.size.height * 0.52))
                    }
                }
                .padding(.horizontal, GameLayout.inset)
                .padding(.bottom, max(22, geometry.safeAreaInsets.bottom))
                .background(.black.opacity(0.82))
                .overlay(alignment: .top) { Rectangle().fill(gold).frame(height: 1) }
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
            if tutorialStep == .axe { tutorialStep = .split }
            interactionMessage = "Un ciocco e le foglie secche sono nella catasta."
        case .camp:
            guard let logID = activeWoodLogID else { throw CampWorldInteractionError.objectNotAvailable }
            _ = try campService.completeWoodcuttingMinigame(logID: logID, using: axe.id)
            if tutorialStep == .split { tutorialStep = .fire }
            activeWoodLogID = campService.woodLogsInWoodHotspot().first?.id
            interactionMessage = "Hai ottenuto 2 unità di legna tagliata."
        }

        interactionRevision += 1
        errorMessage = nil
        saveCharacter()
        return mode == .camp && activeWoodLogID != nil && tutorialStep == nil
    }

    private func startRifleActivity(practice: Bool) {
        guard let campService, let world else { return }
        guard practice || tutorialStep != nil || campService.huntingWait(at: world.currentDate) == 0 else { return }
        do {
            let rounds = try campService.loadRifle()
            interactionRevision += 1
            saveCharacter()
            activeMinigame = practice ? .riflePractice(rounds, guided: tutorialStep == .practice) : .hunting(rounds)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func recordHunt() throws {
        guard tutorialStep == nil else { return }
        guard let campService, let world else { throw CampWorldInteractionError.objectNotAvailable }
        try campService.recordHunt(at: world.currentDate)
        interactionRevision += 1
        saveCharacter()
    }

    private func fireRifle() throws -> Int {
        guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
        let remaining = try campService.fireRifle()
        if tutorialStep == .practice { tutorialStep = .hunt }
        interactionRevision += 1
        saveCharacter()
        return remaining
    }

    private func finishHuntingMinigame(quantity: Int) throws {
        if quantity > 0 {
            guard let campService else { throw CampWorldInteractionError.objectNotAvailable }
            _ = try campService.grantHuntingReward(quantity: quantity)
            if tutorialStep == .hunt { tutorialStep = .water }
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
        lessons: [TutorialStep] = [],
        action: @escaping () -> Void
    ) -> some View {
        let allowed = tutorialStep.map(lessons.contains) ?? true
        return Button(action: action) {
            Text(title)
                .font(.system(.caption, design: .serif, weight: .bold))
                .tracking(0.6)
                .multilineTextAlignment(.center)
                .foregroundStyle(allowed ? parchmentLight : darkInk.opacity(0.8))
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(allowed ? darkInk : darkInk.opacity(0.09))
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(gold, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .overlay {
            if tutorialStep != nil && allowed {
                RoundedRectangle(cornerRadius: 5).stroke(tutorialGold, lineWidth: 3).allowsHitTesting(false)
            }
        }
        .disabled(!allowed)

    }

}

private struct CampMinigameScreen: View {
    let portrait: String
    let route: CampMinigameRoute
    let onClose: () -> Void
    let onCompleteFireIgnition: (WorldObject) -> Void
    let onCompleteWaterCollection: () throws -> String

    @Environment(\.scenePhase) private var scenePhase
    @State private var arriving = true
    @State private var result: String?
    @State private var hint = "Tieni premuta l’imboccatura cerchiata per riempire l’otre."

    @Environment(GameSettings.self) private var settings
    @State private var waterFillProgress = 0.0
    @State private var isHoldingWaterButton = false
    @State private var waterFillTask: Task<Void, Never>?
    @State private var lastWaterHapticStep = 0

    @MainActor
    private func startWaterCollection() {
        guard result == nil, waterFillTask == nil, waterFillProgress < 1 else { return }
        hint = "L’acqua entra nell’otre…"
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

            waterFillTask = nil
            isHoldingWaterButton = false
            do {
                result = try onCompleteWaterCollection()
                HapticManager.shared.waterCollectionCompleted(settings: settings)
            } catch {
                waterFillProgress = 0
                lastWaterHapticStep = 0
                hint = error.localizedDescription + " Controlla l’otre e riprova."
            }
        }
    }

    @MainActor
    private func stopWaterCollection() {
        if isHoldingWaterButton {
            hint = "Hai sollevato l’otre. Premi di nuovo sul cerchio per continuare."
        }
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
        VStack(spacing: 12) {
            if arriving {
                CampLoadingCard(
                    artwork: "CreekArrival", heading: "AL TORRENTE",
                    story: "Il sentiero scende tra i pini. Tra due rocce la corrente rallenta."
                )
                .task {
                    do { try await Task.sleep(for: .seconds(3)) } catch { return }
                    arriving = false
                }
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        HStack {
                            Image(portrait).resizable().scaledToFill()
                                .frame(width: 50, height: 50).clipShape(Circle())
                                .accessibilityHidden(true)
                            VStack(alignment: .leading) {
                                Text("FRONTIERA · 1827").font(.caption.bold()).tracking(2)
                                Text(result == nil ? "Riempi l’otre" : "Otre pieno")
                                    .font(.system(.title2, design: .serif).bold())
                            }
                        }
                        if let result {
                            Image("CreekReturn").resizable().scaledToFit()
                            Text(result).bold()
                            Text("Il tappo è ben saldo. Al campo, fai bollire l’acqua prima di berla.")
                        } else {
                            Text(hint).fixedSize(horizontal: false, vertical: true)
                            Image(portrait == "FemaleCharacterBase" ? "CreekFillFemale" : "CreekFill")
                                .resizable().scaledToFit()
                                .overlay {
                                    GeometryReader { proxy in
                                        Circle()
                                            .stroke(.white, lineWidth: 3)
                                            .background(.black.opacity(0.35), in: Circle())
                                            .overlay { Image(systemName: "drop.fill").foregroundStyle(.white) }
                                            .frame(width: 68, height: 68)
                                            .contentShape(Circle())
                                            .gesture(DragGesture(minimumDistance: 0)
                                                .onChanged { _ in startWaterCollection() }
                                                .onEnded { _ in stopWaterCollection() })
                                            .accessibilityElement()
                                            .accessibilityLabel("Riempi l’otre")
                                            .accessibilityAddTraits(.isButton)
                                            .accessibilityAction { startWaterCollection() }
                                            .position(x: proxy.size.width * 0.34, y: proxy.size.height * 0.60)
                                    }
                                }
                            ProgressView(value: waterFillProgress).tint(.cyan)
                            Text(waterFillProgress, format: .percent.precision(.fractionLength(0)))
                                .monospacedDigit()
                        }
                    }
                    .frame(maxWidth: 480)
                    .frame(maxWidth: .infinity)
                }
            }
            Button {
                stopWaterCollection()
                onClose()
            } label: {
                Label(result == nil ? "Annulla e rientra" : "Rientra al campo", systemImage: "tent.fill")
                    .frame(minHeight: 44)
            }
        }
        .font(.system(.body, design: .serif))
        .multilineTextAlignment(.center)
        .foregroundStyle(Color(red: 0.96, green: 0.87, blue: 0.69))
        .padding()
        .background(Color(red: 0.10, green: 0.08, blue: 0.06).ignoresSafeArea())
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { stopWaterCollection() }
        }
        .onDisappear { stopWaterCollection() }
    }
}

private extension Duration {
    var timeInterval: Double {
        Double(components.seconds) + Double(components.attoseconds) / 1e18
    }
}

#Preview("Accampamento") {
    GameSessionView.campPreview()
}

#Preview("Primi passi") {
    GameSessionView.campPreview(step: .wood)
}

extension GameSessionView {
    fileprivate static func campPreview(step: TutorialStep? = nil) -> some View {
        var session = GameSessionView(character: PlayerCharacter(
            firstName: "John", lastName: "Morgan", gender: "male", origin: "northAmerica",
            country: "Stati Uniti", skinColor: "Medio-chiara", eyeColor: "Marrone",
            hairColor: "Castano scuro", attributes: [:], abilities: [:]
        ), onExit: {})
        session._tutorialStep = State(initialValue: step)
        return GeometryReader { proxy in
            ZStack {
                session.background
                session.guidedCamp(size: proxy.size)
            }
        }
        .preferredColorScheme(.dark)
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
    private let gold = FrontierPalette.gold

    var body: some View {
        GeometryReader { geometry in
            let cardHeight = min(geometry.size.height * 0.9, 860)
            let cardWidth = min(max(0, geometry.size.width - 20), min(cardHeight * 0.67, 460))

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
