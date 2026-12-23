import SwiftUI

private let campGold = Color(red: 0.94, green: 0.73, blue: 0.41)
private let campPaper = Color(red: 0.96, green: 0.87, blue: 0.69)

private struct CampLoadingCard: View {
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
                    .padding(.vertical, 22)
                    .background(Color(red: 0.94, green: 0.85, blue: 0.68))
                }
                .frame(maxWidth: min(330, max(180, (proxy.size.height - 175) * 2 / 3)))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(campGold, lineWidth: 2))
                .padding(16)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background {
            Color.black.overlay {
                Image(artwork).resizable().scaledToFill().opacity(0.37).accessibilityHidden(true)
            }.clipped().ignoresSafeArea()
        }
        .font(.system(.subheadline, design: .serif))
        .multilineTextAlignment(.center)
    }
}

private struct CampActivity<Content: View>: View {
    let introduction: CampLoadingCard
    let title: String
    let cancel: () -> Void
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
            VStack(spacing: 16) {
                Text("FRONTIERA   ·   1827")
                    .font(.caption.bold()).tracking(3).foregroundStyle(campGold)
                Text(title).font(.system(.title2, design: .serif).bold())
                content()
                Button("Annulla", action: cancel).padding(10)
            }
            .font(.system(.body, design: .serif))
            .multilineTextAlignment(.center)
            .foregroundStyle(campPaper)
            .frame(maxWidth: 450)
            .padding(20)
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
                artwork: (dismantling ? "CampPack" : "CampPitch") + portrait,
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

    var body: some View {
        VStack {
            Color.clear.aspectRatio(1, contentMode: .fit)
                .background(Image(artwork).resizable().scaledToFill())
                .clipped()
                .overlay {
                    GeometryReader { proxy in
                        let side = proxy.size.width
                        let dx = [0.24, 0.0, -0.24][step] * side
                        let reverse = artwork == "SetupTentScene" || artwork == "DismantleSuppliesScene"
                        let dy = (reverse ? -0.23 : 0.23) * side
                        let start = CGPoint(x: side * 0.5 - dx, y: side * 0.54 - dy)
                        let end = CGPoint(x: side * 0.5 + dx, y: side * 0.54 + dy)
                        let cursor = CGPoint(x: start.x + 2 * dx * fraction, y: start.y + 2 * dy * fraction)
                        ZStack {
                            Path { path in
                                path.move(to: start)
                                path.addLine(to: end)
                            }
                            .stroke(.black.opacity(0.55), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            Path { path in
                                path.move(to: start)
                                path.addLine(to: end)
                            }
                            .stroke(campPaper, style: StrokeStyle(lineWidth: 3, dash: [6, 6]))
                            Image(systemName: "scope").font(.largeTitle)
                                .padding(6).background(.black.opacity(0.65), in: Circle()).position(end)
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
                                    abs(x * dy - y * dx) > length * 42 {
                                    missed = true
                                }
                                if !missed {
                                    fraction = min(1, max(0, (x * dx + y * dy) / (2 * length * length)))
                                }
                            }
                            .onEnded { drag in
                                let hit = !missed && fraction > 0.8 &&
                                    hypot(drag.location.x - end.x, drag.location.y - end.y) < 44
                                fraction = 0
                                missed = false
                                if hit { success() }
                            })
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(campGold))
            Text(missed ? "Lascia e riparti dalla freccia." : "Trascina la freccia lungo la traccia fino al bersaglio.")
                .font(.callout.bold()).foregroundStyle(campGold)
        }
    }
}

struct IgnitionGameView: View {
    let portrait: String
    let cancel: () -> Void
    let complete: () -> Void
    @State private var strikes = 0
    @State private var meter = FireBlowMeter()
    @State private var attempt = 0

    var body: some View {
        CampActivity(
            introduction: CampLoadingCard(
                artwork: "CampIgnite" + portrait,
                heading: "LA PRIMA SCINTILLA",
                story: "Raduni l’esca asciutta e impugni l’acciarino…"
            ),
            title: meter.isComplete ? "Il fuoco è acceso" : "Accendi il fuoco",
            cancel: cancel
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
                            .font(.system(size: 44 + 50 * meter.progress))
                            .foregroundStyle(.yellow, .orange)
                            .shadow(color: .orange, radius: 8 + meter.inputLevel * 22)
                            .padding()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                ProgressView(value: meter.progress).tint(.orange)
                if meter.isComplete {
                    Button("Torna al campo", action: complete).buttonStyle(.borderedProminent)
                        .foregroundStyle(.black)
                } else if let error = meter.errorMessage {
                    Text(error)
                    Button("Riprova") { attempt += 1 }
                } else {
                    Text("Soffia verso il microfono per ravvivare la brace.")
                    ProgressView("Intensità del soffio", value: meter.inputLevel)
                }
            }
        }
        .task(id: strikes + attempt) {
            if strikes == 2 { await meter.start() }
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
    @State private var hits = 0
    @State private var feedback = "Segui l’indicatore del calore."
    @State private var start = Date.now

    private var roasting: Bool {
        if case .roast = challenge { return true }
        return false
    }

    var body: some View {
        CampActivity(
            introduction: CampLoadingCard(
                artwork: (roasting ? "CampRoast" : "CampStew") + portrait,
                heading: roasting ? "ALLA BRACE" : "IN PENTOLA",
                story: roasting ? "Avvicini la carne al calore delle braci…" : "Sistemi la pentola sul fuoco e prepari il mestolo…"
            ),
            title: challenge.title,
            cancel: cancel
        ) {
            Image("SetupFireScene").resizable().scaledToFill()
                .frame(height: 245).clipped()
                .overlay {
                    ZStack {
                        Circle().fill(.black.opacity(0.7)).frame(width: 136)
                        Image(systemName: roasting ? "fork.knife" : "frying.pan.fill")
                            .font(.system(size: 60))
                            .rotationEffect(.degrees(Double(hits) * (roasting ? 180 : 12)))
                            .animation(.easeInOut(duration: 0.35), value: hits)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
            Text(roasting ? "Arrosto alla brace" : "Cottura in pentola").font(.headline)
            Text("Premi quando l’indicatore entra nella zona dorata.")
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                let elapsed = context.date.timeIntervalSince(start)
                let position = (1 - cos(elapsed * (1.7 + Double(hits) * 0.3))) / 2
                let target = [0.65, 0.34, 0.55][min(hits, 2)]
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
                    Button(roasting ? "Gira la carne" : "Mescola") {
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
                    .disabled(hits >= 3)
                }
            }
            .onAppear { start = .now }
            Text("\(hits) / 3  ·  \(feedback)").foregroundStyle(campGold)
        }
    }
}
