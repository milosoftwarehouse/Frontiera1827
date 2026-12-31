import SwiftUI
import UIKit

private struct TravelMapMarkerButton: View {
    let marker: TravelMapMarker
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        isSelected
                            ? Color(red: 0.72, green: 0.24, blue: 0.12) : Color(red: 0.95, green: 0.84, blue: 0.61)
                    )
                    .frame(
                        width: isSelected ? 19 : (marker.isExpansionLocked ? 18 : 13),
                        height: isSelected ? 19 : (marker.isExpansionLocked ? 18 : 13)
                    )
                    .overlay(Circle().stroke(Color(red: 0.19, green: 0.12, blue: 0.07), lineWidth: 2))
                    .shadow(color: .black.opacity(0.75), radius: 3, y: 1)

                if marker.isExpansionLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8, weight: .black))
                        .foregroundStyle(Color(red: 0.19, green: 0.12, blue: 0.07))
                }
            }
            .frame(width: 40, height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            marker.isExpansionLocked ? "\(marker.id), area bloccata per espansione" : "Vai a \(marker.id)")
    }
}

private struct TravelMapView: View {
    let travel: TravelState
    let status: TrailStatus
    let guidedMap: Bool
    let hasDragged: Bool
    let hasSelected: Bool
    @Binding var showsDepartureWelcome: Bool
    let onPlan: (String) -> Void
    let onClose: () -> Void
    let onMarkerSelected: () -> Void
    let onMapDragged: () -> Void

    @Environment(GameSettings.self) private var settings

    @State private var showingList = false
    @State private var showingNativeMessage = false
    @State private var showingNativeStories = false
    @State private var mapOffset: CGSize = .zero
    @State private var dragStartOffset: CGSize = .zero
    @State private var zoomScale: CGFloat = 3.2
    @State private var selectedMarkerID: String?
    @State private var routes: [String: [CGPoint]] = [:]

    private var currentPosition: CGPoint { travel.position }
    private let markerZoom: CGFloat = 3.8
    private let parchment = Color(red: 0.91, green: 0.82, blue: 0.64)
    private let ink = Color(red: 0.16, green: 0.11, blue: 0.07)


