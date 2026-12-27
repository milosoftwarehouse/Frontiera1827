import SwiftUI

private let campGold = Color(red: 0.94, green: 0.73, blue: 0.41)
private let campPaper = Color(red: 0.96, green: 0.87, blue: 0.69)

private func scenePortraitVariant(for portrait: String) -> String {
    portrait == "FemaleCharacterBase" ? "FemaleCharacterSkin1" : "MaleCharacterSkin1"
}

struct CampLoadingCard: View {
    let artwork: String
    let heading: String
    let story: String

    private let ink = Color(red: 0.19, green: 0.10, blue: 0.055)

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    Image(artwork)
                        .resizable()
                        .scaledToFit()
                        .accessibilityHidden(true)
                    VStack(spacing: 12) {
                        Text(heading).font(.headline).tracking(2)
                        ProgressView().tint(ink)
                        Text(story)
                    }
                    .foregroundStyle(ink)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, GameLayout.inset)
                    .background(Color(red: 0.94, green: 0.85, blue: 0.68))
                }
                .frame(maxWidth: min(440, max(180, (proxy.size.height - 148) * 2 / 3)))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(campGold, lineWidth: 2))
                .padding(GameLayout.margin)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            LinearGradient(
                colors: [
                    Color(red: 0.13, green: 0.10, blue: 0.07),
                    Color(red: 0.06, green: 0.065, blue: 0.055)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .font(.system(.subheadline, design: .serif))
        .multilineTextAlignment(.center)
    }
}

private struct CampActivity<Content: View>: View {
    let introduction: CampLoadingCard
    let title: String
    let cancel: (() -> Void)?
    @ViewBuilder let content: () -> Content
    @State private var loading = true

    var body: some View {
        if loading {
            introduction.task {
                do { try await Task.sleep(for: .seconds(3)) } catch { return }
                loading = false
            }
        } else {
            activity
        }
    }

