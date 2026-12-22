import SwiftUI
import UIKit

private struct TravelMapMarker: Identifiable {
    let id: String
    let coordinate: CGPoint
    let isExpansionLocked: Bool

    init(id: String, coordinate: CGPoint, isExpansionLocked: Bool = false) {
        self.id = id
        self.coordinate = coordinate
        self.isExpansionLocked = isExpansionLocked
    }

    static let all: [TravelMapMarker] = [
        .init(id: "Mount Mercy", coordinate: CGPoint(x: 0.53, y: 0.07)),
        .init(id: "Silver Falls", coordinate: CGPoint(x: 0.70, y: 0.09)),
        .init(id: "Mirror Lake", coordinate: CGPoint(x: 0.80, y: 0.11)),
        .init(id: "White Scar", coordinate: CGPoint(x: 0.42, y: 0.12)),
        .init(id: "Fort Mercy", coordinate: CGPoint(x: 0.58, y: 0.12)),
        .init(id: "Iron Gate Pass", coordinate: CGPoint(x: 0.22, y: 0.15)),
        .init(id: "Longhorn Ranch", coordinate: CGPoint(x: 0.34, y: 0.18)),
        .init(id: "Black Pine Forest", coordinate: CGPoint(x: 0.52, y: 0.20)),
        .init(id: "Whispering Pines", coordinate: CGPoint(x: 0.64, y: 0.20)),
        .init(id: "Silver Creek Mill", coordinate: CGPoint(x: 0.72, y: 0.22)),
        .init(id: "Eagle's Table", coordinate: CGPoint(x: 0.15, y: 0.29)),
        .init(id: "Ironwood Bridge", coordinate: CGPoint(x: 0.29, y: 0.26)),
        .init(id: "Dead Man's Pass", coordinate: CGPoint(x: 0.61, y: 0.27)),
        .init(id: "Pine Ridge", coordinate: CGPoint(x: 0.38, y: 0.30)),
        .init(id: "Skywatch Peak", coordinate: CGPoint(x: 0.43, y: 0.32)),
        .init(id: "Coyote Springs", coordinate: CGPoint(x: 0.51, y: 0.34)),
        .init(id: "Thunderfalls", coordinate: CGPoint(x: 0.76, y: 0.30)),
        .init(id: "Raven Bluff", coordinate: CGPoint(x: 0.87, y: 0.37)),
        .init(id: "Northpass", coordinate: CGPoint(x: 0.13, y: 0.41)),
        .init(id: "Dry Crossing", coordinate: CGPoint(x: 0.25, y: 0.42)),
        .init(id: "Grandview Falls", coordinate: CGPoint(x: 0.31, y: 0.44)),
        .init(id: "Red Creek", coordinate: CGPoint(x: 0.43, y: 0.42)),
        .init(id: "Stoneford", coordinate: CGPoint(x: 0.60, y: 0.43)),
        .init(id: "Pine Creek Sawmill", coordinate: CGPoint(x: 0.68, y: 0.44)),
        .init(id: "Ash Creek", coordinate: CGPoint(x: 0.15, y: 0.49)),
        .init(id: "Crossroads Station", coordinate: CGPoint(x: 0.16, y: 0.56)),
        .init(id: "Buffalo Hollow", coordinate: CGPoint(x: 0.28, y: 0.56)),
        .init(id: "Lone Oak", coordinate: CGPoint(x: 0.35, y: 0.58)),
        .init(id: "Harvest Hill Farm", coordinate: CGPoint(x: 0.42, y: 0.57)),
        .init(id: "Widow's Lake", coordinate: CGPoint(x: 0.51, y: 0.56)),
        .init(id: "Saint Matthew Church", coordinate: CGPoint(x: 0.64, y: 0.52)),
        .init(id: "Broken Wheel Station", coordinate: CGPoint(x: 0.79, y: 0.56)),
        .init(id: "Devil's Cut", coordinate: CGPoint(x: 0.86, y: 0.59)),
        .init(id: "Blackwater Marsh", coordinate: CGPoint(x: 0.13, y: 0.72)),
        .init(id: "Buffalo Plains", coordinate: CGPoint(x: 0.30, y: 0.66)),
        .init(id: "Old Copper Mine", coordinate: CGPoint(x: 0.70, y: 0.62)),
        .init(id: "Dunston", coordinate: CGPoint(x: 0.44, y: 0.68)),
        .init(id: "Heron Marsh", coordinate: CGPoint(x: 0.61, y: 0.72)),
        .init(id: "Whisper Canyon", coordinate: CGPoint(x: 0.73, y: 0.72)),
        .init(id: "Camp Liberty", coordinate: CGPoint(x: 0.57, y: 0.77)),
        .init(id: "The Red Stones", coordinate: CGPoint(x: 0.37, y: 0.80)),
        .init(id: "Mustang Range", coordinate: CGPoint(x: 0.72, y: 0.82)),
        .init(id: "Terre Occidentali", coordinate: CGPoint(x: 0.075, y: 0.53), isExpansionLocked: true),
        .init(id: "Riverport Landing", coordinate: CGPoint(x: 0.25, y: 0.85)),
        .init(id: "The Last Mile", coordinate: CGPoint(x: 0.44, y: 0.90)),
        .init(id: "High Prairie Reserve", coordinate: CGPoint(x: 0.62, y: 0.88))
    ]
}

