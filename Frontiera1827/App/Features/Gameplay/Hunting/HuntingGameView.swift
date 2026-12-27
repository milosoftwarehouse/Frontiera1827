import SwiftUI

/// Raccoglie i comandi del giocatore e presenta l’esito della battuta di caccia.
struct HuntingGameView: View {
    var portrait = "MaleCharacterBase"
    var initialRounds = 5
    var tutorial = false
    var onDepart: () throws -> Void = {}
    var onFire: () throws -> Int = { 5 }
    let onReturn: (Int) throws -> Void
    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @State private var hunt = HuntingExpedition()
    @State private var walking = false
    @State private var sounds = HuntingSounds()
    @State private var paused = false
    @State private var dragStart: CGPoint?
    @State private var message: String?
    @State private var remaining: Int?
    @State private var rifleError: String?
    @State private var returned = false
    @AppStorage("huntingPersonalBest") private var record = 0

    private let ink = Color(red: 0.15, green: 0.085, blue: 0.045)
    private let gold = FrontierPalette.gold
    private let ivory = Color(red: 1, green: 0.94, blue: 0.81)

    var body: some View {
        Group {
            if hunt.active || hunt.phase == .result {
                huntContent
            } else {
                HuntingLodgeView(hunt: $hunt, portrait: portrait, depart: { quarry in
                    do {
                        try onDepart()
                        hunt.depart(for: quarry)
                    } catch {
                        rifleError = error.localizedDescription
                    }
                }) { leave(quantity: 0) }
            }
        }
        .alert("Fucile", isPresented: Binding(
            get: { rifleError != nil }, set: { if !$0 { rifleError = nil } }
        )) {
            Button("Rientra al campo") { leave(quantity: hunt.meat) }
        } message: { Text(rifleError ?? "") }
        .task(id: hunt.finished && scenePhase == .active) {
            guard hunt.finished, scenePhase == .active else { return }
            do { try await Task.sleep(for: .seconds(5)) } catch { return }
            guard scenePhase == .active, !returned, message == nil else { return }
            leave(quantity: hunt.meat)
        }
        .background(ink.ignoresSafeArea())
        .foregroundStyle(ivory)
        .font(.system(.subheadline, design: .serif))
        .interactiveDismissDisabled()
        .task(id: hunt.active && !paused && scenePhase == .active) {
            guard hunt.active, !paused, scenePhase == .active else { return }
            let clock = ContinuousClock()
            var previous = clock.now
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(24)) } catch { return }
                guard !paused, hunt.active, scenePhase == .active else { return }
                let now = clock.now
                let elapsed = previous.duration(to: now).components
                previous = now
                let warned = hunt.warning
                let step = Int(hunt.approach * 11)
                hunt.advance(min(0.1, Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18), walking: walking)
                if Int(hunt.approach * 11) > step {
                    sounds.play(.step, settings: settings)
                }
                if !warned && hunt.warning && hunt.phase == .approach {
                    sounds.play(.rustle, settings: settings)
                    HapticManager.shared.buttonTap(settings: settings)
                }
            }
        }
        .onChange(of: scenePhase) { _, value in
            if value != .active && hunt.active { pause() }
        }
        .onChange(of: hunt.phase) { _, phase in
            walking = false
            dragStart = nil
            if phase == .result { record = max(record, hunt.points) }
        }
        .alert(
            "Bisaccia non disponibile",
            isPresented: Binding(
                get: { message != nil }, set: { if !$0 { message = nil } }
            )
        ) {
            Button("Resta qui", role: .cancel) {}
            Button("Rientra senza carne", role: .destructive) { leave(quantity: 0) }
        } message: {
            Text(message ?? "")
        }
    }

    private var huntContent: some View {
        GeometryReader { proxy in
            let wide = proxy.size.width > proxy.size.height
            let size = CGSize(
                width: wide ? proxy.size.width * 0.62 : proxy.size.width,
                height: wide ? proxy.size.height : proxy.size.height * 0.54)
            let layout = wide ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
            layout {
                field(size)
                    .frame(width: size.width, height: size.height)
                ScrollView {
                    VStack(spacing: GameLayout.gap) {
                        controls(size)
                    }
                    .padding(GameLayout.margin)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    private func field(_ size: CGSize) -> some View {
        ZStack {
            HuntingLandscape(hunt: hunt)
            LinearGradient(
                colors: [.black.opacity(0.66), .clear, .clear, .black.opacity(0.48)],
                startPoint: .top, endPoint: .bottom)
            if hunt.phase == .aim && !paused {
                let aim = hunt.sight(in: size)
                let aligned = tutorial && hunt.shotDistance(in: size) <= 1
                ZStack {
                    Circle().stroke(.black.opacity(0.7), lineWidth: 3)
                    Circle().stroke(aligned ? gold : ivory, lineWidth: aligned ? 4 : 1.4)
                    Rectangle().frame(width: 62, height: 1)
                    Rectangle().frame(width: 1, height: 62)
                    Circle().fill(aligned ? gold : Color.red).frame(width: 5, height: 5)
                }
                .frame(width: 43, height: 43)
                .shadow(radius: 2)
                .position(aim)
            }
            if hunt.phase == .result {
                let shot = hunt.sight(in: size)
                if hunt.fired {
                    Image(systemName: "plus.circle.fill").font(.title2)
                        .foregroundStyle(hunt.gained > 0 ? gold : .white, ink)
                        .position(shot)
                }
            }
            VStack(spacing: 8) {
                HStack {
                    Label("\(hunt.animal) · \(min(hunt.attempts, hunt.completed + (hunt.active ? 1 : 0)))/\(hunt.attempts)", systemImage: "map")
                    Spacer()
                    Text("\(hunt.points) PT").foregroundStyle(gold)
                    Spacer()
                    Button {
                        hunt.active ? pause() : leave(quantity: hunt.meat)
                    } label: {
                        Image(systemName: hunt.active ? "pause.fill" : "xmark")
                            .frame(width: 44, height: 44).background(.black.opacity(0.34), in: Circle())
                    }
                    .accessibilityLabel(hunt.active ? "Pausa" : "Rientra al campo")
                }
                .font(.system(.caption, design: .rounded, weight: .bold))
                if hunt.active {
                    HStack {
                        Label("\(Int(hunt.remaining.rounded(.up))) s", systemImage: "hourglass")
                        Spacer()
                        Label(hunt.wind < 0 ? "← Vento" : "Vento →", systemImage: "wind")
                    }
                    .monospacedDigit()
                }
                Spacer()
                if hunt.active {
                    Text(
                        hunt.phase == .aim
                            ? (hunt.breath > 0 ? "RESPIRO SOSPESO" : "MIRA")
                            : hunt.wary ? "FERMO · TI OSSERVA" : hunt.warning ? "STA PER VOLTARSI" : "AVANZA"
                    )
                    .font(.system(.caption, design: .rounded, weight: .heavy))
                    .tracking(1.6)
                    .padding(.horizontal, 16).padding(.vertical, 9)
                    .background(
                        hunt.phase == .approach && (hunt.wary || hunt.warning)
                            ? Color(red: 0.6, green: 0.19, blue: 0.1) : ink.opacity(0.87), in: Capsule())
                } else {
                    Text(hunt.outcome)
                    .font(.system(size: 34, weight: .bold, design: .serif))
                    .shadow(radius: 4)
                    .minimumScaleFactor(0.7).lineLimit(1)
                }
            }
            .padding(16)
            if paused {
                ink.opacity(0.68)
                Text("In pausa").font(.largeTitle.bold())
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0).onChanged { value in
                guard hunt.phase == .aim, !paused else { return }
                guard size.width > 0, size.height > 0 else { return }
                let origin = dragStart ?? hunt.cursor
                dragStart = origin
                hunt.cursor = CGPoint(
                    x: min(0.96, max(0.04, origin.x + value.translation.width / size.width)),
                    y: min(0.92, max(0.08, origin.y + value.translation.height / size.height))
                )
            }.onEnded { _ in dragStart = nil }
        )
        .clipped()
    }

    @ViewBuilder
    private func controls(_ size: CGSize) -> some View {
        if paused {
            action("Riprendi", "play.fill") { paused = false }
            action("Rientra · Selvaggina × \(hunt.meat)", "tent", primary: false) { leave(quantity: hunt.meat) }
        } else {
            switch hunt.phase {
            case .loading, .lodge, .preparation, .tracking:
                EmptyView()
            case .approach:
                Text("\(hunt.animal) · \(hunt.distance) m").font(.title2.bold())
                challenge
                meter("Allerta", hunt.alarm, .orange)
                meter("Avvicinamento", hunt.approach, gold)
                Text("Tieni premuto per avanzare. Lascia quando alza la testa. Da vicino il bersaglio è più grande.")
                    .multilineTextAlignment(.center)
                Text(walking ? "In cammino…" : "Tieni premuto per avanzare")
                    .font(.headline).foregroundStyle(ink)
                    .frame(maxWidth: .infinity, minHeight: 54)
                    .background(walking ? ivory : gold, in: RoundedRectangle(cornerRadius: 14))
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in walking = true }
                            .onEnded { _ in walking = false }
                    )
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { walking.toggle() }
                action("Mira da qui · bonus distanza", "scope", primary: false) { hunt.takeAim() }
            case .aim:
                Text(hunt.rabbit ? "Segui la lepre" : "Segui il cervo").font(.title2.bold())
                challenge
                Text(
                    tutorial
                        ? "Trascina il mirino sul corpo della preda. Trattieni il fiato e spara quando il cerchio diventa dorato."
                        : "Trascina sul paesaggio per spostare il mirino. Mira al centro del corpo e scegli il momento del tiro."
                )
                .multilineTextAlignment(.center)
                meter("Fiato", hunt.usedBreath ? hunt.breath / 3 : 1, gold)
                HStack {
                    action("Trattieni", "lungs.fill", primary: false) { hunt.steady() }
                        .disabled(hunt.usedBreath).opacity(hunt.usedBreath ? 0.45 : 1)
                    action("Spara", "scope") {
                        guard !paused, scenePhase == .active, rifleError == nil, hunt.phase == .aim, size.width > 0, size.height > 0 else { return }
                        if !tutorial {
                            do {
                                remaining = try onFire()
                                hunt.outOfRounds = remaining == 0
                            } catch {
                                pause()
                                rifleError = error.localizedDescription
                                return
                            }
                        }
                        hunt.fire(in: size)
                        sounds.play(.shot, settings: settings)
                        if settings.vibrationEnabled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
                    }
                }
                Text(tutorial ? "Tutorial · Gli spari non consumano colpi." : "Colpi nel fucile · \(remaining ?? initialRounds)")
                Text("Un solo colpo · Trattieni il fiato per 3 secondi di mira stabile.")
                    .font(.footnote).foregroundStyle(gold).multilineTextAlignment(.center)
            case .result:
                Text("+\(hunt.gained) punti").font(.title.bold()).foregroundStyle(gold)
                Text(hunt.explanation).multilineTextAlignment(.center)
                statistics
                if hunt.outOfRounds { Text("Colpi esauriti").foregroundStyle(gold) }
                if hunt.finished {
                    Text("Record personale · \(record) pt   •   Sfide vinte · \(hunt.challengesWon)")
                        .font(.footnote).foregroundStyle(gold)
                    Text("Rientro al campo tra pochi istanti…")
                    action("Rientra subito", "tent.fill") { leave(quantity: hunt.meat) }
                } else {
                    action("Prossima lepre · \(hunt.completed + 1)/3", "hare.fill") {
                        hunt.nextHare()
                    }
                }
            }
        }
    }

    private var challenge: some View {
        Label("\(hunt.challenge.rawValue) · +125 pt", systemImage: "rosette")
            .font(.footnote.bold()).foregroundStyle(gold)
    }

    private var statistics: some View {
        HStack {
            Label("\(hunt.hits) su \(hunt.completed)", systemImage: "scope")
            Spacer()
            Label("Selvaggina × \(hunt.meat)", systemImage: "bag.fill")
        }
        .padding(14).background(ivory.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func meter(_ title: String, _ amount: Double, _ tint: Color) -> some View {
        HStack {
            Text(title).font(.caption.bold()).frame(width: 100, alignment: .leading)
            ProgressView(value: amount).tint(tint)
        }
    }

    private func action(_ title: String, _ icon: String, primary: Bool = true, perform: @escaping () -> Void)
        -> some View
    {
        Button(action: perform) {
            Label(title, systemImage: icon)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 50)
                .foregroundStyle(primary ? ink : ivory)
                .background(primary ? gold : ivory.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private func pause() {
        walking = false
        dragStart = nil
        paused = true
    }

    private func leave(quantity: Int) {
        guard !returned else { return }
        do {
            try onReturn(quantity)
            returned = true
        } catch {
            message = error.localizedDescription
        }
    }
}

#Preview("Caccia") {
    HuntingGameView { _ in }.environment(GameSettings())
}