    var body: some View {
        GeometryReader { geometry in
            let sourceSize = UIImage(named: "CountyMapGenerated")?.size ?? CGSize(width: 1, height: 1)
            let fitScale = min(geometry.size.width / sourceSize.width, geometry.size.height / sourceSize.height)
            let fittedMapSize = CGSize(width: sourceSize.width * fitScale, height: sourceSize.height * fitScale)

            ZStack {
                Color(red: 0.12, green: 0.09, blue: 0.06)
                    .ignoresSafeArea()

                Image("CountyMapGenerated")
                    .resizable()
                    .frame(width: fittedMapSize.width, height: fittedMapSize.height)
                    .scaleEffect(zoomScale)
                    .offset(mapOffset)
                    .gesture(
                        DragGesture(minimumDistance: 4)
                            .onChanged { value in
                                let proposed = CGSize(
                                    width: dragStartOffset.width + value.translation.width,
                                    height: dragStartOffset.height + value.translation.height
                                )
                                mapOffset = clampedOffset(
                                    proposed, viewport: geometry.size, mapSize: fittedMapSize, zoom: zoomScale)
                            }
                            .onEnded { value in
                                dragStartOffset = mapOffset
                                if hypot(value.translation.width, value.translation.height) >= 12 {
                                    onMapDragged()
                                }
                            }
                    )

                if let target = travel.visibleMarkers.first(where: { $0.id == selectedMarkerID }) ?? travel.destination,
                    !target.isExpansionLocked {
                    let route = routes[target.id] ?? []
                    Path { path in
                        path.addLines(route.map {
                            screenPosition(for: $0, viewport: geometry.size, mapSize: fittedMapSize)
                        })
                    }
                    .stroke(Color(red: 0.62, green: 0.08, blue: 0.03),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .allowsHitTesting(false)
                }

                ForEach(travel.visibleMarkers) { marker in
                    TravelMapMarkerButton(
                        marker: marker,
                        isSelected: selectedMarkerID == marker.id
                    ) {
                        select(marker, viewport: geometry.size, mapSize: fittedMapSize)
                    }
                    .position(screenPosition(for: marker.coordinate, viewport: geometry.size, mapSize: fittedMapSize))
                }

                Button {
                    selectedMarkerID = nil
                    center(on: currentPosition, zoom: zoomScale, viewport: geometry.size, mapSize: fittedMapSize)
                } label: {
                    Image(systemName: "location.north.fill")
                        .font(.system(size: 16, weight: .black))
                        .foregroundStyle(ink)
                        .frame(width: 38, height: 38)
                        .background(parchment, in: Circle())
                        .overlay(Circle().stroke(ink, lineWidth: 2))
                        .shadow(color: .black.opacity(0.8), radius: 5, y: 2)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Centra sulla posizione attuale")
                .position(screenPosition(for: currentPosition, viewport: geometry.size, mapSize: fittedMapSize))

                VStack {
                    HStack {
                        Button { showingList = true } label: {
                            Label("Località", systemImage: "magnifyingglass")
                                .font(.subheadline.bold()).padding(12)
                                .foregroundStyle(TrailPalette.paper).background(TrailPalette.pine, in: Capsule())
                        }
                        .sheet(isPresented: $showingList) {
                            TrailDestinationList(markers: travel.visibleMarkers, routes: routes) { marker in
                                select(marker, viewport: geometry.size, mapSize: fittedMapSize)
                            }
                        }
                        Spacer()
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(parchment)
                                .padding(12)
                                .background(ink.opacity(0.92), in: Circle())
                                .overlay(Circle().stroke(parchment.opacity(0.75), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Chiudi la mappa")
                    }
                    .padding(18)

                    if guidedMap {
                        Label(!hasDragged ? "Trascina la carta con un dito." :
                                !hasSelected ? "Tocca un luogo senza lucchetto o usa Località." :
                                "Controlla distanza e durata, poi premi Imposta meta.",
                              systemImage: !hasDragged ? "hand.draw" : !hasSelected ? "mappin" : "checkmark.circle.fill")
                            .font(.system(.subheadline, design: .serif).bold())
                            .padding(10).foregroundStyle(ink)
                            .background(parchment, in: RoundedRectangle(cornerRadius: 10))
                            .padding(.horizontal).allowsHitTesting(false)
                    }
                    Spacer()

                    HStack {
                        Spacer()
                        Button {
                            selectedMarkerID = nil
                            center(on: currentPosition, zoom: zoomScale, viewport: geometry.size, mapSize: fittedMapSize)
                        } label: {
                            Image(systemName: "location.fill").frame(width: 46, height: 46)
                                .foregroundStyle(ink).background(parchment, in: Circle())
                        }
                        .accessibilityLabel("Centra la mappa sulla posizione attuale")
                    }
                    .padding(.horizontal)
                    if let marker = travel.visibleMarkers.first(where: { $0.id == selectedMarkerID }) {
                        TrailRouteCard(marker: marker, status: status, route: routes[marker.id] ?? [],
                                       minutes: travel.minutes(to: marker.coordinate), canPlan: !guidedMap || hasDragged,
                                       plan: { onPlan(marker.id) }, close: { selectedMarkerID = nil })
                            .frame(maxWidth: 520).padding(12)
                    } else if !guidedMap {
                        Text("Tocca una località per tracciare il percorso")
                            .font(.subheadline.bold()).padding(14).foregroundStyle(TrailPalette.paper)
                            .background(TrailPalette.pine, in: Capsule()).padding(.bottom)
                            .allowsHitTesting(false)
                    }
                }

                if showingNativeMessage {
                    NativeOriginInformationDialog(
                        gold: Color(red: 0.88, green: 0.73, blue: 0.48),
                        onDismiss: {
                            withAnimation(.easeInOut(duration: 0.22)) {
                                showingNativeMessage = false
                            }
                        },
                        onOpenStory: {
                            HapticManager.shared.buttonTap(settings: settings)
                            withAnimation(.easeInOut(duration: 0.22)) {
                                showingNativeMessage = false
                                showingNativeStories = true
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(2)
                }

                if showingNativeStories {
                    NativeStorySelectionView {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showingNativeStories = false
                        }
                    }
                    .transition(.opacity)
                    .zIndex(3)
                }

                if showsDepartureWelcome {
                    DepartureWelcomeOverlay {
                        withAnimation(.easeOut(duration: 0.22)) {
                            showsDepartureWelcome = false
                        }
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(4)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
            .onAppear {
                routes = Dictionary(uniqueKeysWithValues: travel.visibleMarkers.filter { !$0.isExpansionLocked }.map {
                    ($0.id, travel.route(to: $0.coordinate))
                })
                selectedMarkerID = travel.destination?.id
                center(on: currentPosition, zoom: zoomScale, viewport: geometry.size, mapSize: fittedMapSize)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func select(_ marker: TravelMapMarker, viewport: CGSize, mapSize: CGSize) {
        selectedMarkerID = marker.id
        if let route = routes[marker.id], route.count > 1 {
            let bounds = route.reduce(CGRect(origin: currentPosition, size: .zero)) {
                $0.union(CGRect(origin: $1, size: .zero))
            }
            let scaleX = viewport.width * 0.80 / max(1, bounds.width * mapSize.width)
            let scaleY = viewport.height * 0.58 / max(1, bounds.height * mapSize.height)
            center(on: CGPoint(x: bounds.midX, y: bounds.midY), zoom: min(markerZoom, scaleX, scaleY),
                   viewport: viewport, mapSize: mapSize)
        } else {
            center(on: marker.coordinate, zoom: markerZoom, viewport: viewport, mapSize: mapSize)
        }
        if marker.isExpansionLocked {
            withAnimation(.easeInOut(duration: 0.25)) { showingNativeMessage = true }
        } else if marker.coordinate != currentPosition {
            onMarkerSelected()
        }
    }

    private func screenPosition(for point: CGPoint, viewport: CGSize, mapSize: CGSize) -> CGPoint {
        CGPoint(
            x: viewport.width / 2 + (point.x - 0.5) * mapSize.width * zoomScale + mapOffset.width,
            y: viewport.height / 2 + (point.y - 0.5) * mapSize.height * zoomScale + mapOffset.height
        )
    }

    private func center(on point: CGPoint, zoom: CGFloat, viewport: CGSize, mapSize: CGSize) {
        let proposedOffset = CGSize(
            width: -(point.x - 0.5) * mapSize.width * zoom,
            height: -(point.y - 0.5) * mapSize.height * zoom
        )
        let adjustedOffset = clampedOffset(proposedOffset, viewport: viewport, mapSize: mapSize, zoom: zoom)
        withAnimation(.easeInOut(duration: 0.45)) {
            zoomScale = zoom
            mapOffset = adjustedOffset
            dragStartOffset = adjustedOffset
        }
    }

    private func clampedOffset(_ offset: CGSize, viewport: CGSize, mapSize: CGSize, zoom: CGFloat) -> CGSize {
        let maxX = max(0, (mapSize.width * zoom - viewport.width) / 2)
        let maxY = max(0, (mapSize.height * zoom - viewport.height) / 2)
        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }
}

/// Gestisce la sosta tra due accampamenti e la scelta della destinazione sulla mappa.
struct IdleSceneView<Portrait: View, Clearing: View>: View {
    private let clearingScene: (@escaping () -> Void, @escaping () -> Void, @escaping () -> Void) -> Clearing
    let playerPortrait: Portrait
    let isFemaleCharacter: Bool
    @State private var actionArt: TravelArtwork?

    let travel: TravelState
    let status: TrailStatus
    let perform: (TravelAction) throws -> String
    let advanceJourney: (Int, JourneyStep) throws -> (Journey, TrailStatus)
    let onJourneyAdvancingChanged: (Bool) -> Void
    let horseCareStatus: HorseCareStatus
    let horseFeedOptions: [WorldObject]
    let horseWaterOptions: [WorldObject]
    let carriedHorseItems: [WorldObject]
    let horseSaddlebags: [WorldObject]
    let horseSaddlebagContents: [UUID: [WorldObject]]
    let onHorseCareAction: (HorseCareAction) throws -> String
    let storeInHorseSaddlebag: (UUID, UUID) throws -> String
    let retrieveFromHorseSaddlebag: (UUID) throws -> String
    @State private var showingHorseCare = false
    @State private var showsStopArtwork = false
    @State private var activeJournal: Journey?
    private var resumePoint: JourneyResumePoint? { travel.journal?.resumePoint }

    private var isOnBreak: Bool {
        guard let resumePoint, let journal = travel.journal else { return false }
        return resumePoint.journeyID == journal.id && !journal.finished
    }

    @State private var showingPlace = false
    private enum OpeningStage { case arrival, survey, camp }
    @State private var openingStage: OpeningStage?
    @State private var mapAfterPlace = false
    @State private var startsOpeningCampSetupAfterStory = false
    @State private var pendingEntry: String?
    @State private var showingBooks = false

    private func openPlace(_ name: String) {
        guard name == travel.locationID else { return }
        showingPlace = true
    }


    private func showOpeningArrivalStoryIfNeeded(_ arrival: String?) {
        guard arrival == "Radura del bosco",
            travel.pastJourneys == nil,
            !ranchDeedNeedsRegistration, !ranchDeedRegistered,
            !showsTutorialIntro, openingStage == nil
        else { return }

        pendingEntry = arrival
        openingStage = .arrival
        if activeJournal == nil {
            activeJournal = travel.journal
        }
    }

    private func beginOpeningCampSetupIfNeeded() {
        guard startsOpeningCampSetupAfterStory else { return }
        startsOpeningCampSetupAfterStory = false
        onSetupStarted()
        isCampSetupPresented = true
    }

    private func placeFlow(for name: String, onClose: @escaping () -> Void) -> AnyView {
        switch openingStage {
        case .arrival:
            return AnyView(RaduraArrivalStoryView(characterName: characterName, isFemaleCharacter: isFemaleCharacter) {
                openingStage = .survey
            })
        case .survey:
            return AnyView(RanchSurveyStoryView(characterName: characterName, isFemaleCharacter: isFemaleCharacter) {
                openingStage = .camp
            })
        case .camp:
            return AnyView(CampSetupStoryView(characterName: characterName, isFemaleCharacter: isFemaleCharacter) {
                startsOpeningCampSetupAfterStory = true
                onOpeningCampStoryCompleted()
                onClose()
            })
        case nil:
            if name == "Radura del bosco" {
                return AnyView(clearingScene(onClose, {
                    mapAfterPlace = true
                }, {
                    showsDepartureWelcome = true
                }))
            }
            return AnyView(VisitedPlaceSceneView(
                name: name, ranchDeedNeedsRegistration: ranchDeedNeedsRegistration,
                ranchDeedRegistered: ranchDeedRegistered, registerRanchDeed: onRegisterRanchDeed,
                returnToPlace: onClose
            ))
        }
    }

    private func placeDismissed() {
        pendingEntry = nil
        openingStage = nil
        if mapAfterPlace {
            mapAfterPlace = false
            showingTravelMap = true
        } else {
            beginOpeningCampSetupIfNeeded()
        }
    }

    @State private var message: String?
    @State private var problem: String?
    @State private var confirmingRest = false

    private func activeJournalCover(_ journal: Journey) -> AnyView {
        if let entry = pendingEntry, entry == travel.locationID {
            return AnyView(placeFlow(for: entry, onClose: {
                pendingEntry = nil
                activeJournal = nil
            }))
        }
        return AnyView(JourneyView(
            playerPortrait: playerPortrait,
            isFemale: isFemaleCharacter,
            book: journal,
            status: status,
            advance: advanceJourney,
            pause: { point in _ = try perform(.pause(point)) },
            stop: {
                activeJournal = nil
                message = nil
            },
            enter: { location in
                pendingEntry = location
                showOpeningArrivalStoryIfNeeded(location)
                message = nil
            },
            onRunningChange: onJourneyAdvancingChanged
        ))
    }

    private func act(_ action: TravelAction) {
        do {
            let result = try perform(action)
            let detail: String
            switch action {
            case .drink:
                actionArt = .moment(9)
                detail = status.water <= 250
                    ? "L’ultima goccia resta sul bordo. Scuoti l’otre una volta, per sicurezza."
                    : "Richiudi l’otre. Nel silenzio della sosta senti l’acqua tornare sul fondo."
            case .rest:
                actionArt = .moment(10)
                detail = status.night
                    ? "Per un’ora conti i respiri del cavallo. Quando ti rialzi, le stelle hanno cambiato posto."
                    : "Stendi la coperta e lasci pascolare il cavallo. Al risveglio, la sua ombra è arrivata fin sui tuoi stivali."
            case .plan(let destination):
                actionArt = .moment(destination == nil ? 14 : 11)
                detail = destination.map { "Segui col dito la strada per \($0). Pieghi la carta lungo il primo tratto." }
                    ?? "Riponi la carta nella bisaccia. Per ora resti qui."
            case .ride, .pause:
                actionArt = nil
                detail = ""
            }
            message = detail.isEmpty ? result : result + "\n" + detail
        } catch { problem = error.localizedDescription }
    }

    let portrait: String
    let characterName: String
    let ranchDeedNeedsRegistration: Bool
    let ranchDeedRegistered: Bool
    let onRegisterRanchDeed: () -> Void

    let characterCountry: String
    let resumesQuestLesson: Bool
    let onAutomaticTutorial: () -> Void
    let automaticDeparture: Bool
    let makeCharacterSheet: (@escaping () -> Void) -> AnyView
    let showsTutorialIntro: Bool
    let onMapLessonCompleted: () -> Void
    let onOpeningCampStoryCompleted: () -> Void
    let onReturnToCamp: () -> Void
    let onSetupStarted: () -> Void
    let onSetupProgress: (Int, Int) -> Void
    let onSetupCancelled: () -> Void
    let onSetupCompleted: () throws -> Void
    let canStartSetup: () -> Bool

    @State private var showingTravelMap = false
    @State private var showsDepartureWelcome = false
    @State private var showingActionsWindow = false
    @State private var showingCharacterSheet = false
    @State private var isTutorialCardPresented: Bool
    @State private var hasSelectedTutorialMapMarker = false
    @State private var hasDraggedTutorialMap = false
    @State private var isTentMissingAlertPresented = false
    @State private var setupCompleted = false
    @State private var setupError: String?
    @State private var isCampSetupPresented: Bool
    private let initialSetupTaskIndex: Int
    private let initialSetupActionProgress: Int

    init(
        playerPortrait: Portrait,
        clearingScene: @escaping (@escaping () -> Void, @escaping () -> Void, @escaping () -> Void) -> Clearing,
        isFemaleCharacter: Bool,
        travel: TravelState,
        status: TrailStatus,
        perform: @escaping (TravelAction) throws -> String,
        advanceJourney: @escaping (Int, JourneyStep) throws -> (Journey, TrailStatus),
        onJourneyAdvancingChanged: @escaping (Bool) -> Void = { _ in },
        horseCareStatus: HorseCareStatus,
        horseFeedOptions: [WorldObject],
        horseWaterOptions: [WorldObject],
        carriedHorseItems: [WorldObject],
        horseSaddlebags: [WorldObject],
        horseSaddlebagContents: [UUID: [WorldObject]],
        onHorseCareAction: @escaping (HorseCareAction) throws -> String,
        storeInHorseSaddlebag: @escaping (UUID, UUID) throws -> String,
        retrieveFromHorseSaddlebag: @escaping (UUID) throws -> String,
        startsAtStopArtwork: Bool = false,
        portrait: String,

        ranchDeedNeedsRegistration: Bool = false,
        ranchDeedRegistered: Bool = false,
        onRegisterRanchDeed: @escaping () -> Void = {},
        characterName: String,
        characterCountry: String = "",
        showsTutorialIntro: Bool = false,
        resumesQuestLesson: Bool = false,
        onMapLessonCompleted: @escaping () -> Void = {},
        onOpeningCampStoryCompleted: @escaping () -> Void = {},
        onAutomaticTutorial: @escaping () -> Void = {},
        automaticDeparture: Bool = false,
        startsAtSetup: Bool = false,
        setupTaskIndex: Int = 0,
        setupActionProgress: Int = 0,
        onReturnToCamp: @escaping () -> Void,
        makeCharacterSheet: @escaping (@escaping () -> Void) -> AnyView = { _ in AnyView(EmptyView()) },
        onSetupStarted: @escaping () -> Void = {},
        onSetupProgress: @escaping (Int, Int) -> Void = { _, _ in },
        onSetupCancelled: @escaping () -> Void = {},
        onSetupCompleted: @escaping () throws -> Void = {},
        canStartSetup: @escaping () -> Bool = { true }
    ) {
        self.clearingScene = clearingScene
        self.playerPortrait = playerPortrait
        self.isFemaleCharacter = isFemaleCharacter
        self.travel = travel
        self.status = status
        self.perform = perform
        self.advanceJourney = advanceJourney
        self.onJourneyAdvancingChanged = onJourneyAdvancingChanged
        self.horseCareStatus = horseCareStatus
        self.horseFeedOptions = horseFeedOptions
        self.horseWaterOptions = horseWaterOptions
        self.carriedHorseItems = carriedHorseItems
        self.horseSaddlebags = horseSaddlebags
        self.horseSaddlebagContents = horseSaddlebagContents
        self.onHorseCareAction = onHorseCareAction
        self.storeInHorseSaddlebag = storeInHorseSaddlebag
        self.retrieveFromHorseSaddlebag = retrieveFromHorseSaddlebag
        self.portrait = portrait
        self.characterName = characterName
        self.ranchDeedNeedsRegistration = ranchDeedNeedsRegistration
        self.ranchDeedRegistered = ranchDeedRegistered
        self.onRegisterRanchDeed = onRegisterRanchDeed

        self.characterCountry = characterCountry
        self.resumesQuestLesson = resumesQuestLesson
        self.onAutomaticTutorial = onAutomaticTutorial
        self.automaticDeparture = automaticDeparture
        self.makeCharacterSheet = makeCharacterSheet
        self.showsTutorialIntro = showsTutorialIntro
        self.onMapLessonCompleted = onMapLessonCompleted
        self.onOpeningCampStoryCompleted = onOpeningCampStoryCompleted
        self.onReturnToCamp = onReturnToCamp
        self.onSetupStarted = onSetupStarted
        self.onSetupProgress = onSetupProgress
        self.onSetupCancelled = onSetupCancelled
        self.onSetupCompleted = onSetupCompleted
        self.canStartSetup = canStartSetup
        self.initialSetupTaskIndex = setupTaskIndex
        self.initialSetupActionProgress = setupActionProgress
        _isCampSetupPresented = State(initialValue: startsAtSetup)
        _isTutorialCardPresented = State(initialValue: showsTutorialIntro)
        _showsStopArtwork = State(initialValue: startsAtStopArtwork)
    }

    private var hasCompletedMapTutorial: Bool {
        travel.destination != nil && travel.journal != nil
    }

    private var parchment: Color {
        Color(red: 0.91, green: 0.82, blue: 0.64)
    }

    private var trailPanel: some View {
        TrailPanel(
            travel: travel, isOnBreak: isOnBreak, status: status, name: characterName, playerPortrait: playerPortrait,
            actionArt: actionArt, message: message, perform: act, openMap: { showingTravelMap = true },
            start: { showsStopArtwork = false; activeJournal = travel.journal },
            enter: openPlace, shelf: { showingBooks = true }
        )
    }

    private var ink: Color {
        Color(red: 0.16, green: 0.11, blue: 0.07)
    }

    private var idleHeader: AnyView {
        AnyView(HStack(spacing: 12) {
            playerPortrait
            VStack(alignment: .leading, spacing: 4) {
                Text(travel.destination == nil || isOnBreak ? "IN SOSTA" : "ITINERARIO PRONTO")
                    .font(.caption2.bold()).tracking(2).foregroundStyle(TrailPalette.gold)
                Text(travel.locationID ?? "Lungo il sentiero")
                    .font(.system(.title2, design: .serif).bold())
                Text("\(status.time) · \(status.weather)")
                    .font(.caption.monospacedDigit())
            }
            Spacer()
            Button { showingTravelMap = true } label: {
                VStack(spacing: 3) {
                    Image(systemName: "map.fill")
                    Text("Mappa").font(.caption2.bold())
                }
                .foregroundStyle(TrailPalette.gold)
                .frame(width: 54, height: 48)
                .background(TrailPalette.panel, in: RoundedRectangle(cornerRadius: 12))
            }
            .accessibilityLabel("Apri la mappa")
        }
        .foregroundStyle(TrailPalette.paper)
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(LinearGradient(
            colors: [TrailPalette.pine, .black.opacity(0.5), .clear],
            startPoint: .top, endPoint: .bottom
        )))
    }

    private func travelControls(maxHeight: CGFloat) -> some View {
        VStack(spacing: 6) {
            ViewThatFits(in: .vertical) {
                trailPanel.fixedSize(horizontal: false, vertical: true)
                ScrollView { trailPanel }
                    .scrollBounceBehavior(.basedOnSize)
            }
            Divider().overlay(TrailPalette.gold.opacity(0.55))
            commandBar
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: 490)
        .background(TrailPalette.pine.opacity(0.96), in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(TrailPalette.gold.opacity(0.6)))
        .frame(maxHeight: maxHeight, alignment: .bottom)
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }

    @ViewBuilder
    private func tutorialOverlay(maxHeight: CGFloat) -> some View {
        if isTutorialCardPresented {
            ZStack {
                Color.black.opacity(0.58).ignoresSafeArea()
                tutorialCardOverlay.frame(maxHeight: maxHeight)
            }
        }
    }

    private func continueToClearing() {
        isTutorialCardPresented = false
        message = nil
        actionArt = nil
        onMapLessonCompleted()
        if travel.locationID == "Radura del bosco" { showingPlace = true }
    }

    private var tutorialCardOverlay: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 12) {
                let step = TutorialStep.map
                Label("VERSO LA FRONTIERA  ·  \(step.number)/\(TutorialStep.count)", systemImage: "map.fill")
                    .font(.caption.bold()).tracking(1)
                ProgressView(value: Double(step.number), total: Double(TutorialStep.count)).tint(ink)
                Text("Traccia un itinerario di prova")
                    .font(.system(.title2, design: .serif).bold())
                Text("Impara a usare la carta. Poi tornerai alla Radura del bosco per consultare il diario delle quest.")
                Label("Trascina la carta", systemImage: hasDraggedTutorialMap ? "checkmark.circle.fill" : "circle")
                Label("Scegli un luogo accessibile diverso da quello attuale", systemImage: hasSelectedTutorialMapMarker ? "checkmark.circle.fill" : "circle")
                Label("Controlla i chilometri e premi «Imposta meta»", systemImage: "signpost.right")
                Button("Consulta la mappa") { showingTravelMap = true }
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 46)
                    .background(ink, in: RoundedRectangle(cornerRadius: 8))
                    .foregroundStyle(parchment)
                Button("Vai direttamente alla radura") { continueToClearing() }
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .font(.system(.body, design: .serif))
            .foregroundStyle(ink)
            .padding(20)
            .frame(maxWidth: 440)
            .background(parchment, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ink, lineWidth: 2))
            .padding(.horizontal, 20)
        }
        .scrollIndicators(.hidden)
    }

    private func idleArtwork(size: CGSize) -> AnyView {
        let artwork: AnyView
        if isOnBreak && travel.journal?.aboardFerry == true {
            artwork = AnyView(Image("WidowCrossing").resizable().scaledToFill())
        } else if isOnBreak || showsStopArtwork {
            artwork = AnyView(Image(isFemaleCharacter ? "IdleSceneArtworkFemale" : "IdleSceneArtwork").resizable().scaledToFill().accessibilityHidden(true))
        } else {
            let placeArtwork = travel.locationID.map { TravelArtwork.place($0) } ?? TravelArtwork.moment(14)
            artwork = AnyView(TravelPainting(art: placeArtwork, ratio: size.width / max(1, size.height)))
        }
        return AnyView(
            artwork
                .allowsHitTesting(false)
                .overlay(status.night ? Color.indigo.opacity(0.38) : .clear)
                .frame(width: size.width, height: size.height)
                .clipped()
                .ignoresSafeArea()
        )
    }

    private let idleShade = Color.black.opacity(0.24)

    private func idleMainContent(size: CGSize) -> some View {
        VStack(spacing: 0) {
            idleHeader
            Spacer(minLength: 0)
            travelControls(maxHeight: size.height * (size.width > size.height ? 0.72 : 0.56))
        }
        .disabled(isTutorialCardPresented)
        .accessibilityHidden(isTutorialCardPresented)
    }

    private var commandBar: some View {
        HStack(spacing: 7) {
            commandButton("RIPOSA", icon: "moon.fill") {
                confirmingRest = true
            }
            commandButton("BEVI", icon: "drop.fill") {
                act(.drink)
            }
            commandButton("CAMPO", icon: "tent.fill") {
                guard canStartSetup() else {
                    isTentMissingAlertPresented = true
                    return
                }
                onSetupStarted()
                isCampSetupPresented = true
            }
            commandButton("AZIONI", icon: "ellipsis.circle.fill") {
                showingActionsWindow = true
            }
        }
    }

    private func commandButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .bold))
                Text(title)
                    .font(.caption2.bold())
                    .tracking(0.35)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .foregroundStyle(TrailPalette.paper)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title.capitalized)
    }

    @ViewBuilder
    private var actionsWindowOverlay: some View {
        if showingActionsWindow {
            ZStack {
                Color.black.opacity(0.62)
                    .ignoresSafeArea()
                    .onTapGesture { showingActionsWindow = false }

                VStack(spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("AZIONI")
                                .font(.system(size: 11, weight: .black, design: .serif))
                                .tracking(2)
                                .foregroundStyle(TrailPalette.gold)
                            Text("Scegli cosa fare nella sosta")
                                .font(.system(.caption, design: .serif))
                                .foregroundStyle(ink.opacity(0.78))
                        }
                        Spacer()
                        Button {
                            showingActionsWindow = false
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(ink)
                                .frame(width: 34, height: 34)
                                .background(ink.opacity(0.1), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Chiudi azioni")
                    }
                    .padding(.bottom, 4)

                    if travel.destination != nil {
                        actionRow("Riprendi il viaggio", detail: "Torna all’itinerario impostato", icon: "figure.horse") {
                            showingActionsWindow = false
                            activeJournal = travel.journal
                        }
                    }
                    actionRow("Apri la mappa", detail: "Scegli o cambia la prossima meta", icon: "map.fill") {
                        showingActionsWindow = false
                        showingTravelMap = true
                    }
                    if let location = travel.locationID {
                        actionRow("Entra nella località", detail: location, icon: "door.left.hand.open") {
                            showingActionsWindow = false
                            showingPlace = true
                        }
                    }
                    actionRow("Gestisci il cavallo", detail: "Cura, acqua e bisacce", icon: "horse.fill") {
                        showingActionsWindow = false
                        showingHorseCare = true
                    }
                    if !travel.books.isEmpty {
                        actionRow("Diari di viaggio", detail: "Rileggi le tappe già percorse", icon: "book.closed.fill") {
                            showingActionsWindow = false
                            showingBooks = true
                        }
                    }
                    actionRow("Scheda del personaggio", detail: "Consulta le caratteristiche e l’inventario", icon: "person.text.rectangle") {
                        showingActionsWindow = false
                        showingCharacterSheet = true
                    }
                }
                .padding(18)
                .frame(maxWidth: 420)
                .background(parchment, in: RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(TrailPalette.gold, lineWidth: 1.4))
                .padding(22)
            }
            .transition(.opacity.combined(with: .scale(scale: 0.97)))
            .zIndex(30)
        }
    }

    private func actionRow(_ title: String, detail: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 32, height: 32)
                    .background(TrailPalette.gold.opacity(0.35), in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(.subheadline, design: .serif).bold())
                    Text(detail).font(.caption).foregroundStyle(ink.opacity(0.72))
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right")
                    .font(.caption2.bold())
            }
            .foregroundStyle(ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.34), in: RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    private func idleForeground(size: CGSize) -> some View {
        ZStack {
            idleShade.ignoresSafeArea()

            idleMainContent(size: size)
            actionsWindowOverlay
            tutorialOverlay(maxHeight: size.height * 0.68)
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                idleArtwork(size: geometry.size)
                idleForeground(size: geometry.size)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .preferredColorScheme(.dark)
        }
        .onChange(of: showsTutorialIntro) { _, isShown in
            if isShown { isTutorialCardPresented = true }
        }
        .onChange(of: travel.arrival) { _, arrival in
            showOpeningArrivalStoryIfNeeded(arrival)
        }
        .fullScreenCover(isPresented: $showingCharacterSheet) {
            makeCharacterSheet {
                showingCharacterSheet = false
            }
        }
        .fullScreenCover(isPresented: $showingHorseCare) {
            HorseGroomingView(
                portrait: portrait,
                status: horseCareStatus,
                feedOptions: horseFeedOptions,
                waterOptions: horseWaterOptions,
                carriedItems: carriedHorseItems,
                saddlebags: horseSaddlebags,
                saddlebagContents: horseSaddlebagContents,
                apply: onHorseCareAction,
                onCoatCareCompleted: {},
                storeInSaddlebag: storeInHorseSaddlebag,
                retrieveFromSaddlebag: retrieveFromHorseSaddlebag,
                close: { showingHorseCare = false }
            )
        }
        .fullScreenCover(isPresented: $showingBooks) {
            JournalShelf(books: travel.books)
        }
        .fullScreenCover(isPresented: $showingPlace, onDismiss: placeDismissed) {
            if let name = travel.locationID {
                placeFlow(for: name, onClose: { showingPlace = false })
            }
        }
        .fullScreenCover(item: $activeJournal, onDismiss: placeDismissed) { journal in
            activeJournalCover(journal)
        }
        .fullScreenCover(isPresented: $showingTravelMap, onDismiss: {
            if isTutorialCardPresented && hasCompletedMapTutorial { continueToClearing() }
        }) {
            TravelMapView(
                travel: travel,
                status: status,
                guidedMap: isTutorialCardPresented,
                hasDragged: hasDraggedTutorialMap,
                hasSelected: hasSelectedTutorialMapMarker,
                showsDepartureWelcome: $showsDepartureWelcome,
                onPlan: { id in
                    showingTravelMap = false
                    act(.plan(id))
                },
                onClose: {
                    showingTravelMap = false
                    hasSelectedTutorialMapMarker = false
                },
                onMarkerSelected: { hasSelectedTutorialMapMarker = true },
                onMapDragged: { hasDraggedTutorialMap = true }
            )
        }
        .fullScreenCover(isPresented: $isCampSetupPresented, onDismiss: {
            if setupCompleted {
                setupCompleted = false
                onReturnToCamp()
            }
        }) {
            CampSetupMinigameView(
                portrait: portrait,
                initialTaskIndex: initialSetupTaskIndex,
                initialActionProgress: initialSetupActionProgress,
                onCancel: {
                    onSetupCancelled()
                    isCampSetupPresented = false
                },
                onComplete: {
                    guard !setupCompleted else { return }
                    do {
                        try onSetupCompleted()
                        setupCompleted = true
                        isCampSetupPresented = false
                    } catch {
                        setupError = error.localizedDescription
                    }
                },
                onProgress: onSetupProgress
            )
            .alert("Montaggio non riuscito", isPresented: Binding(
                get: { setupError != nil }, set: { if !$0 { setupError = nil } }
            )) {
                Button("Chiudi", role: .cancel) {}
            } message: { Text(setupError ?? "") }
        }
        .confirmationDialog("Fermarti per un’ora?", isPresented: $confirmingRest, titleVisibility: .visible) {
            Button("Riposa per un’ora") { act(.rest) }
            Button("Annulla", role: .cancel) {}
        }
        .alert("Viaggio", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button("OK", role: .cancel) {}
        } message: { Text(problem ?? "") }
        .alert("Tenda necessaria", isPresented: $isTentMissingAlertPresented) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Per rimontare l'accampamento, la tenda deve essere nell'inventario della sella del cavallo.")
        }
        .onAppear {
            if resumesQuestLesson && travel.locationID == "Radura del bosco" {
                showingPlace = true
            } else if isTutorialCardPresented && hasCompletedMapTutorial {
                continueToClearing()
            } else if let arrival = travel.arrival {
                showOpeningArrivalStoryIfNeeded(arrival)
            } else if travel.locationID == nil,
                travel.destinationID == "Radura del bosco", travel.pastJourneys == nil, !showsTutorialIntro, !isCampSetupPresented,
                let openingJourney = travel.journal {
                activeJournal = openingJourney
            }
            guard isCampSetupPresented, !canStartSetup() else { return }
            isCampSetupPresented = false
            isTentMissingAlertPresented = true
        }
    }
}


private struct DepartureWelcomeOverlay: View {
    let onContinue: () -> Void
    private let ink = Color(red: 0.16, green: 0.11, blue: 0.07)

    var body: some View {
        ZStack {
            backdrop
            card
        }
        .accessibilityElement(children: .contain)
    }

    private var backdrop: some View {
        Color.black.opacity(0.72)
            .ignoresSafeArea()
            .contentShape(Rectangle())
    }

    private var card: some View {
        ScrollView {
            VStack(spacing: 16) {
                Label("FRONTIERA · 1827", systemImage: "sunrise.fill")
                    .font(.system(.caption, design: .serif).bold())
                    .tracking(2)
                    .foregroundStyle(TrailPalette.pine)
                Text("Benvenuto sulla Frontiera")
                    .font(.system(.title, design: .serif).bold())
                    .multilineTextAlignment(.center)
                Text("Dietro di te, il sentiero si richiude tra i pini. Nella bisaccia porti un atto di proprietà e una lettera. A quale promessa darai seguito per prima?")
                    .italic()
                Divider().overlay(TrailPalette.gold)
                Text("Frontiera 1827 è nato per ricreare l’esperienza di una sessione di gioco di ruolo al tavolo, con il manuale aperto e la scheda davanti a te. Immagina che il narratore ti chieda «Che cosa fai?». Puoi seguire una pista, fermarti ad ascoltare uno sconosciuto o tornare a costruire il tuo ranch. Ogni scelta racconta chi sei.")
                if let url = BaseManual.website {
                    Link(destination: url) {
                        HStack(spacing: 14) {
                            Image(BaseManual.cover)
                                .resizable().scaledToFit()
                                .frame(width: 92)
                                .shadow(color: .black.opacity(0.35), radius: 4, y: 3)
                                .accessibilityLabel("Copertina del Manuale Base di Frontiera 1827")
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Porta la Frontiera al tuo tavolo")
                                    .font(.headline)
                                Text("Acquista il Manuale Base e crea nuove avventure con il tuo gruppo.")
                                    .font(.subheadline)
                                Label("frontiera1827.it", systemImage: "arrow.up.right.square")
                                    .font(.footnote.bold())
                            }
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(TrailPalette.paper)
                        .background(TrailPalette.pine, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
                continueButton
            }
            .font(.system(.body, design: .serif))
            .foregroundStyle(ink)
            .padding(20)
            .background(TrailPalette.paper, in: RoundedRectangle(cornerRadius: 16))
            .overlay(cardBorder)
            .padding(16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(.center, for: .alignment)
        .frame(maxWidth: 520)
    }

    private var continueButton: some View {
        Button(action: onContinue) {
            Label("CONTINUA SULLA MAPPA", systemImage: "arrow.right")
                .font(.system(.subheadline, design: .serif).bold())
                .tracking(0.5)
                .frame(maxWidth: .infinity, minHeight: 48)
                .foregroundStyle(TrailPalette.paper)
                .background(TrailPalette.pine, in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private var cardBorder: some View {
        RoundedRectangle(cornerRadius: 16)
            .stroke(TrailPalette.gold, lineWidth: 1.5)
    }
}

struct TrailStatus {
    let time: String
    let weather: String
    let sky: WorldWeatherCondition
    let night: Bool
    let hydration: Int
    let energy: Int
    let fatigue: Int
    let water: Int
    let horse: (feed: Double, water: Double, condition: Double)
    let condition: CharacterPhysiologicalCondition
    var date: Date? = nil

    var travelStopReason: String? {
        switch condition {
        case .dehydrated, .thirsty:
            return "Sei troppo disidratato per proseguire. Bevi e riprendi fiato."
        case .starving, .hungry:
            return "Hai bisogno di cibo prima di continuare il viaggio."
        case .exhausted:
            return "La stanchezza è eccessiva. Riposa prima di ripartire."
        case .overheated:
            return "Il caldo ti sta debilitando. Fermati, riposa e bevi."
        case .hypothermia:
            return "Il freddo ti sta debilitando. Fermati e trova riparo."
        case .normal:
            break
        }

        if fatigue >= 90 || energy <= 15 {
            return "La stanchezza è eccessiva. Riposa prima di ripartire."
        }
        if horse.water <= 15 {
            return "Il cavallo ha bisogno d’acqua prima di proseguire."
        }
        if horse.feed <= 15 {
            return "Il cavallo ha bisogno di cibo prima di proseguire."
        }
        if horse.condition <= 20 {
            return "Il cavallo è troppo provato per continuare. Fermati a prendertene cura."
        }
        return nil
    }

    func arrival(after minutes: Int) -> String {
        guard let date else { return TravelState.duration(minutes) }
        let end = date.addingTimeInterval(Double(minutes) * 60)
        return end.formatted(Date.FormatStyle(timeZone: .gmt).day().month(.abbreviated).hour().minute())
    }
}

private struct TrailPanel<Portrait: View>: View {
    let travel: TravelState
    let isOnBreak: Bool
    let status: TrailStatus
    let name: String
    let playerPortrait: Portrait
    let actionArt: TravelArtwork?
    let message: String?
    let perform: (TravelAction) -> Void
    let openMap: () -> Void
    let start: () -> Void
    let enter: (String) -> Void
    let shelf: () -> Void

    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let gold = FrontierPalette.gold

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if travel.destination == nil && travel.locationID == nil {
                Button(action: openMap) {
                    Label("Scegli la prossima meta", systemImage: "map.fill")
                }
                .buttonStyle(TrailCommandStyle(fill: gold))
            }
            if let target = travel.destination, let journal = travel.journal {
                HStack {
                    Text("Verso \(target.id)").font(.headline)
                    Spacer()
                    Button("Annulla itinerario", systemImage: "xmark.circle") { perform(.plan(nil)) }
                        .labelStyle(.iconOnly).font(.title2).frame(width: 44, height: 44)
                }
                let minutes = travel.minutes(to: target.coordinate)
                Label("\(travel.kilometers(to: target.coordinate), specifier: "%.1f") km · \(TravelState.duration(minutes)) · Arrivo \(status.arrival(after: minutes))",
                      systemImage: "signpost.right.fill")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(paper)
                if let reason = status.travelStopReason {
                    Label(reason, systemImage: "exclamationmark.triangle.fill")
                        .font(.callout.bold()).foregroundStyle(gold)
                }
                if CountyRoads.usesFerry(journal.path) {
                    Label("Traghetto incluso", systemImage: "ferry.fill").foregroundStyle(gold)
                }
                Button(action: start) {
                    HStack {
                        TravelPainting(art: .place(target.id)).frame(width: 44, height: 44)
                        Text(journal.elapsed == 0 && !isOnBreak ? "Inizia il viaggio" : "Riprendi il viaggio · \(journal.chapter + 1)/\(journal.chapters)")
                            .font(.headline).frame(maxWidth: .infinity)
                    }
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .background(gold, in: RoundedRectangle(cornerRadius: 8)).foregroundStyle(.black)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(journal.elapsed == 0 && !isOnBreak ? "Inizia il viaggio" : "Riprendi il viaggio")
                .accessibilityValue("Capitolo \(journal.chapter + 1) di \(journal.chapters)")
                .disabled(status.travelStopReason != nil)
                .opacity(status.travelStopReason == nil ? 1 : 0.6)
            }
            if let location = travel.locationID {
                Button { enter(location) } label: {
                    Label("Entra · \(location)", systemImage: "door.left.hand.open")
                        .font(.headline).frame(maxWidth: .infinity, minHeight: 46)
                        .background(gold, in: RoundedRectangle(cornerRadius: 8)).foregroundStyle(.black)
                }
            }
            TrailVitals(status: status)

            if travel.arrival != nil || !travel.books.isEmpty {
                HStack(spacing: 8) {
                    if let location = travel.arrival {
                        Button(action: start) {
                            Label("Rileggi l’arrivo", systemImage: "bookmark.fill")
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .accessibilityLabel("Rileggi l’arrivo a \(location)")
                        }
                    }
                    if !travel.books.isEmpty {
                        Button(action: shelf) {
                            Label("Diari di viaggio", systemImage: "book.closed.fill")
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .buttonStyle(TrailCommandStyle())
            }
            if let message, travel.destination == nil || actionArt != .moment(11) {
                HStack(spacing: 12) {
                    if let actionArt {
                        TravelPainting(art: actionArt).frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .inspectPainting(actionArt, caption: message)
                    }
                    Text(message).foregroundStyle(gold).font(.callout.bold())
                }
            }

            if isOnBreak && travel.journal?.aboardFerry == true {
                Text("Potrai montare il campo dopo lo sbarco.")
            }
        }
        .font(.system(.footnote, design: .serif))
        .buttonStyle(.plain)
        .foregroundStyle(paper)
    }
}

#Preview("Comandi all’arrivo") {
    let location = "Riverport Landing"
    let journey: Journey = {
        var book = Journey(goal: location, path: [.zero, CGPoint(x: 0.1, y: 0.1)])
        book.chapter = book.chapters
        return book
    }()
    TrailPanel(
        travel: TravelState(locationID: location, journal: journey),
        isOnBreak: false,
        status: TrailStatus(time: "10:30", weather: "Sereno", sky: .clear, night: false,
                            hydration: 85, energy: 90, fatigue: 10, water: 450, horse: (80, 90, 90), condition: .normal),
        name: "John Morgan", playerPortrait: Image(systemName: "person.circle"),
        actionArt: nil, message: nil, perform: { _ in }, openMap: {}, start: {},
        enter: { _ in }, shelf: {}
    )
    .padding(24)
    .background(Color(red: 0.16, green: 0.095, blue: 0.055))
    .preferredColorScheme(.dark)
}

struct TrailCommandStyle: ButtonStyle {
    var fill: Color? = nil

    func makeBody(configuration: Configuration) -> some View {
        let brass = FrontierPalette.gold
        let ink = FrontierPalette.ink
        let shape = RoundedRectangle(cornerRadius: GameLayout.corner)
        configuration.label
            .font(.system(.subheadline, design: .serif, weight: .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(fill == nil ? Color(red: 1, green: 0.90, blue: 0.71) : ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background((fill ?? ink).gradient, in: shape)
            .overlay(shape.strokeBorder(brass.opacity(0.8)))
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
