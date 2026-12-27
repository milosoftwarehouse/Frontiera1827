import SwiftUI

private func huntingPortraitVariant(for portrait: String) -> String {
    portrait == "FemaleCharacterBase" ? "FemaleCharacterSkin1" : "MaleCharacterSkin1"
}

/// Mantiene leggibili i titoli anche quando il lucchetto segnala una caccia bloccata.
private struct HuntingCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Le due metà dell’illustrazione corrispondono alle due prede dello stesso protagonista.
private struct HuntingIllustration: View {
    let portrait: String
    let quarry: HuntingExpedition.Quarry?

    var body: some View {
        GeometryReader { proxy in
            if let quarry {
                Image("Hunt" + huntingPortraitVariant(for: portrait))
                    .resizable()
                    .frame(width: proxy.size.width * 2, height: proxy.size.height)
                    .offset(x: quarry == .hare ? -proxy.size.width : 0)
            } else {
                Image("HuntingScene")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        }
        .aspectRatio(0.75, contentMode: .fit)
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Il passaggio dal campo al bosco riprende la cornice e la pergamena del riposo.
struct HuntingLodgeView: View {
    @Binding var hunt: HuntingExpedition
    let portrait: String
    let depart: (HuntingExpedition.Quarry) -> Void
    let leave: () -> Void
    private let paper = Color(red: 0.94, green: 0.85, blue: 0.68)
    private let ink = Color(red: 0.19, green: 0.10, blue: 0.055)
    private let gold = FrontierPalette.gold

    var body: some View {
        ZStack {
            Color.black
                .overlay {
                    Image(hunt.phase == .tracking ? hunt.trail.current?.artwork ?? "HuntingScene" : "HuntingScene")
                        .resizable().scaledToFill().opacity(0.37).accessibilityHidden(true)
                }
                .clipped().ignoresSafeArea()
            GeometryReader { proxy in
                ScrollView {
                    VStack(spacing: GameLayout.gap) {
                        if hunt.phase == .loading {
                            loading
                                .frame(maxWidth: min(330, max(180, (proxy.size.height - 175) * 2 / 3)))
                        } else {
                            HStack {
                                Image(portrait).resizable().scaledToFill()
                                    .frame(width: 50, height: 50).clipShape(Circle())
                                    .overlay(Circle().stroke(gold, lineWidth: 2))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("FRONTIERA   ·   1827").font(.caption2.bold()).tracking(2).foregroundStyle(gold)
                                    Text("Battuta di caccia").font(.system(.title2, design: .serif).bold())
                                }
                                Spacer()
                            }
                            Divider().overlay(gold)
                            switch hunt.phase {
                            case .lodge: choices
                            case .preparation: preparation
                            case .tracking: tracking
                            default: EmptyView()
                            }
                            Button(action: leave) {
                                Label("Rientra al campo", systemImage: "tent.fill")
                                    .padding(.horizontal, GameLayout.inset).frame(minHeight: 44)
                                    .background(.black.opacity(0.55), in: Capsule())
                            }
                        }
                    }
                    .frame(maxWidth: 650)
                    .padding(GameLayout.margin)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
                .id(hunt.phase)
            }
        }
        .font(.system(.subheadline, design: .serif))
        .foregroundStyle(paper)
        .buttonStyle(.plain)
        .multilineTextAlignment(.center)
    }

    private var loading: some View {
        VStack(spacing: 0) {
            Image("HuntDeparture" + huntingPortraitVariant(for: portrait))
                .resizable()
                .scaledToFit()
                .accessibilityLabel("Il personaggio si incammina nel bosco con il fucile in spalla.")
            VStack(spacing: 12) {
                Text("VERSO IL BOSCO").font(.headline).tracking(2)
                ProgressView().tint(ink)
                Text("Lasci il campo e imbocchi il sentiero…")
            }
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity).padding(.vertical, 22).background(paper)
        }
        .frame(maxWidth: 330)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold, lineWidth: 2))
        .task {
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            if hunt.phase == .loading { hunt.phase = .lodge }
        }
    }

