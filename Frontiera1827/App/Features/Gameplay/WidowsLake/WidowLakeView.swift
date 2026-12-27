import SwiftUI

private enum LakeSceneStyle {
    static let parchment = Color(red: 0.88, green: 0.78, blue: 0.59)
    static let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    static let gold = Color(red: 0.66, green: 0.45, blue: 0.21)
    static let darkInk = Color(red: 0.055, green: 0.045, blue: 0.03)
    static let tutorialGold = Color(red: 0.97, green: 0.77, blue: 0.42)
}

struct WidowLakeView<Portrait: View>: View {
    let state: WidowLakeState
    let status: TrailStatus
    let name: String
    let portrait: Portrait
    let isFemale: Bool
    let perform: (WidowLakeAction) throws -> Void

    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var phase
    @State private var selected: WidowLakePoint?
    @State private var showingDetails = false
    @State private var showStatus = false
    @State private var problem: String?
    @State private var sound = WidowLakeAudio()
    @State private var ringing = false
    @State private var activity: LakeActivity?
    @State private var feedback: String?

    private var inside: Bool { state.room == .house }
    private var volume: Float {
        phase == .active && settings.soundEffectsEnabled ? Float(settings.soundEffectsVolume) : 0
    }

    private func act(_ event: WidowLakeAction) {
        do {
            switch event {
            case .secure:
                activity = .knot
                return
            case .bath:
                activity = .bath
                return
            case .checkLine:
                try perform(event)
                activity = .fish
                return
            default:
                break
            }

            try perform(event)
            HapticManager.shared.buttonTap(settings: settings)

            switch event {
            case .arrive, .enter, .outside, .leave:
                selected = nil
                showingDetails = false
                feedback = nil
            case .ring:
                sound.ring(volume: volume)
                ringing = true
                feedback = "Il rintocco risuona sul lago."
            case .rest:
                feedback = "Hai riposato un’ora. Il cavallo resta al riparo vicino alla casa."
            case .drink:
                feedback = "Hai bevuto dall’otre."
            case .scout:
                feedback = "Hai studiato la corrente. Ora sai dove cercare tra le radici del canneto."
            case .searchReeds:
                feedback = "Trovi una fibbia d’ottone con il segno della casa di guardia. Il reperto è stato annotato nel diario di viaggio."
            case .readRegister:
                feedback = "Le note rivelano il ritmo del lago e indicano una fibbia perduta tra le canne."
            case .lookOut:
                feedback = "Dalla finestra controlli il pontile: il vento cala e la riva è libera."
            case .toggleLantern:
                feedback = state.lit ? "La lanterna illumina la casa e la riva." : "Chiudi lo sportello: la fiamma si spegne."
            case .secure, .checkLine, .fish, .bath:
                break
            }
        } catch {
            problem = error.localizedDescription
        }
    }

    private func select(_ point: WidowLakePoint) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if selected == point {
                selected = nil
            } else {
                selected = point
                showingDetails = false
            }
            feedback = nil
        }
        HapticManager.shared.buttonTap(settings: settings)
    }

    var body: some View {
        ZStack {
            LakeSceneBackdrop(artwork: state.artwork)

            LakeSceneLayout(
                state: state,
                status: status,
                name: name,
                portrait: portrait,
                selected: $selected,
                showingDetails: $showingDetails,
                ringing: ringing,
                feedback: feedback,
                showStatus: { showStatus = true },
                select: select,
                act: act
            )

            if showStatus {
                LakeStatusOverlay(
                    name: name,
                    portrait: portrait,
                    status: status,
                    close: { showStatus = false }
                )
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .zIndex(20)
            }
        }
        .font(.system(.body, design: .serif))
        .foregroundStyle(LakeSceneStyle.parchmentLight)
        .buttonStyle(.plain)
        .background(LakeSceneStyle.darkInk.ignoresSafeArea())
        .interactiveDismissDisabled()
        .fullScreenCover(item: $activity) { game in
            LakeActivityView(
                activity: game,
                portrait: portrait,
                scouted: state.scouted == true,
                isFemale: isFemale
            ) { event in
                try perform(event)
            } close: {
                activity = nil
            }
        }
        .onAppear { sound.update(volume: volume, inside: inside) }
        .onChange(of: volume, initial: true) { _, value in
            sound.update(volume: value, inside: inside)
        }
        .onChange(of: inside) { _, value in
            sound.update(volume: volume, inside: value)
        }
        .onDisappear { sound.stop() }
        .task(id: ringing) {
            guard ringing else { return }
            do {
                try await Task.sleep(for: .seconds(2))
            } catch {
                return
            }
            ringing = false
        }
        .alert("Widow’s Lake", isPresented: Binding(
            get: { problem != nil },
            set: { if !$0 { problem = nil } }
        )) {
            Button("Chiudi", role: .cancel) {}
        } message: {
            Text(problem ?? "")
        }
    }
}

