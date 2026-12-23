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
    let previewOnly: Bool
    let onPlan: (String) -> Void
    let onClose: () -> Void
    let onMarkerSelected: () -> Void
    let onMapDragged: () -> Void

    @Environment(GameSettings.self) private var settings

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

                if let target = TravelMapMarker.all.first(where: { $0.id == selectedMarkerID }) ?? travel.destination,
                    !target.isExpansionLocked {
                    let route = routes[target.id] ?? []
                    Path { path in
                        path.addLines(route.map {
                            screenPosition(for: $0, viewport: geometry.size, mapSize: fittedMapSize)
                        })
                    }
                    .stroke(Color(red: 0.72, green: 0.07, blue: 0.03),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .allowsHitTesting(false)
                }

                ForEach(TravelMapMarker.all) { marker in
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
                        Menu {
                            ForEach(TravelMapMarker.all.sorted { $0.id < $1.id }) { marker in
                                Button {
                                    select(marker, viewport: geometry.size, mapSize: fittedMapSize)
                                } label: {
                                    if marker.isExpansionLocked {
                                        Label(marker.id, systemImage: "lock.fill")
                                    } else {
                                        Text("\(marker.id) · \(CountyRoads.length(routes[marker.id] ?? []), specifier: "%.1f") km")
                                    }
                                }
                            }
                        } label: {
                            Label("Località", systemImage: "list.bullet")
                                .font(.subheadline.bold()).padding(12)
                                .foregroundStyle(parchment).background(ink.opacity(0.94), in: Capsule())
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

                    Spacer()

                    HStack(alignment: .bottom, spacing: 12) {
                        if let selectedMarker = TravelMapMarker.all.first(where: { $0.id == selectedMarkerID }) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(selectedMarker.id.uppercased())
                                    .font(.system(size: 12, weight: .black, design: .serif))
                                    .tracking(0.6)
                                if selectedMarker.isExpansionLocked {
                                    Text("Area prevista con l'espansione dedicata ai Nativi")
                                        .font(.system(size: 11, weight: .semibold, design: .serif))
                                } else {
                                    let minutes = travel.minutes(to: selectedMarker.coordinate)
                                    if minutes == 0 {
                                        Text("Sei qui")
                                    } else {
                                        Text("≈ \(travel.kilometers(to: selectedMarker.coordinate), specifier: "%.1f") km · \(TravelState.duration(minutes))")
                                            .font(.caption.bold())
                                        if !previewOnly {
                                            Button("Imposta meta") { onPlan(selectedMarker.id) }
                                                .font(.subheadline.bold()).foregroundStyle(ink)
                                                .padding(.horizontal, 12).frame(minHeight: 44)
                                                .background(parchment, in: Capsule())
                                        }
                                    }
                                }
                            }
                            .foregroundStyle(parchment)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .background(ink.opacity(0.94))
                            .overlay(Rectangle().stroke(parchment.opacity(0.8), lineWidth: 1))
                            .shadow(color: .black.opacity(0.65), radius: 5, y: 2)
                        }

                        Spacer(minLength: 0)

                        Button {
                            selectedMarkerID = nil
                            center(
                                on: currentPosition, zoom: zoomScale, viewport: geometry.size, mapSize: fittedMapSize)
                        } label: {
                            Label("POSIZIONE ATTUALE", systemImage: "location.fill").labelStyle(.iconOnly)
                                .font(.system(size: 10, weight: .black, design: .serif))
                                .foregroundStyle(ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(parchment, in: Capsule())
                                .overlay(Capsule().stroke(ink, lineWidth: 2))
                                .shadow(color: .black.opacity(0.65), radius: 5, y: 2)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Centra la mappa sulla posizione attuale")
                    }
                    .padding(18)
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
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
            .onAppear {
                routes = Dictionary(uniqueKeysWithValues: TravelMapMarker.all.filter { !$0.isExpansionLocked }.map {
                    ($0.id, CountyRoads.route(from: currentPosition, to: $0.coordinate))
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
        } else {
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
struct IdleSceneView<Portrait: View>: View {
    let playerPortrait: Portrait
    @State private var actionArt: TravelArtwork?

    let travel: TravelState
    let status: TrailStatus
    let perform: (TravelAction) throws -> String
    let advanceJourney: (Int, JourneyStep) throws -> (Journey, TrailStatus)
    let enterLocation: ((String) -> Void)?
    @State private var activeJournal: Journey?
    private var resumePoint: JourneyResumePoint? { travel.journal?.resumePoint }

    private var isOnBreak: Bool {
        guard let resumePoint, let journal = travel.journal else { return false }
        return resumePoint.journeyID == journal.id && !journal.finished
    }

    @State private var showingPlace = false
    @State private var pendingEntry: String?
    @State private var showingBooks = false

    private func openPlace(_ name: String) {
        guard name == travel.locationID else { return }
        if let enterLocation { enterLocation(name) }
        else { showingPlace = true }
    }
    @State private var message: String?
    @State private var problem: String?
    @State private var confirmingRest = false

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
    let showsTutorialIntro: Bool
    let onTutorialCompleted: () -> Void
    let onReturnToCamp: () -> Void
    let onSetupStarted: () -> Void
    let onSetupProgress: (Int, Int) -> Void
    let onSetupCancelled: () -> Void
    let onSetupCompleted: () -> Void
    let canStartSetup: () -> Bool

    @State private var showingTravelMap = false
    @State private var isTutorialCardPresented: Bool
    @State private var hasOpenedTutorialMap = false
    @State private var hasSelectedTutorialMapMarker = false
    @State private var hasDraggedTutorialMap = false
    @State private var isTentMissingAlertPresented = false
    @State private var isCampSetupPresented: Bool
    private let initialSetupTaskIndex: Int
    private let initialSetupActionProgress: Int

    init(
        playerPortrait: Portrait,
        travel: TravelState,
        status: TrailStatus,
        perform: @escaping (TravelAction) throws -> String,
        advanceJourney: @escaping (Int, JourneyStep) throws -> (Journey, TrailStatus),
        enterLocation: ((String) -> Void)? = nil,
        portrait: String,
        characterName: String,
        showsTutorialIntro: Bool = false,
        onTutorialCompleted: @escaping () -> Void = {},
        startsAtSetup: Bool = false,
        setupTaskIndex: Int = 0,
        setupActionProgress: Int = 0,
        onReturnToCamp: @escaping () -> Void,
        onSetupStarted: @escaping () -> Void = {},
        onSetupProgress: @escaping (Int, Int) -> Void = { _, _ in },
        onSetupCancelled: @escaping () -> Void = {},
        onSetupCompleted: @escaping () -> Void = {},
        canStartSetup: @escaping () -> Bool = { true }
    ) {
        self.playerPortrait = playerPortrait
        self.travel = travel
        self.status = status
        self.perform = perform
        self.advanceJourney = advanceJourney
        self.enterLocation = enterLocation
        self.portrait = portrait
        self.characterName = characterName
        self.showsTutorialIntro = showsTutorialIntro
        self.onTutorialCompleted = onTutorialCompleted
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
    }

    private var hasCompletedMapTutorial: Bool {
        hasOpenedTutorialMap && hasSelectedTutorialMapMarker && hasDraggedTutorialMap
    }

    private var parchment: Color {
        Color(red: 0.91, green: 0.82, blue: 0.64)
    }

    private var ink: Color {
        Color(red: 0.16, green: 0.11, blue: 0.07)
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Group {
                    if isOnBreak {
                        Image("IdleSceneArtwork")
                            .resizable()
                            .scaledToFill()
                            .accessibilityHidden(true)
                    } else {
                        TravelPainting(
                            art: travel.locationID.map { .place($0) } ?? .moment(14),
                            ratio: geometry.size.width / max(1, geometry.size.height)
                        )
                    }
                }
                    .allowsHitTesting(false)
                    .overlay(status.night ? Color.indigo.opacity(0.38) : .clear)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.black.opacity(0.35), .clear, .black.opacity(0.78)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("FRONTIERA 1827")
                                .font(.system(size: 12, weight: .black, design: .serif))
                                .tracking(2)
                            Text(travel.destination == nil || isOnBreak ? "IN SOSTA" : "IN VIAGGIO")
                                .font(.system(size: 9, weight: .bold, design: .serif))
                                .tracking(1.5)
                                .foregroundStyle(parchment)
                        }

                        Spacer()

                        Button {
                            guard canStartSetup() else {
                                isTentMissingAlertPresented = true
                                return
                            }
                            onSetupStarted()
                            isCampSetupPresented = true
                        } label: {
                            HStack(spacing: 6) {
                                TravelPainting(art: .moment(12))
                                    .frame(width: 38, height: 38).clipShape(Circle())
                                Text("ACCAMPAMENTO")
                            }
                                .font(.system(size: 10, weight: .bold, design: .serif))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(ink.opacity(0.85))
                                .overlay(Rectangle().stroke(parchment, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .foregroundStyle(parchment)
                    .padding(.horizontal, 18)
                    .padding(.top, 14)

                    Spacer()

                    ScrollView {
                        TrailPanel(
                            travel: travel, isOnBreak: isOnBreak, status: status, name: characterName, playerPortrait: playerPortrait,
                            actionArt: actionArt,
                            message: message, perform: act, openMap: { showingTravelMap = true },
                            rest: { confirmingRest = true },
                            start: { activeJournal = travel.journal },
                            enter: openPlace, shelf: { showingBooks = true }
                        )
                        .padding(16)
                        .background(ink.opacity(0.9), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(parchment.opacity(0.65)))
                        .frame(maxWidth: 490)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .defaultScrollAnchor(.bottom, for: .alignment)
                    .frame(maxHeight: geometry.size.height * 0.72)
                }
                .disabled(isTutorialCardPresented)
                .accessibilityHidden(isTutorialCardPresented)

                if isTutorialCardPresented {
                    Color.black.opacity(0.58).ignoresSafeArea()
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(characterName.uppercased()) · TUTORIAL")
                                .font(.system(size: 10, weight: .black, design: .serif)).tracking(1)
                            Text(
                                hasCompletedMapTutorial
                                    ? "Hai raggiunto la frontiera." : "Ora sei fuori dall'accampamento."
                            )
                            .font(.system(size: 21, weight: .bold, design: .serif))
                            Text(
                                hasCompletedMapTutorial
                                    ? "La mappa mostra i luoghi da esplorare. Puoi trascinarla, ingrandirla e selezionare altre località. Il pulsante ACCAMPAMENTO avvia il montaggio se la tenda è nella sella. Hai imparato il ciclo: prepara il campo, gestisci le risorse, riposa e riparti."
                                    : hasOpenedTutorialMap
                                        ? "Sulla mappa trascina la carta per esplorare e tocca una località accessibile. I luoghi bloccati hanno il lucchetto. Poi torna qui."
                                        : "Apri la mappa, trascinala e seleziona una località accessibile. Poi torna qui per scoprire come rimontare l'accampamento durante il viaggio."
                            )
                            .font(.system(size: 14, design: .serif)).fixedSize(horizontal: false, vertical: true)
                            Button {
                                if hasCompletedMapTutorial {
                                    isTutorialCardPresented = false
                                    onTutorialCompleted()
                                } else {
                                    hasOpenedTutorialMap = true
                                    showingTravelMap = true
                                }
                            } label: {
                                Text(hasCompletedMapTutorial ? "CONCLUDI IL TUTORIAL" : "CONSULTA LA MAPPA")
                                    .font(.system(size: 11, weight: .black, design: .serif))
                                    .frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(ink).foregroundStyle(parchment)
                            }
                            .buttonStyle(.plain)
                        }
                        .foregroundStyle(ink)
                        .padding(20)
                        .frame(maxWidth: 440)
                        .background(parchment)
                        .overlay(Rectangle().stroke(ink, lineWidth: 2))
                        .padding(.horizontal, 20)
                    }
                    .scrollIndicators(.hidden)
                    .frame(maxHeight: geometry.size.height * 0.72)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .preferredColorScheme(.dark)
        }
        .onChange(of: showsTutorialIntro) { _, isShown in
            if isShown { isTutorialCardPresented = true }
        }
        .sheet(isPresented: $showingBooks) {
            JournalShelf(books: travel.books)
        }
        .fullScreenCover(isPresented: $showingPlace) {
            if let name = travel.locationID {
                PlaceView(name: name, position: travel.position, status: status) { showingPlace = false }
            }
        }
        .fullScreenCover(item: $activeJournal, onDismiss: {
            if let pendingEntry { openPlace(pendingEntry) }
            pendingEntry = nil
        }) { journal in
            JourneyView(playerPortrait: playerPortrait, book: journal, status: status, advance: advanceJourney,
                        portrait: portrait, pause: { point in
                _ = try perform(.pause(point))
            }, stop: {
                activeJournal = nil
                message = nil
            }, enter: { location in
                pendingEntry = location
                activeJournal = nil
                message = nil
            })
        }
        .fullScreenCover(isPresented: $showingTravelMap) {
            TravelMapView(
                travel: travel,
                previewOnly: isTutorialCardPresented,
                onPlan: { id in
                    showingTravelMap = false
                    act(.plan(id))
                },
                onClose: { showingTravelMap = false },
                onMarkerSelected: { hasSelectedTutorialMapMarker = true },
                onMapDragged: { hasDraggedTutorialMap = true }
            )
        }
        .fullScreenCover(isPresented: $isCampSetupPresented) {
            CampSetupMinigameView(
                portrait: portrait,
                initialTaskIndex: initialSetupTaskIndex,
                initialActionProgress: initialSetupActionProgress,
                onCancel: {
                    onSetupCancelled()
                    isCampSetupPresented = false
                },
                onComplete: {
                    onSetupCompleted()
                    isCampSetupPresented = false
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(350))
                        onReturnToCamp()
                    }
                },
                onProgress: onSetupProgress
            )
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
            guard isCampSetupPresented, !canStartSetup() else { return }
            isCampSetupPresented = false
            isTentMissingAlertPresented = true
        }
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
    let rest: () -> Void
    let start: () -> Void
    let enter: (String) -> Void
    let shelf: () -> Void

    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let gold = Color(red: 0.94, green: 0.73, blue: 0.41)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                playerPortrait.accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(name).font(.caption.bold()).foregroundStyle(gold)
                    Text(travel.locationID ?? "Lungo il sentiero").font(.title3.bold())
                    Text("\(status.time) · \(status.weather)").monospacedDigit()
                }
            }
            Text("Energia \(status.energy)% · Idratazione \(status.hydration)% · Fatica \(status.fatigue)%")
            Text("Cavallo · Cura \(Int(status.horse.condition))% · Cibo \(Int(status.horse.feed))% · Acqua \(Int(status.horse.water))%")
            Divider().overlay(gold.opacity(0.6))
            if let target = travel.destination, let journal = travel.journal {
                HStack {
                    Text("Verso \(target.id)").font(.headline)
                    Spacer()
                    Button("Annulla itinerario", systemImage: "xmark.circle") { perform(.plan(nil)) }
                        .labelStyle(.iconOnly).font(.title2).frame(width: 44, height: 44)
                }
                Text("Restano \(travel.kilometers(to: target.coordinate), specifier: "%.1f") km · \(TravelState.duration(travel.minutes(to: target.coordinate))) a cavallo")
                Button(action: start) {
                    HStack {
                        TravelPainting(art: .moment(13)).frame(width: 56, height: 56)
                        Text(journal.elapsed == 0 && !isOnBreak ? "Inizia il viaggio" : "Riprendi il viaggio · \(journal.chapter + 1)/\(journal.chapters)")
                            .font(.headline).frame(maxWidth: .infinity)
                    }
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .background(gold, in: RoundedRectangle(cornerRadius: 8)).foregroundStyle(.black)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(journal.elapsed == 0 && !isOnBreak ? "Inizia il viaggio" : "Riprendi il viaggio")
                .accessibilityValue("Capitolo \(journal.chapter + 1) di \(journal.chapters)")
            } else if let location = travel.arrival {
                Button("Rileggi l’arrivo a \(location)", action: start).frame(minHeight: 44)
            } else if message == nil {
                Text("Scegli una meta sulla mappa. Durante il viaggio puoi fare una sosta in qualsiasi momento.")
            }
            if let message {
                HStack(spacing: 12) {
                    if let actionArt {
                        TravelPainting(art: actionArt).frame(width: 100, height: 100)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .inspectPainting(actionArt, caption: message)
                    }
                    Text(message).foregroundStyle(gold).font(.callout.bold())
                }
            }
            HStack {
                Button(action: rest) {
                    Label("Riposa · 1 h", systemImage: "moon.fill").frame(maxWidth: .infinity, minHeight: 44)
                }
                Button { perform(.drink) } label: {
                    Label(status.water > 0 ? "Bevi · \(status.water) ml rimasti" : "Otre vuoto o assente",
                          systemImage: "drop.fill").frame(maxWidth: .infinity, minHeight: 44)
                }
                .disabled(status.water <= 0)
                .opacity(status.water > 0 ? 1 : 0.65)
            }
            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            if let location = travel.locationID {
                Button { enter(location) } label: {
                    Label("Entra · \(location)", systemImage: "door.left.hand.open")
                        .font(.headline).frame(maxWidth: .infinity, minHeight: 46)
                        .background(gold, in: RoundedRectangle(cornerRadius: 8)).foregroundStyle(.black)
                }
            }
            Button(action: openMap) {
                Label(travel.destination == nil ? "Consulta la mappa" : "Mappa e cambio meta", systemImage: "map.fill")
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 46)
                    .foregroundStyle(.black).background(paper, in: RoundedRectangle(cornerRadius: 8))
            }
            if !travel.books.isEmpty {
                Button(action: shelf) {
                    HStack {
                        TravelPainting(art: .moment(15)).frame(width: 46, height: 46)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        Text("Diari di viaggio")
                    }.frame(maxWidth: .infinity, minHeight: 48)
                }
            }
        }
        .font(.system(.footnote, design: .serif))
        .buttonStyle(.plain)
        .foregroundStyle(paper)
    }
}