    private var activity: some View {
        ScrollView {
            VStack(spacing: GameLayout.gap) {
                Text("FRONTIERA   ·   1827")
                    .font(.caption.bold()).tracking(3).foregroundStyle(campGold)
                Text(title).font(.system(.title2, design: .serif).bold())
                content()
                if let cancel { Button("Annulla", action: cancel).padding(10) }
            }
            .font(.system(.body, design: .serif))
            .multilineTextAlignment(.center)
            .foregroundStyle(campPaper)
            .frame(maxWidth: 450)
            .padding(GameLayout.margin)
            .frame(maxWidth: .infinity)
        }
        .background(LinearGradient(colors: [Color(red: 0.23, green: 0.14, blue: 0.08), .black],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .tint(campGold)
        .preferredColorScheme(.dark)
    }
}

struct CampTrailView: View {
    let portrait: String
    let artwork: String
    let title: String
    let instruction: String
    let phase: Int
    let step: Int
    let onCancel: () -> Void
    let onSuccess: () -> Void
    let dismantling: Bool

    var body: some View {
        CampActivity(
            introduction: CampLoadingCard(
                artwork: (dismantling ? "CampPack" : "CampPitch") + scenePortraitVariant(for: portrait),
                heading: dismantling ? "IN PARTENZA" : "IL NUOVO CAMPO",
                story: dismantling ? "Prima di ripartire, raccogli ogni traccia del bivacco…" : "Scegli un riparo tra gli alberi e prepari il campo…"
            ),
            title: title,
            cancel: onCancel
        ) {
            Text("FASE \(phase + 1) DI 3   ·   GESTO \(step + 1) DI 3")
                .font(.caption.monospaced().bold()).foregroundStyle(campGold)
            TrailScene(artwork: artwork, step: step, success: onSuccess)
                .id(phase * 3 + step)
            ProgressView(value: Double(phase * 3 + step), total: 9)
            Text(instruction)
        }
    }
}

private struct TrailScene: View {
    let artwork: String
    let step: Int
    let success: () -> Void
    @State private var fraction = 0.0
    @State private var missed = false
    @State private var taps = 0

    private var prompt: String {
        switch step {
        case 0: missed ? "Fuori traccia · riparti dalla freccia." : "Trascina lungo la traccia fino al punto indicato."
        case 1: "Tocca i tre punti nell’ordine illuminato."
        default: "Tieni premuto il gesto finché il lavoro è stabile."
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { proxy in
                let side = proxy.size.width
                ZStack {
                    Image(artwork).resizable().scaledToFill().frame(width: side, height: side).clipped()
                    if step == 0 {
                        dragInteraction(side: side)
                    } else if step == 1 {
                        tapInteraction(side: side)
                    } else {
                        holdInteraction(side: side)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(campGold))
            }
            .aspectRatio(1, contentMode: .fit)
            Text(prompt).font(.callout.bold()).foregroundStyle(campGold)
                .multilineTextAlignment(.center)
        }
        .onChange(of: step) { _, _ in taps = 0; fraction = 0; missed = false }
    }

    private func dragInteraction(side: CGFloat) -> some View {
        let dx = 0.24 * side
        let reverse = artwork == "SetupTentScene" || artwork == "SetupTentFemale"
            || artwork == "DismantleSuppliesScene" || artwork == "DismantleSuppliesFemale"
        let dy = (reverse ? -0.23 : 0.23) * side
        let start = CGPoint(x: side * 0.5 - dx, y: side * 0.54 - dy)
        let end = CGPoint(x: side * 0.5 + dx, y: side * 0.54 + dy)
        let cursor = CGPoint(x: start.x + 2 * dx * fraction, y: start.y + 2 * dy * fraction)
        return ZStack {
            Path { $0.move(to: start); $0.addLine(to: end) }
                .stroke(.black.opacity(0.6), style: StrokeStyle(lineWidth: 13, lineCap: .round))
            Path { $0.move(to: start); $0.addLine(to: end) }
                .stroke(campPaper, style: StrokeStyle(lineWidth: 3, dash: [6, 6]))
            Image(systemName: "scope").font(.largeTitle).padding(6)
                .background(.black.opacity(0.7), in: Circle()).position(end)
            Image(systemName: "arrow.right").font(.title2.bold())
                .rotationEffect(.radians(atan2(dy, dx)))
                .foregroundStyle(.black).frame(width: 50, height: 50)
                .background(campGold, in: Circle()).position(cursor)
        }
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: 0)
            .onChanged { drag in
                let x = drag.location.x - start.x
                let y = drag.location.y - start.y
                let length = hypot(dx, dy)
                if hypot(drag.startLocation.x - start.x, drag.startLocation.y - start.y) > 40 ||
                    abs(x * dy - y * dx) > length * 42 { missed = true }
                if !missed { fraction = min(1, max(0, (x * dx + y * dy) / (2 * length * length))) }
            }
            .onEnded { drag in
                let hit = !missed && fraction > 0.8 && hypot(drag.location.x - end.x, drag.location.y - end.y) < 44
                fraction = 0
                missed = false
                if hit { success() }
            })
        .accessibilityLabel("Trascina lungo la traccia fino al punto indicato")
        .accessibilityAction { success() }
    }

    private func tapInteraction(side: CGFloat) -> some View {
        let points = [CGPoint(x: 0.3, y: 0.35), CGPoint(x: 0.68, y: 0.48), CGPoint(x: 0.48, y: 0.72)]
        return ZStack {
            ForEach(0..<points.count, id: \.self) { index in
                let active = index == taps
                Button {
                    guard active else { taps = 0; return }
                    if taps == points.count - 1 { taps = 0; success() } else { taps += 1 }
                } label: {
                    ZStack {
                        Circle().fill(active ? campGold : .black.opacity(0.72))
                        Circle().stroke(campPaper, lineWidth: 2)
                        Text("\(index + 1)").font(.headline.bold()).foregroundStyle(active ? .black : campPaper)
                    }
                    .frame(width: side * 0.15, height: side * 0.15)
                    .shadow(color: active ? campGold.opacity(0.8) : .clear, radius: 12)
                }
                .buttonStyle(.plain)
                .position(x: points[index].x * side, y: points[index].y * side)
                .accessibilityLabel("Punto \(index + 1)")
            }
        }
        .frame(width: side, height: side)
    }

    private func holdInteraction(side: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18).fill(.black.opacity(0.56))
                .frame(width: side * 0.52, height: side * 0.34)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(campGold, lineWidth: 2))
            VStack(spacing: 10) {
                Image(systemName: "hand.point.up.left.fill").font(.system(size: 38))
                Text("TIENI PREMUTO").font(.caption.bold()).tracking(1)
                Text("Stabilizza il lavoro per un momento.")
                    .font(.caption2)
            }
            .foregroundStyle(campPaper)
        }
        .frame(width: side, height: side)
        .contentShape(Rectangle())
        .onLongPressGesture(minimumDuration: 0.9, maximumDistance: 30, perform: success)
        .accessibilityLabel("Tieni premuto per stabilizzare il lavoro")
        .accessibilityAction { success() }
    }
}

struct IgnitionGameView: View {
    let portrait: String
    let cancel: () -> Void
    let complete: () -> Void
    @State private var strikes = 0
    @State private var meter = FireBlowMeter()
    @State private var fanCount = 0

    private var flameProgress: Double { max(meter.progress, Double(fanCount) / 5) }
    private var lit: Bool { meter.isComplete || fanCount == 5 }
    @State private var attempt = 0

