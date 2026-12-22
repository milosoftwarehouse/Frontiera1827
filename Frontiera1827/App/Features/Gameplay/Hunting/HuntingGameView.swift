import SwiftUI

struct HuntingGameView: View {
    let onReturn: (Int) throws -> Void
    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @State private var hunt = HuntingExpedition()
    @State private var walking = false
    @State private var sounds = HuntingSounds()
    @State private var paused = false
    @State private var dragStart: CGPoint?
    @State private var message: String?
    @State private var returned = false
    @AppStorage("huntingPersonalBest") private var record = 0

    private let ink = Color(red: 0.045, green: 0.105, blue: 0.10)
    private let gold = Color(red: 0.98, green: 0.78, blue: 0.43)
    private let ivory = Color(red: 1, green: 0.94, blue: 0.81)

    var body: some View {
        GeometryReader { proxy in
            let wide = proxy.size.width > proxy.size.height
            let size = CGSize(width: wide ? proxy.size.width * 0.62 : proxy.size.width,
                              height: wide ? proxy.size.height : proxy.size.height * 0.54)
            let layout = wide ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
            layout {
                field(size)
                    .frame(width: size.width, height: size.height)
                ScrollView {
                    VStack(spacing: 13) {
                        controls(size)
                    }
                    .padding(18)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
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
            if phase == .result && !hunt.training { record = max(record, hunt.points) }
        }
        .alert("Bisaccia non disponibile", isPresented: Binding(
            get: { message != nil }, set: { if !$0 { message = nil } }
        )) {
            Button("Resta qui", role: .cancel) {}
            Button("Rientra senza carne", role: .destructive) { leave(quantity: 0) }
        } message: { Text(message ?? "") }
    }

    private func field(_ size: CGSize) -> some View {
        ZStack {
            HuntingLandscape(hunt: hunt)
            LinearGradient(colors: [.black.opacity(0.66), .clear, .clear, .black.opacity(0.48)],
                           startPoint: .top, endPoint: .bottom)
            if hunt.phase == .aim && !paused {
                let aim = hunt.sight(in: size)
                ZStack {
                    Circle().stroke(.black.opacity(0.7), lineWidth: 3)
                    Circle().stroke(ivory, lineWidth: 1.4)
                    Rectangle().frame(width: 62, height: 1)
                    Rectangle().frame(width: 1, height: 62)
                    Circle().fill(.red).frame(width: 5, height: 5)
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
                    Label(hunt.training ? "LIBERA" : "PISTA \(min(6, hunt.completed + (hunt.active || hunt.phase == .trail ? 1 : 0)))/6",
                          systemImage: "map")
                    Spacer()
                    Text("\(hunt.points) PT").foregroundStyle(gold)
                    Spacer()
                    Button { hunt.active ? pause() : leave(quantity: hunt.meat) } label: {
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
                    Text(hunt.phase == .aim ? (hunt.breath > 0 ? "RESPIRO SOSPESO" : "MIRA") :
                         hunt.wary ? "FERMO · TI OSSERVA" : hunt.warning ? "STA PER VOLTARSI" : "AVANZA")
                        .font(.system(.caption, design: .rounded, weight: .heavy))
                        .tracking(1.6)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(hunt.phase == .approach && (hunt.wary || hunt.warning) ? Color(red: 0.6, green: 0.19, blue: 0.1) : ink.opacity(0.87), in: Capsule())
                } else {
                    Text(hunt.phase == .trail ? "Sulle tracce" : hunt.phase == .summary ? "Diario di caccia" : hunt.outcome)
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
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { value in
            guard hunt.phase == .aim, !paused else { return }
            let origin = dragStart ?? hunt.cursor
            dragStart = origin
            hunt.cursor = CGPoint(
                x: min(0.96, max(0.04, origin.x + value.translation.width / size.width)),
                y: min(0.92, max(0.08, origin.y + value.translation.height / size.height))
            )
        }.onEnded { _ in dragStart = nil })
        .clipped()
    }

    @ViewBuilder
    private func controls(_ size: CGSize) -> some View {
        if paused {
            action("Riprendi", "play.fill") { paused = false }
            action("Rientra · \(hunt.meat) carne", "tent", primary: false) { leave(quantity: hunt.meat) }
        } else {
            switch hunt.phase {
            case .trail:
                if hunt.completed == 0 {
                    Picker("Battuta", selection: $hunt.training) {
                        Text("Battuta · 6 piste").tag(false)
                        Text("Caccia libera").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .preferredColorScheme(.dark)
                }
                Text(hunt.training ? "Allenamento senza limiti, senza ricompense." : "Scegli una pista · Cervo 3 carne, coniglio 1")
                    .font(.footnote).foregroundStyle(gold)
                ForEach(HuntingExpedition.Habitat.allCases) { choice in
                    Button {
                        hunt.begin(choice)
                        HapticManager.shared.buttonTap(settings: settings)
                    } label: {
                        HStack(spacing: 14) {
                            Image(choice.artwork)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 54, height: 40)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(choice.rawValue).font(.headline)
                                Text(choice.detail).font(.caption).opacity(0.84)
                            }
                            Spacer()
                            Text("\(choice.bonus) pt").foregroundStyle(gold)
                            Image(systemName: "chevron.right").font(.caption)
                        }
                        .padding(12)
                        .background(ivory.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))
                    }
                    .buttonStyle(.plain)
                }
                Text("Record battuta · \(record) pt").font(.footnote).foregroundStyle(gold)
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
                    .gesture(DragGesture(minimumDistance: 0)
                        .onChanged { _ in walking = true }
                        .onEnded { _ in walking = false })
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { walking.toggle() }
                action("Mira da qui · bonus distanza", "scope", primary: false) { hunt.takeAim() }
            case .aim:
                Text("Segui il \(hunt.animal.lowercased())").font(.title2.bold())
                challenge
                Text("Trascina sul paesaggio per spostare il mirino. Mira al centro del corpo e scegli il momento del tiro.")
                    .multilineTextAlignment(.center)
                meter("Fiato", hunt.usedBreath ? hunt.breath / 3 : 1, gold)
                HStack {
                    action("Trattieni", "lungs.fill", primary: false) { hunt.steady() }
                        .disabled(hunt.usedBreath).opacity(hunt.usedBreath ? 0.45 : 1)
                    action("Spara", "scope") {
                        hunt.fire(in: size)
                        sounds.play(.shot, settings: settings)
                        if settings.vibrationEnabled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
                    }
                }
                Text("Un solo colpo · Trattieni il fiato per 3 secondi di mira stabile.")
                    .font(.footnote).foregroundStyle(gold).multilineTextAlignment(.center)
            case .result:
                Text("+\(hunt.gained) punti").font(.title.bold()).foregroundStyle(gold)
                Text(hunt.explanation).multilineTextAlignment(.center)
                statistics
                if hunt.training || hunt.completed < 6 {
                    action("Scegli la prossima pista", "map.fill") { hunt.phase = .trail }
                }
                action("Diario di caccia", "book.fill", primary: !hunt.training && hunt.completed == 6) { hunt.phase = .summary }
            case .summary:
                Text("\(hunt.points) punti").font(.title.bold()).foregroundStyle(gold)
                statistics
                Text("Serie migliore · \(hunt.bestStreak)   /   Precisione · \(100 * hunt.hits / max(1, hunt.completed))%")
                Text("Sfide completate · \(hunt.challengesWon)")
                if !hunt.training { Text("Record personale · \(record) pt").foregroundStyle(gold) }
                action("Rientra al campo", "tent.fill") { leave(quantity: hunt.meat) }
                if hunt.training || hunt.completed < 6 {
                    action("Continua la caccia", "arrow.right", primary: false) { hunt.phase = .trail }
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
            Label("\(hunt.meat) carne", systemImage: "bag.fill")
        }
        .padding(14).background(ivory.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private func meter(_ title: String, _ amount: Double, _ tint: Color) -> some View {
        HStack {
            Text(title).font(.caption.bold()).frame(width: 100, alignment: .leading)
            ProgressView(value: amount).tint(tint)
        }
    }

    private func action(_ title: String, _ icon: String, primary: Bool = true, perform: @escaping () -> Void) -> some View {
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