    private var choices: some View {
        VStack(spacing: 16) {
            Text(hunt.prepared ? "La bisaccia è pronta. Scegli la tua preda." : "Prepara la bisaccia per sbloccare le due cacce.")
            HStack(alignment: .top, spacing: 7) {
                card("PREPARATI PER LA BATTUTA DI CACCIA", nil)
                card("VAI A CACCIA DI CERVI", .deer)
                card("VAI A CACCIA DI LEPRI", .hare)
            }
            VStack(alignment: .leading, spacing: 10) {
                Label("Cervo · Tre indizi, un solo tiro. Se lo trovi e lo colpisci, ottieni 3 porzioni.", systemImage: "scope")
                Label("Lepri · Tre prove. Ogni lepre presa vale 1 porzione.", systemImage: "hare.fill")
            }
            .multilineTextAlignment(.leading)
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 6))
        }
    }

    private func card(_ title: String, _ quarry: HuntingExpedition.Quarry?) -> some View {
        let locked = quarry != nil && !hunt.prepared
        let done = quarry == nil && hunt.prepared
        return Button {
            if let quarry { depart(quarry) } else { hunt.prepare() }
        } label: {
            VStack(spacing: 0) {
                HuntingIllustration(portrait: portrait, quarry: quarry)
                    .saturation(locked ? 0.68 : 1)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: locked ? "lock.fill" : done ? "checkmark" : "arrow.up.right")
                            .foregroundStyle(paper).padding(7).background(ink.opacity(0.88), in: Circle()).padding(5)
                    }
                Text(title)
                    .font(.system(size: 12, weight: .black, design: .serif))
                    .minimumScaleFactor(0.78).lineLimit(5)
                    .padding(.horizontal, 3).frame(maxWidth: .infinity, minHeight: 82)
                    .foregroundStyle(ink).background(paper)
            }
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(gold, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(HuntingCardStyle())
        .disabled(locked || done)
        .accessibilityLabel(title)
        .accessibilityValue(locked ? "Bloccata" : done ? "Completata" : "Disponibile")
    }

    private var preparation: some View {
        VStack(spacing: 15) {
            Text("La bisaccia").font(.title2.bold())
            if hunt.kit.studying {
                Text(hunt.kit.mistake ? "Ordine sbagliato. Memorizza di nuovo la sequenza." : "Memorizza gli oggetti da sinistra a destra. Poi riponili nello stesso ordine.")
                HStack(spacing: 4) {
                    ForEach(hunt.kit.order) { item in
                        VStack {
                            Image(systemName: item.symbol).font(.title2)
                            Text(item.rawValue).font(.caption.bold())
                        }
                        .frame(maxWidth: .infinity, minHeight: 84)
                        .background(ink.opacity(0.1), in: RoundedRectangle(cornerRadius: 5))
                    }
                }
                option("Ho memorizzato l’ordine") { hunt.kit.studying = false }
            } else {
                Text("Riponi gli oggetti nell’ordine che hai visto.")
                ProgressView(value: Double(hunt.kit.packed), total: 4).tint(ink)
                ForEach(HuntingKit.Item.allCases) { item in
                    let packed = hunt.kit.order.prefix(hunt.kit.packed).contains(item)
                    option(item.rawValue, symbol: packed ? "checkmark" : item.symbol) { hunt.pack(item) }
                        .disabled(packed).opacity(packed ? 0.45 : 1)
                }
            }
        }
        .padding(16).foregroundStyle(ink).background(paper, in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder private var tracking: some View {
        if let clue = hunt.trail.current {
            VStack(spacing: 12) {
                Color.clear.frame(height: 145)
                    .overlay { Image(clue.artwork).resizable().scaledToFill() }.clipped()
                    .overlay(alignment: .bottomLeading) {
                        Text("SULLE TRACCE   ·   \(hunt.trail.index + 1) / 3")
                            .font(.caption.bold()).padding(10).foregroundStyle(paper).background(ink.opacity(0.88))
                    }
                Text(clue.question).font(.headline)
                Text("Avvistamento · \(hunt.trail.chance)% finora").font(.caption.bold())
                ForEach(clue.options, id: \.self) { choice in
                    option(choice) { hunt.follow(choice) }
                }
            }
            .padding(14).foregroundStyle(ink).background(paper, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private func option(_ title: String, symbol: String = "chevron.right", action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol).font(.system(.subheadline, design: .serif).bold())
                .padding(8).frame(maxWidth: .infinity, minHeight: 48)
                .foregroundStyle(paper).background(ink, in: RoundedRectangle(cornerRadius: 5))
        }
    }
}


#Preview("Scelta della caccia") {
    HuntingLodgeView(hunt: .constant(HuntingExpedition(phase: .lodge)), portrait: "MaleCharacterBase", depart: { _ in }) {}
}