    var body: some View {
        CampActivity(
            introduction: CampLoadingCard(
                artwork: "CampIgnite" + scenePortraitVariant(for: portrait),
                heading: "LA PRIMA SCINTILLA",
                story: "Raduni l’esca asciutta e impugni l’acciarino…"
            ),
            title: lit ? "Il fuoco è acceso" : "Accendi il fuoco",
            cancel: lit ? nil : cancel
        ) {
            if strikes < 2 {
                TrailScene(artwork: "FireIgnitionScene", step: strikes == 0 ? 0 : 2) {
                    strikes += 1
                }
                .id(strikes)
                Text("Sfrega l’acciarino sull’esca · \(strikes) / 2")
            } else {
                Image("FireIgnitionScene").resizable().scaledToFit()
                    .overlay(alignment: .bottom) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 44 + 50 * flameProgress))
                            .foregroundStyle(.yellow, .orange)
                            .shadow(color: .orange, radius: 8 + meter.inputLevel * 22)
                            .padding()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                ProgressView(value: flameProgress).tint(.orange)
                if lit {
                    Button("Torna al campo", action: complete).buttonStyle(.borderedProminent)
                        .foregroundStyle(.black)
                } else if let error = meter.errorMessage {
                    Text(error)
                    Button("Riprova") { attempt += 1 }
                } else {
                    Text("Soffia verso il microfono per ravvivare la brace.")
                    ProgressView("Intensità del soffio", value: meter.inputLevel)
                }
                if !lit {
                    Button("Fai vento a mano · \(fanCount)/5") {
                        fanCount = min(5, fanCount + 1)
                        if lit { meter.stop() }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .task(id: lit ? -1 : strikes + attempt) {
            if strikes == 2 && !lit { await meter.start() }
        }
        .onDisappear { meter.stop() }
    }
}

enum CookingChallenge: Identifiable {
    case pot(CampCookingRecipe)
    case roast(WorldObject)

    var id: String {
        switch self {
        case .pot(let recipe): "pot-\(recipe.id)"
        case .roast(let meat): "roast-\(meat.id)"
        }
    }

    var title: String {
        switch self {
        case .pot(let recipe): recipe.name
        case .roast(let meat): meat.name
        }
    }
}

struct CookingGameView: View {
    let portrait: String
    let challenge: CookingChallenge
    let cancel: () -> Void
    let complete: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var hits = 0
    @State private var feedback = "Segui l’indicatore del calore."
    @State private var start = Date.now

    private var trout: Bool {
        if case .roast(let item) = challenge { return item.customProperties["campObjectKey"] == "lake_trout" }
        return false
    }

    private var roasting: Bool {
        if case .roast = challenge { return true }
        return false
    }

    private var cookingArtwork: String {
        trout ? "LakeFishEnd" : (roasting ? "CampRoast" : "CampStew") + scenePortraitVariant(for: portrait)
    }

    var body: some View {
        CampActivity(
            introduction: CampLoadingCard(
                artwork: cookingArtwork,
                heading: roasting ? "ALLA BRACE" : "IN PENTOLA",
                story: trout ? "Sistemi la trota sopra le braci…" : roasting ? "Avvicini la carne al calore delle braci…" : "Sistemi la pentola sul fuoco e prepari il mestolo…"
            ),
            title: challenge.title,
            cancel: cancel
        ) {
            Image(decorative: cookingArtwork)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 360)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(campGold.opacity(0.65)))
            Label(roasting ? "Arrosto alla brace" : "Cottura in pentola",
                  systemImage: roasting ? "fork.knife" : "frying.pan.fill")
                .font(.headline)
            let guided = reduceMotion || voiceOver
            Text(guided ? "Completa tre gesti per terminare la cottura." : "Premi quando l’indicatore entra nella zona dorata.")
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: guided)) { context in
                let elapsed = context.date.timeIntervalSince(start)
                let target = [0.65, 0.34, 0.55][min(hits, 2)]
                let position = guided ? target : (1 - cos(elapsed * (1.7 + Double(hits) * 0.3))) / 2
                VStack(spacing: 18) {
                    GeometryReader { proxy in
                        let width = proxy.size.width
                        Capsule().fill(.white.opacity(0.17))
                        Capsule().fill(campGold).frame(width: width * 0.3)
                            .position(x: width * target, y: 12)
                        Capsule().fill(.white).frame(width: 7, height: 34)
                            .shadow(color: .black, radius: 2)
                            .position(x: width * position, y: 12)
                    }
                    .frame(height: 24)
                    Button(trout ? "Gira la trota" : roasting ? "Gira la carne" : "Mescola") {
                        guard hits < 3 else { return }
                        if abs(position - target) <= 0.15 {
                            if hits == 2 {
                                hits = 3
                                complete()
                            } else {
                                hits += 1
                                feedback = roasting ? "Doratura uniforme!" : "La cottura procede bene."
                                start = .now
                            }
                        } else {
                            feedback = position < target ? "Calore insufficiente. Riprova." : "Troppo caldo! Aspetta che scenda."
                        }
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large).foregroundStyle(.black)
                    .accessibilityValue("\(hits) di 3")
                    .disabled(hits >= 3)
                }
            }
            .onAppear { start = .now }
            Text(guided ? "Gesti completati · \(hits) / 3" : "\(hits) / 3  ·  \(feedback)").foregroundStyle(campGold)
        }
    }
}