private struct LakeSceneBackdrop: View {
    let artwork: String

    var body: some View {
        ZStack {
            LakeSceneStyle.darkInk
            Image(artwork)
                .resizable()
                .scaledToFill()
                .blur(radius: 24)
                .opacity(0.24)
                .accessibilityHidden(true)
        }
        .clipped()
        .ignoresSafeArea()
    }
}

private struct LakeSceneLayout<Portrait: View>: View {
    let state: WidowLakeState
    let status: TrailStatus
    let name: String
    let portrait: Portrait
    @Binding var selected: WidowLakePoint?
    @Binding var showingDetails: Bool
    let ringing: Bool
    let feedback: String?
    let showStatus: () -> Void
    let select: (WidowLakePoint) -> Void
    let act: (WidowLakeAction) -> Void

    var body: some View {
        GeometryReader { area in
            let wide = area.size.width > area.size.height
            let titleHeight: CGFloat = 52
            let controlHeight: CGFloat = 44
            let available = max(0, area.size.height - titleHeight - controlHeight)
            let sceneWidth = min(area.size.width, max(0, (available - 60) / 1.5))
            let sceneContentWidth = max(0, sceneWidth - 24)
            let statusHeight = max(60, available - sceneWidth * 1.5)

            HStack(spacing: 8) {
                if wide {
                    LakeIllustratedArtwork(
                        state: state,
                        selected: selected,
                        showingDetails: showingDetails,
                        ringing: ringing,
                        select: select
                    )
                    .frame(width: sceneWidth, height: sceneWidth * 1.5)

                    VStack(spacing: 4) {
                        LakeFrontierHeader()
                        LakeCharacterStrip(
                            name: name,
                            portrait: portrait,
                            status: status,
                            showStatus: showStatus
                        )
                        .frame(height: 60)
                        Spacer(minLength: 0)
                        LakeSceneControls(
                            state: state,
                            status: status,
                            selected: $selected,
                            showingDetails: $showingDetails,
                            ringing: ringing,
                            feedback: feedback,
                            height: max(44, area.size.height - 176),
                            act: act
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .frame(width: min(
                        area.size.width * 0.6,
                        max(area.size.width * 0.48, area.size.width - sceneWidth - 8)
                    ))
                } else {
                    VStack(spacing: 0) {
                        LakeFrontierHeader()
                            .frame(height: titleHeight)
                        LakeIllustratedArtwork(
                            state: state,
                            selected: selected,
                            showingDetails: showingDetails,
                            ringing: ringing,
                            select: select
                        )
                        .frame(width: sceneWidth, height: sceneWidth * 1.5)
                        Spacer(minLength: 0)
                    }
                    .frame(width: sceneWidth, height: area.size.height, alignment: .top)
                    .overlay(alignment: .bottom) {
                        LakeCharacterStrip(
                            name: name,
                            portrait: portrait,
                            status: status,
                            showStatus: showStatus
                        )
                        .frame(width: sceneContentWidth, height: statusHeight)
                        .padding(.bottom, controlHeight)
                    }
                    .overlay(alignment: .bottom) {
                        LakeSceneControls(
                            state: state,
                            status: status,
                            selected: $selected,
                            showingDetails: $showingDetails,
                            ringing: ringing,
                            feedback: feedback,
                            height: area.size.height * 0.49,
                            act: act
                        )
                        .frame(width: sceneContentWidth)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct LakeFrontierHeader: View {
    var body: some View {
        VStack(spacing: -2) {
            Text("FRONTIERA")
                .font(.system(size: 29, weight: .black, design: .serif))
                .tracking(5)
                .foregroundStyle(LinearGradient(
                    colors: [.white, LakeSceneStyle.parchmentLight, Color(red: 0.79, green: 0.57, blue: 0.31)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            HStack(spacing: 10) {
                Rectangle()
                    .fill(LinearGradient(
                        colors: [.clear, LakeSceneStyle.gold],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .frame(height: 1)
                Rectangle().fill(LakeSceneStyle.gold).frame(width: 5, height: 5).rotationEffect(.degrees(45))
                Text("1827")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .tracking(5)
                    .foregroundStyle(LakeSceneStyle.parchment)
                    .fixedSize()
                Rectangle().fill(LakeSceneStyle.gold).frame(width: 5, height: 5).rotationEffect(.degrees(45))
                Rectangle()
                    .fill(LinearGradient(
                        colors: [LakeSceneStyle.gold, .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))
                    .frame(height: 1)
            }
            .frame(maxWidth: 250)
        }
        .shadow(color: .black, radius: 3, y: 2)
        .frame(height: 52)
        .accessibilityElement(children: .combine)
    }
}

private struct LakeCharacterStrip<Portrait: View>: View {
    let name: String
    let portrait: Portrait
    let status: TrailStatus
    let showStatus: () -> Void

    var body: some View {
        Button(action: showStatus) {
            HStack(spacing: 7) {
                portrait
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(LakeSceneStyle.gold, lineWidth: 1.5))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(name)
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .foregroundStyle(LakeSceneStyle.parchmentLight)
                        .lineLimit(1)
                    Text("\(status.time) · \(status.weather)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(LakeSceneStyle.parchment)
                        .lineLimit(1)
                    HStack(spacing: 7) {
                        Label("\(status.hydration)%", systemImage: "drop.fill")
                            .accessibilityLabel("Idratazione \(status.hydration)%")
                        Label("\(status.energy)%", systemImage: "bolt.fill")
                            .accessibilityLabel("Energia \(status.energy)%")
                        Label("\(status.fatigue)%", systemImage: "bed.double.fill")
                            .accessibilityLabel("Fatica \(status.fatigue)%")
                    }
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(LakeSceneStyle.parchmentLight)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                }

                Spacer(minLength: 0)
                Image(systemName: "chevron.up.circle.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(LakeSceneStyle.gold)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .contentShape(Rectangle())
            .background(
                LinearGradient(
                    colors: [LakeSceneStyle.darkInk, .black.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 6)
            )
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(LakeSceneStyle.gold.opacity(0.6)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Condizioni di \(name)")
        .accessibilityHint("Mostra ora, meteo, condizioni e stato del cavallo")
    }
}

private struct LakeIllustratedArtwork: View {
    let state: WidowLakeState
    let selected: WidowLakePoint?
    let showingDetails: Bool
    let ringing: Bool
    let select: (WidowLakePoint) -> Void

    private var visiblePoints: [WidowLakePoint] {
        WidowLakePoint.allCases.filter { $0.room == (state.room ?? .shore) }
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(state.artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.04), .clear, .black.opacity(0.12)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .allowsHitTesting(false)

                ForEach(visiblePoints) { point in
                    let isOpen = selected == point

                    Button {
                        select(point)
                    } label: {
                        Image(systemName: point == .bell && ringing ? "bell.badge.fill" : point.marker.icon)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(isOpen ? LakeSceneStyle.darkInk : LakeSceneStyle.parchmentLight)
                            .frame(width: 37, height: 37)
                            .background(
                                isOpen
                                    ? Color(red: 0.58, green: 0.32, blue: 0.12)
                                    : LakeSceneStyle.darkInk.opacity(0.88),
                                in: Circle()
                            )
                            .overlay {
                                Circle().stroke(LakeSceneStyle.gold, lineWidth: 1.5)
                                if isOpen {
                                    Circle()
                                        .stroke(LakeSceneStyle.parchmentLight, lineWidth: 2)
                                        .frame(width: 44, height: 44)
                                        .allowsHitTesting(false)
                                }
                            }
                            .shadow(color: .black.opacity(0.55), radius: 5, y: 2)
                            .frame(width: 48, height: 48)
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(point.marker.title)
                    .accessibilityHint(isOpen ? "Chiudi scheda" : "Apri le azioni")
                    .accessibilityAddTraits(isOpen ? .isSelected : [])
                    .overlay(alignment: .top) {
                        if isOpen {
                            Text(point.marker.title)
                                .font(.system(size: 10, weight: .black, design: .serif))
                                .fixedSize()
                                .padding(.horizontal, 7)
                                .padding(.vertical, 4)
                                .foregroundStyle(LakeSceneStyle.darkInk)
                                .background(LakeSceneStyle.parchmentLight, in: Capsule())
                                .offset(y: -22)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .position(
                        x: geometry.size.width * point.marker.x,
                        y: geometry.size.height * point.marker.y
                    )
                    .zIndex(10)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(LinearGradient(
                        colors: [LakeSceneStyle.parchment, LakeSceneStyle.gold, LakeSceneStyle.darkInk, LakeSceneStyle.gold],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ), lineWidth: 2)
                    .allowsHitTesting(false)
            }
            .shadow(color: .black.opacity(0.65), radius: 8, y: 4)
        }
        .aspectRatio(2 / 3, contentMode: .fit)
        .accessibilityLabel(state.room == .house
            ? "Interno della casa di guardia sul lago"
            : "Riva di Widow’s Lake")
    }
}

private struct LakeSceneControls: View {
    let state: WidowLakeState
    let status: TrailStatus
    @Binding var selected: WidowLakePoint?
    @Binding var showingDetails: Bool
    let ringing: Bool
    let feedback: String?
    let height: CGFloat
    let act: (WidowLakeAction) -> Void
    @State private var panelContentHeight: CGFloat = 0

    var body: some View {
        VStack(spacing: 6) {
            if showingDetails || selected != nil {
                ScrollView {
                    LakeObservationPanel(
                        state: state,
                        status: status,
                        point: selected,
                        ringing: ringing,
                        feedback: feedback,
                        act: act
                    )
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height.rounded(.up)
                    } action: { measuredHeight in
                        panelContentHeight = measuredHeight
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .foregroundStyle(LakeSceneStyle.darkInk)
                .id(selected?.rawValue ?? "lake-scene")
                .frame(maxHeight: min(
                    selected == nil ? 160 : height,
                    panelContentHeight > 0 ? panelContentHeight : height
                ))
                .background(LinearGradient(
                    colors: [LakeSceneStyle.parchmentLight, LakeSceneStyle.parchment],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(LakeSceneStyle.gold, lineWidth: 1)
                        .allowsHitTesting(false)
                }
                .shadow(color: .black.opacity(0.5), radius: 12, y: -4)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            LakeSceneDock(
                title: selected?.marker.title ?? (state.room == .house ? "LA CASA DI GUARDIA" : "WIDOW’S LAKE"),
                symbol: selected?.marker.icon ?? (state.room == .house ? "house.fill" : "water.waves"),
                selected: selected != nil,
                showingDetails: showingDetails,
                toggle: {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        if selected != nil {
                            selected = nil
                            showingDetails = false
                        } else {
                            showingDetails.toggle()
                        }
                    }
                }
            )
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
    }
}

private struct LakeSceneDock: View {
    let title: String
    let symbol: String
    let selected: Bool
    let showingDetails: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 9) {
                Image(systemName: symbol)
                    .foregroundStyle(LakeSceneStyle.parchment)
                    .padding(.leading, 14)
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(0.8)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Image(systemName: selected ? "xmark" : showingDetails ? "chevron.down" : "chevron.up")
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundStyle(LakeSceneStyle.parchmentLight)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [LakeSceneStyle.darkInk, .black.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                in: RoundedRectangle(cornerRadius: 6)
            )
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(LakeSceneStyle.gold.opacity(0.6)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(selected
            ? "Chiudi la scheda del punto"
            : showingDetails ? "Nascondi la descrizione del luogo" : "Mostra la descrizione del luogo")
    }
}

private struct LakeObservationPanel: View {
    let state: WidowLakeState
    let status: TrailStatus
    let point: WidowLakePoint?
    let ringing: Bool
    let feedback: String?
    let act: (WidowLakeAction) -> Void

    private var actions: [(title: String, event: WidowLakeAction)] {
        guard let point else { return [] }
        return point.actions(for: state).filter { state.permits($0.event) }
    }

    private var sceneDescription: String {
        if let point {
            let resourceDetail = point == .fishing
                ? (status.water > 0 ? " Otre: \(status.water) ml." : " Equipaggia un otre pieno al campo.")
                : ""
            return point.detail(state) + resourceDetail
        }
        return state.room == .house
            ? "La casa di guardia ripara dal vento. Il registro conserva le osservazioni del lago; dalla finestra puoi controllare la riva."
            : "La riva è quieta. La campana, il pontile e il canneto custodiscono ciascuno qualcosa da scoprire."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            if let feedback {
                Text(feedback)
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .foregroundStyle(LakeSceneStyle.darkInk)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(sceneDescription)
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(LakeSceneStyle.darkInk)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(actions, id: \.title) { action in
                Button {
                    act(action.event)
                } label: {
                    Text(action.title.uppercased())
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(0.45)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(LakeSceneStyle.parchmentLight)
                        .background(LakeSceneStyle.darkInk, in: RoundedRectangle(cornerRadius: 5))
                }
                .buttonStyle(.plain)
                .disabled((action.event == .ring && ringing) || (action.event == .drink && status.water <= 0))
                .opacity((action.event == .ring && ringing) || (action.event == .drink && status.water <= 0) ? 0.55 : 1)
            }
        }
        .padding(12)
    }
}

private struct LakeStatusOverlay<Portrait: View>: View {
    let name: String
    let portrait: Portrait
    let status: TrailStatus
    let close: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()
                .onTapGesture(perform: close)

            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    portrait
                        .frame(width: 46, height: 46)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(LakeSceneStyle.gold, lineWidth: 1.5))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 3) {
                        Text("IL PROTAGONISTA")
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(LakeSceneStyle.darkInk.opacity(0.62))
                        Text(name)
                            .font(.system(size: 20, weight: .black, design: .serif))
                            .foregroundStyle(LakeSceneStyle.darkInk)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text("WIDOW’S LAKE · \(status.time)")
                            .font(.system(size: 9, weight: .semibold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(LakeSceneStyle.darkInk.opacity(0.62))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)
                    Button(action: close) {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(LakeSceneStyle.darkInk.opacity(0.72))
                            .frame(width: 34, height: 34)
                            .background(LakeSceneStyle.darkInk.opacity(0.09), in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chiudi pannello del protagonista")
                }
                .padding(12)
                .background(LakeSceneStyle.parchmentLight.opacity(0.56), in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(LakeSceneStyle.gold.opacity(0.48), lineWidth: 1))

                Rectangle().fill(LakeSceneStyle.gold).frame(height: 1)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        LakeStatusSection(title: "CONDIZIONI", symbol: "person.fill", rows: [
                            ("Ora e meteo", "\(status.time) · \(status.weather)"),
                            ("Energia", "\(status.energy)%"),
                            ("Idratazione", "\(status.hydration)%"),
                            ("Fatica", "\(status.fatigue)%"),
                            ("Acqua nell’otre", "\(status.water) ml")
                        ])
                        LakeStatusSection(title: "CAVALLO", symbol: "figure.equestrian.sports", rows: [
                            ("Cura", "\(Int(status.horse.condition))%"),
                            ("Cibo", "\(Int(status.horse.feed))%"),
                            ("Acqua", "\(Int(status.horse.water))%")
                        ])
                    }
                    .padding(.top, 13)
                    .padding(.bottom, 8)
                }
                .scrollIndicators(.hidden)
            }
            .padding(16)
            .frame(maxWidth: 470, maxHeight: 620)
            .background(LinearGradient(
                colors: [LakeSceneStyle.parchment, LakeSceneStyle.parchmentLight],
                startPoint: .top,
                endPoint: .bottom
            ), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(LakeSceneStyle.gold, lineWidth: 2))
            .shadow(color: .black.opacity(0.65), radius: 18, y: 8)
            .padding(20)
        }
        .accessibilityAddTraits(.isModal)
    }
}

private struct LakeStatusSection: View {
    let title: String
    let symbol: String
    let rows: [(String, String)]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbol)
                .font(.system(size: 12, weight: .black, design: .serif))
                .tracking(1)
                .foregroundStyle(LakeSceneStyle.darkInk)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack {
                    Text(row.0)
                    Spacer()
                    Text(row.1).fontWeight(.bold).monospacedDigit()
                }
                .font(.system(size: 12, design: .serif))
                .foregroundStyle(LakeSceneStyle.darkInk.opacity(0.84))
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LakeSceneStyle.parchmentLight.opacity(0.56), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(LakeSceneStyle.gold.opacity(0.42), lineWidth: 1))
    }
}

private enum WidowLakePreviewData {
    static let status = TrailStatus(
        time: "17:40",
        weather: "Sereno",
        sky: .clear,
        night: false,
        hydration: 84,
        energy: 78,
        fatigue: 12,
        water: 650,
        horse: (feed: 80, water: 90, condition: 95),
        condition: .normal
    )

    static func state(room: WidowLakeState.Room, lit: Bool = false) -> WidowLakeState {
        var state = WidowLakeState()
        state.room = room
        state.lit = lit
        state.scouted = true
        state.secured = true
        state.registerRead = true
        return state
    }
}

#Preview("Widow’s Lake · Riva") {
    WidowLakeView(
        state: WidowLakePreviewData.state(room: .shore),
        status: WidowLakePreviewData.status,
        name: "Elena Morgan",
        portrait: Image(systemName: "person.crop.square"),
        isFemale: true,
        perform: { _ in }
    )
    .environment(GameSettings())
}

#Preview("Widow’s Lake · Casa") {
    WidowLakeView(
        state: WidowLakePreviewData.state(room: .house, lit: true),
        status: WidowLakePreviewData.status,
        name: "Elena Morgan",
        portrait: Image(systemName: "person.crop.square"),
        isFemale: true,
        perform: { _ in }
    )
    .environment(GameSettings())
}

#Preview("Widow’s Lake · Osservazione") {
    LakeSceneLayout(
        state: WidowLakePreviewData.state(room: .shore),
        status: WidowLakePreviewData.status,
        name: "Elena Morgan",
        portrait: Image(systemName: "person.crop.square"),
        selected: .constant(.reeds),
        showingDetails: .constant(false),
        ringing: false,
        feedback: "La corrente ti ha rivelato un dettaglio tra le radici.",
        showStatus: {},
        select: { _ in },
        act: { _ in }
    )
    .background(LakeSceneStyle.darkInk.ignoresSafeArea())
}
