import SwiftUI

/// Percorso illustrato condiviso dalle due attività dell’accetta.
struct WoodcuttingGameView: View {
    let portrait: String
    let complete: (WoodcuttingGame.Mode) throws -> Bool
    let close: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var game: WoodcuttingGame
    @State private var sounds = HuntingSounds()
    @State private var hint = false
    @State private var anotherLog = false
    @State private var problem: String?

    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let ink = Color(red: 0.19, green: 0.10, blue: 0.05)
    private let gold = FrontierPalette.gold

    init(mode: WoodcuttingGame.Mode, portrait: String,
         complete: @escaping (WoodcuttingGame.Mode) throws -> Bool, close: @escaping () -> Void) {
        self.portrait = portrait
        self.complete = complete
        self.close = close
        _game = State(initialValue: WoodcuttingGame(mode: mode))
    }

    private var forest: Bool { game.mode == .forest }
    private var scenePortrait: String {
        portrait == "FemaleCharacterBase" ? "FemaleCharacterSkin1" : "MaleCharacterSkin1"
    }
    private var title: String {
        switch game.phase {
        case .loading: forest ? "Verso il bosco" : "Alla catasta"
        case .search: "Nel sottobosco"
        case .trim: "Il taglio del ramo"
        case .split: "Spacca il ciocco"
        case .reward, .summary: forest ? "Ritorno al campo" : "Legna pronta"
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(490, proxy.size.width - 32, max(240, proxy.size.height - 310))
            ScrollView {
                VStack(spacing: GameLayout.gap) {
                    if game.phase == .loading || game.phase == .summary {
                        illustratedCard
                            .frame(maxWidth: min(335, max(180, (proxy.size.height - 250) * 0.75)))
                    } else {
                        HStack(spacing: 12) {
                            Image(portrait).resizable().scaledToFill()
                                .frame(width: 48, height: 48).clipShape(Circle())
                                .overlay(Circle().stroke(gold, lineWidth: 2))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("FRONTIERA   ·   1827").font(.caption2.bold()).tracking(2).foregroundStyle(gold)
                                Text(title).font(.system(.title2, design: .serif).bold())
                            }
                            Spacer()
                        }
                        switch game.phase {
                        case .search:
                            search(width: min(side, max(220, (proxy.size.height - 315) * 0.8)))
                        case .trim:
                            WoodNotchView(game: $game)
                                .frame(width: side, height: side)
                            instructions("Segui la freccia con il dito. Attraversa la tacca alternando i due lati.")
                        case .split:
                            WoodSplittingView(game: $game, side: side)
                        case .reward:
                            ProgressView().tint(gold)
                        default: EmptyView()
                        }
                        if game.phase == .trim || game.phase == .split {
                            HStack {
                                Text("Colpi a segno").bold()
                                ProgressView(value: Double(game.hits), total: Double(game.required)).tint(gold)
                                Text("\(game.hits) / \(game.required)").monospacedDigit()
                            }
                            if !game.feedback.isEmpty {
                                Text(game.feedback).foregroundStyle(gold).font(.callout.bold())
                            }
                        }
                    }
                    if game.phase != .loading && game.phase != .reward {
                        Button(action: close) {
                            Label("Rientra al campo", systemImage: "tent.fill")
                                .padding(.horizontal, GameLayout.inset).frame(minHeight: 44)
                                .background(.black.opacity(0.55), in: Capsule())
                        }
                    }
                }
                .frame(maxWidth: 520).padding(GameLayout.margin)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(game.phase)
        }
        .background {
            Color.black.overlay {
                Image(forest ? "ForestOutingScene" : "WoodcuttingScene")
                    .resizable().scaledToFill().opacity(0.24).accessibilityHidden(true)
            }.clipped().ignoresSafeArea()
        }
        .font(.system(.subheadline, design: .serif))
        .multilineTextAlignment(.center)
        .foregroundStyle(paper)
        .buttonStyle(.plain)
        .interactiveDismissDisabled()
        .task(id: game.phase) {
            if game.phase == .loading {
                do { try await Task.sleep(for: .seconds(3)) } catch { return }
                game.start()
            }
        }
        .onChange(of: game.hits) { _, count in
            guard count > 0 else { return }
            sounds.play(.wood, settings: settings)
            if settings.vibrationEnabled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
            if game.phase == .reward {
                do {
                    anotherLog = try complete(game.mode)
                    game.confirmReward()
                } catch {
                    problem = error.localizedDescription
                }
            }
        }
        .onChange(of: game.misses) { _, count in
            guard count > 0 else { return }
            HapticManager.shared.buttonTap(settings: settings)
            sounds.play(.step, settings: settings)
        }
        .alert("Operazione non riuscita", isPresented: Binding(
            get: { problem != nil }, set: { if !$0 { problem = nil } }
        )) {
            Button("Rientra al campo", action: close)
        } message: { Text(problem ?? "") }
    }