private struct TravelMapMarkerButton: View {
    let marker: TravelMapMarker
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color(red: 0.72, green: 0.24, blue: 0.12) : Color(red: 0.95, green: 0.84, blue: 0.61))
                    .frame(width: isSelected ? 19 : (marker.isExpansionLocked ? 18 : 13), height: isSelected ? 19 : (marker.isExpansionLocked ? 18 : 13))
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
        .accessibilityLabel(marker.isExpansionLocked ? "\(marker.id), area bloccata per espansione" : "Vai a \(marker.id)")
    }
}

private struct TravelMapView: View {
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

    private let currentPosition = CGPoint(x: 0.50, y: 0.52)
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
                                mapOffset = clampedOffset(proposed, viewport: geometry.size, mapSize: fittedMapSize, zoom: zoomScale)
                            }
                            .onEnded { value in
                                dragStartOffset = mapOffset
                                if hypot(value.translation.width, value.translation.height) >= 12 {
                                    onMapDragged()
                                }
                            }
                    )

                ForEach(TravelMapMarker.all) { marker in
                    TravelMapMarkerButton(
                        marker: marker,
                        isSelected: selectedMarkerID == marker.id
                    ) {
                        selectedMarkerID = marker.id
                        if !marker.isExpansionLocked { onMarkerSelected() }
                        center(on: marker.coordinate, zoom: markerZoom, viewport: geometry.size, mapSize: fittedMapSize)
                        if marker.isExpansionLocked {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                showingNativeMessage = true
                            }
                        }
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
                                    Text("≈ \(estimatedDistanceInKilometers(to: selectedMarker.coordinate)) km dalla posizione attuale")
                                        .font(.system(size: 11, weight: .semibold, design: .serif))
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
                            center(on: currentPosition, zoom: zoomScale, viewport: geometry.size, mapSize: fittedMapSize)
                        } label: {
                            Label("POSIZIONE ATTUALE", systemImage: "location.fill")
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
        }
        .preferredColorScheme(.dark)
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

    private func estimatedDistanceInKilometers(to point: CGPoint) -> Int {
        let columnDelta = Double(point.x - currentPosition.x) * (15 / 0.935)
        let rowDelta = Double(point.y - currentPosition.y) * (13 / 0.967)
        let straightLineKilometers = sqrt(columnDelta * columnDelta + rowDelta * rowDelta) * 8
        return Int((straightLineKilometers * 1.15).rounded())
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

struct IdleSceneView: View {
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
                Image("IdleSceneArtwork")
                    .resizable()
                    .scaledToFill()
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
                            Text("IN VIAGGIO")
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
                            Label("ACCAMPAMENTO", systemImage: "tent.fill")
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

                    VStack(alignment: .leading, spacing: 12) {
                        Text(characterName.uppercased())
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .tracking(1.5)
                            .foregroundStyle(parchment.opacity(0.82))

                        Text("La strada ti aspetta.")
                            .font(.system(size: 24, weight: .bold, design: .serif))
                            .foregroundStyle(parchment)

                        Text("Sei fuori dall'accampamento. Preparati a scegliere la prossima tappa del viaggio.")
                            .font(.system(size: 14, design: .serif))
                            .foregroundStyle(parchment.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)

                        Button {
                            showingTravelMap = true
                        } label: {
                            Label("CONSULTA LA MAPPA", systemImage: "map.fill")
                                .font(.system(size: 11, weight: .black, design: .serif))
                                .tracking(0.8)
                                .foregroundStyle(ink)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(parchment)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                    .padding(18)
                    .background(ink.opacity(0.82))
                    .overlay(alignment: .top) {
                        Rectangle().fill(parchment).frame(height: 1)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 22)
                }

                if isTutorialCardPresented {
                    Color.black.opacity(0.58).ignoresSafeArea()
                    ScrollView(.vertical) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(characterName.uppercased()) · TUTORIAL")
                            .font(.system(size: 10, weight: .black, design: .serif)).tracking(1)
                        Text(hasCompletedMapTutorial ? "Hai raggiunto la frontiera." : "Ora sei fuori dall'accampamento.")
                            .font(.system(size: 21, weight: .bold, design: .serif))
                        Text(hasCompletedMapTutorial
                             ? "La mappa mostra i luoghi da esplorare. Puoi trascinarla, ingrandirla e selezionare altre località. Il pulsante ACCAMPAMENTO avvia il montaggio se la tenda è nella sella. Hai imparato il ciclo: prepara il campo, gestisci le risorse, riposa e riparti."
                             : hasOpenedTutorialMap
                               ? "Sulla mappa trascina la carta per esplorare e tocca una località accessibile. I luoghi bloccati hanno il lucchetto. Poi torna qui."
                               : "Apri la mappa, trascinala e seleziona una località accessibile. Poi torna qui per scoprire come rimontare l'accampamento durante il viaggio.")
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
        .fullScreenCover(isPresented: $showingTravelMap) {
            TravelMapView(
                onClose: { showingTravelMap = false },
                onMarkerSelected: { hasSelectedTutorialMapMarker = true },
                onMapDragged: { hasDraggedTutorialMap = true }
            )
        }
        .fullScreenCover(isPresented: $isCampSetupPresented) {
            CampSetupMinigameView(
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