    private var illustratedCard: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                Image("WoodJourney" + scenePortrait)
                    .resizable().frame(width: proxy.size.width * 2, height: proxy.size.height)
                    .offset(x: forest ? 0 : -proxy.size.width)
            }
            .aspectRatio(0.75, contentMode: .fit).clipped().accessibilityHidden(true)
            VStack(spacing: 11) {
                Text(title.uppercased()).font(.headline).tracking(1)
                if game.phase == .loading {
                    ProgressView().tint(ink)
                    Text(forest ? "Segui il sentiero in cerca di legna asciutta…" : "Sistema il ciocco sul ceppo…")
                } else {
                    Text(forest ? "Hai portato alla catasta un ciocco e le foglie secche per il fuoco."
                         : "Hai riposto due pezzi di legna tagliata nella catasta.")
                    Text("Colpi a segno · \(game.hits) su \(game.hits + game.misses)").font(.caption.bold())
                    if anotherLog {
                        Button("TAGLIA UN ALTRO CIOCCO") {
                            anotherLog = false
                            game = WoodcuttingGame(mode: .camp)
                            game.start()
                        }
                        .font(.caption.bold()).foregroundStyle(paper)
                        .padding(14).background(ink, in: RoundedRectangle(cornerRadius: 5))
                    }
                }
            }
            .foregroundStyle(ink).padding(16).frame(maxWidth: .infinity).background(paper)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold, lineWidth: 2))
        .shadow(radius: 12)
    }

    private func search(width: CGFloat) -> some View {
        VStack(spacing: 12) {
            WoodForagingView(found: game.found, hint: hint) { item in
                game.collect(item)
                HapticManager.shared.buttonTap(settings: settings)
                sounds.play(.rustle, settings: settings)
            }
            .frame(width: width, height: width * 1.25)
            HStack {
                Label(game.found.contains(.branch) ? "Ramo trovato" : "Ramo · 0/1", systemImage: "tree.fill")
                Spacer()
                Label("Foglie · \(game.leaves)/3", systemImage: "leaf.fill")
            }.font(.subheadline.bold()).foregroundStyle(gold)
            if game.ready {
                Button("RICAVA IL CIOCCO") { game.startCutting() }
                    .font(.headline).foregroundStyle(ink).frame(maxWidth: .infinity, minHeight: 50)
                    .background(paper, in: RoundedRectangle(cornerRadius: 6))
            } else {
                instructions("Tocca il ramo caduto e i tre gruppi di foglie secche color rame.")
                Button(hint ? "Nascondi indizi" : "Mostra dove cercare") { hint.toggle() }
                    .frame(minHeight: 44).underline()
            }
        }
    }

    private func instructions(_ text: String) -> some View {
        Text(text).font(.body).padding(12).frame(maxWidth: .infinity)
            .foregroundStyle(ink).background(paper, in: RoundedRectangle(cornerRadius: 6))
    }
}

#Preview("Bosco") {
    WoodcuttingGameView(mode: .forest, portrait: "FemaleCharacterBase", complete: { _ in false }) {}
        .environment(GameSettings())
}
