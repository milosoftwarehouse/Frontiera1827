import SwiftUI

enum HorseCareAction {
    case brushCoat
    case brushMane
    case pickHoof
    case feed(UUID)
    case water(UUID)
    case cleanTack
    case calm
    case rest
}

private enum HorseCareStation: String, CaseIterable, Identifiable {
    case review, coat, mane, hooves, feed, water, tack, cargo, calm, record

    var id: String { rawValue }

    var title: String {
        switch self {
        case .review: "Visita"
        case .coat: "Mantello"
        case .mane: "Criniera"
        case .hooves: "Zoccoli"
        case .feed: "Cibo"
        case .water: "Acqua"
        case .tack: "Finimenti"
        case .cargo: "Bisacce"
        case .calm: "Riposo"
        case .record: "Registro"
        }
    }

    var symbol: String {
        switch self {
        case .review: "eye"
        case .coat: "sparkles"
        case .mane: "wind"
        case .hooves: "shoe"
        case .feed: "leaf"
        case .water: "drop"
        case .tack: "saddle"
        case .cargo: "shippingbox"
        case .calm: "heart"
        case .record: "book.closed"
        }
    }

    var artwork: String {
        switch self {
        case .review: "HorseCareHealth"
        case .coat: "HorseCareCoat"
        case .mane: "HorseCareMane"
        case .hooves: "HorseCareFrontHoof"
        case .feed: "HorseCareFeed"
        case .water: "HorseCareWater"
        case .tack: "HorseCareTack"
        case .cargo: "HorseCareSaddlebags"
        case .calm: "HorseCareRest"
        case .record: "HorseCareOverview"
        }
    }

    var instruction: String {
        switch self {
        case .review: "Controlla occhi, respiro, gambe e mantello prima di scegliere come intervenire."
        case .coat: "Segui il pelo con la striglia: spalla, fianco e groppa, senza premere sulle ossa."
        case .mane: "Districa criniera e coda con passate lunghe, dalle punte verso l’alto."
        case .hooves: "Solleva uno zoccolo alla volta e libera con cura la terra dalla suola."
        case .feed: "Scegli una razione dalle provviste portate con te e offrila al cavallo."
        case .water: "Prendi acqua dall’inventario. Il cavallo berrà quanto gli serve e il resto resterà nell’otre."
        case .tack: "Controlla sella, sottopancia e redini. Pulisci il cuoio e verifica che non prema."
        case .cargo: "Apri le bisacce, recupera ciò che ti serve o sistema il carico per il prossimo tratto."
        case .calm: "Resta accanto al cavallo e mantieni una mano ferma finché si rilassa."
        case .record: "Rivedi le condizioni e gli interventi registrati in questa visita."
        }
    }
}

struct HorseGroomingView: View {
    let portrait: String
    let status: HorseCareStatus
    let feedOptions: [WorldObject]
    let waterOptions: [WorldObject]
    let carriedItems: [WorldObject]
    let saddlebags: [WorldObject]
    let saddlebagContents: [UUID: [WorldObject]]
    let apply: (HorseCareAction) throws -> String
    let onCoatCareCompleted: () -> Void
    let storeInSaddlebag: (UUID, UUID) throws -> String
    let retrieveFromSaddlebag: (UUID) throws -> String
    let close: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var loading = true
    @State private var station: HorseCareStation = .review
    @State private var inspected: Set<String> = []
    @State private var stroke = 0
    @State private var hoof = 0
    @State private var hoofLifted = false
    @State private var hoofDebris = 0
    @State private var selectedFeedID: UUID?
    @State private var selectedWaterID: UUID?
    @State private var selectedBagID: UUID?
    @State private var careActions = 0
    @State private var feedback = "Inizia da una breve visita: il cavallo ti dirà dove ha bisogno di aiuto."
    @State private var problem: String?
    @State private var report: [String] = []

    private let gold = FrontierPalette.gold
    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let ink = Color(red: 0.18, green: 0.11, blue: 0.07)

    private var progress: Double { min(1, Double(careActions) / 12) }

    private var stationArtwork: String {
        let suffix = portrait == "FemaleCharacterBase" ? "Female" : "Male"
        let pairedArtwork: [HorseCareStation: String] = [
            .review: "HorseCareHealth",
            .coat: "HorseCareCoat",
            .mane: "HorseCareMane",
            .hooves: "HorseCareHoof",
            .feed: "HorseCareFeed",
            .water: "HorseCareWater",
            .tack: "HorseCareTack",
            .cargo: "HorseCareSaddlebags",
            .calm: "HorseCareRest"
        ]
        guard let artwork = pairedArtwork[station] else { return station.artwork }
        return artwork + suffix
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color(red: 0.055, green: 0.085, blue: 0.075).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        header
                        statusBoard
                        if loading {
                            introduction
                        } else {
                            stationPicker
                            artworkCard
                            Text(station.instruction)
                                .font(.system(.subheadline, design: .serif, weight: .medium))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            stationContent
                            feedbackCard
                            ProgressView(value: progress)
                                .tint(gold)
                            HStack {
                                Text("Interventi registrati")
                                Spacer()
                                Text("\(careActions)").monospacedDigit()
                            }
                            .font(.caption.bold()).foregroundStyle(gold)
                        }
                        Button(action: close) {
                            Label("Rientra alla scena", systemImage: "arrow.uturn.backward")
                                .font(.system(.subheadline, design: .serif).bold())
                                .frame(maxWidth: .infinity, minHeight: 48)
                                .background(ink, in: RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.7)))
                        }
                        .buttonStyle(.plain)
                    }
                    .foregroundStyle(paper)
                    .padding(16)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .font(.system(.body, design: .serif))
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
        .task {
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            loading = false
        }
        .alert("Operazione non riuscita", isPresented: Binding(
            get: { problem != nil }, set: { if !$0 { problem = nil } }
        )) {
            Button("Continua la visita", role: .cancel) { problem = nil }
        } message: {
            Text(problem ?? "")
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(portrait).resizable().scaledToFill()
                .frame(width: 52, height: 52).clipShape(Circle())
                .overlay(Circle().stroke(gold, lineWidth: 2))
                .accessibilityLabel("Ritratto del protagonista")
            VStack(alignment: .leading, spacing: 3) {
                Text("FRONTIERA   ·   1827")
                    .font(.caption2.bold()).tracking(2).foregroundStyle(gold)
                Text(loading ? "La cura del cavallo" : station.title)
                    .font(.system(.title2, design: .serif).bold())
            }
            Spacer()
            Button(action: close) {
                Image(systemName: "xmark").font(.headline.bold())
                    .frame(width: 44, height: 44)
                    .background(ink.opacity(0.9), in: Circle())
            }
            .accessibilityLabel("Chiudi la gestione del cavallo")
        }
    }

    private var statusBoard: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                careMeter("Salute", status.condition, "heart.fill")
                careMeter("Fieno", status.feed, "leaf.fill")
                careMeter("Acqua", status.water, "drop.fill")
            }
            HStack(spacing: 8) {
                careMeter("Mantello", status.coat, "sparkles")
                careMeter("Zoccoli", status.hooves, "shoe")
                careMeter("Finimenti", status.tack, "saddle")
                careMeter("Fiducia", status.trust, "hand.raised.fill")
            }
        }
        .padding(10)
        .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 13))
        .accessibilityElement(children: .contain)
    }

    private func careMeter(_ title: String, _ amount: Double, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon).font(.caption2.bold()).lineLimit(1)
            ProgressView(value: min(100, max(0, amount)), total: 100).tint(amount < 30 ? .orange : gold)
            Text("\(Int(amount))%").font(.caption2.monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var introduction: some View {
        VStack(spacing: 12) {
            Image("HorseCareOverview").resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold))
                .accessibilityLabel("Il cavallo baio riposa presso il campo")
            Text("UNA GIORNATA IN SELLA COMINCIA A TERRA")
                .font(.system(.headline, design: .serif).bold()).tracking(1)
                .multilineTextAlignment(.center)
            Text("Controlla il tuo compagno, curalo con gesti precisi, prepara il carico e parti con tutto in ordine.")
                .multilineTextAlignment(.center)
            ProgressView().tint(gold)
            Text("La visita si apre tra poco…").font(.caption).foregroundStyle(gold)
        }
        .padding(14)
        .background(ink.opacity(0.88), in: RoundedRectangle(cornerRadius: 14))
    }

    private var stationPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 7) {
                ForEach(HorseCareStation.allCases) { item in
                    Button {
                        station = item
                        stroke = 0
                        if item == .hooves {
                            hoof = 0
                            hoofLifted = false
                            hoofDebris = 0
                        }
                    } label: {
                        Label(item.title, systemImage: item.symbol)
                            .font(.caption.bold())
                            .padding(.horizontal, 11).frame(minHeight: 39)
                            .background(station == item ? gold : ink, in: Capsule())
                            .foregroundStyle(station == item ? ink : paper)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private var artworkCard: some View {
        VStack(spacing: 0) {
            Image(stationArtwork)
                .resizable().scaledToFit()
                .frame(maxWidth: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 8) {
                        Image(portrait)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 42, height: 50)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold, lineWidth: 1))
                            .accessibilityLabel("Ritratto attivo del protagonista")
                        VStack(alignment: .leading, spacing: 3) {
                            Text("\(station.title.uppercased())")
                                .font(.caption.bold()).tracking(0.8)
                            Text("\(careActions) interventi registrati")
                                .font(.caption2.weight(.medium))
                        }
                        .padding(.horizontal, 9).padding(.vertical, 7)
                        .background(ink.opacity(0.88), in: RoundedRectangle(cornerRadius: 8))
                    }
                    .padding(10)
                }
                .accessibilityLabel("Illustrazione: \(station.title), protagonista della partita e cavallo baio")
            HStack {
                Label("Compagno baio", systemImage: "horse")
                Spacer()
                Text("Visita \(careActions + 1)").monospacedDigit()
            }
            .font(.caption.bold()).foregroundStyle(gold).padding(10)
        }
        .background(ink.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold.opacity(0.7)))
    }

    @ViewBuilder
    private var stationContent: some View {
        switch station {
        case .review:
            VStack(alignment: .leading, spacing: 8) {
                Text("Scegli ogni punto da controllare. Le osservazioni non consumano provviste.")
                    .font(.caption).foregroundStyle(gold)
                reviewCheck("occhi", "Occhi limpidi e attenti", icon: "eye")
                reviewCheck("respiro", "Respiro regolare", icon: "wind")
                reviewCheck("gambe", "Gambe e articolazioni", icon: "figure.walk")
                reviewCheck("pelo", "Pelo, schiena e segni della sella", icon: "sparkles")
                if inspected.count == 4 {
                    Label("Visita completata · scegli una cura", systemImage: "checkmark.seal.fill")
                        .font(.callout.bold()).foregroundStyle(gold)
                }
            }
        case .coat:
            let paths = [
                HorseCareTracePath(start: CGPoint(x: 0.34, y: 0.40), end: CGPoint(x: 0.36, y: 0.63)),
                HorseCareTracePath(start: CGPoint(x: 0.49, y: 0.51), end: CGPoint(x: 0.68, y: 0.51)),
                HorseCareTracePath(start: CGPoint(x: 0.75, y: 0.43), end: CGPoint(x: 0.82, y: 0.60))
            ]
            tracePanel(paths: paths, count: 3, progress: stroke, label: ["Spalla", "Fianco", "Groppa"][min(stroke, 2)]) {
                guard run(.brushCoat, note: "La striglia segue il pelo. Il mantello si fa lucido.") else { return }
                stroke += 1
                if stroke >= 3 {
                    feedback = "Mantello pulito: tre zone curate con passate corrette."
                    onCoatCareCompleted()
                }
            }
        case .mane:
            manePanel
        case .hooves:
            hoofCarePanel
        case .feed:
            provisionPicker(options: feedOptions, selectedID: $selectedFeedID,
                            empty: "Nessuna razione d’avena disponibile nelle bisacce o nell’inventario.",
                            kind: "razione") { id in
                guard run(.feed(id), note: "Razione offerta. La quantità è stata sottratta dalla bisaccia.") else { return }
                selectedFeedID = nil
            }
        case .water:
            provisionPicker(options: waterOptions, selectedID: $selectedWaterID,
                            empty: "Non hai acqua trasportabile. Riempi l’otre al torrente quando puoi.",
                            kind: "acqua") { id in
                guard run(.water(id), note: "Il cavallo ha bevuto. L’acqua non consumata resta nell’otre.") else { return }
                selectedWaterID = nil
            }
        case .tack:
            VStack(alignment: .leading, spacing: 10) {
                Label("Sella · sottopancia · redini", systemImage: "saddle.fill")
                    .font(.headline).foregroundStyle(gold)
                Text("Segui il cuoio in tre passate: controlla il sottopancia, la sella e infine le redini.")
                let paths = [
                    HorseCareTracePath(start: CGPoint(x: 0.30, y: 0.58), end: CGPoint(x: 0.69, y: 0.58)),
                    HorseCareTracePath(start: CGPoint(x: 0.34, y: 0.43), end: CGPoint(x: 0.66, y: 0.43)),
                    HorseCareTracePath(start: CGPoint(x: 0.72, y: 0.36), end: CGPoint(x: 0.86, y: 0.52))
                ]
                tracePanel(
                    paths: paths,
                    count: 3,
                    progress: stroke,
                    label: ["Sottopancia", "Sella", "Redini"][min(stroke, 2)]
                ) {
                    if stroke < 2 {
                        stroke += 1
                        feedback = "Controllo completato. Prosegui con la parte successiva dei finimenti."
                    } else {
                        guard run(.cleanTack, note: "Il cuoio è pulito e le fibbie sono state ricontrollate.") else { return }
                        stroke = 3
                        feedback = "Sella, sottopancia e redini sono stati controllati."
                    }
                }
                Text("Bisacce fissate: \(saddlebags.count) · oggetti trasportati: \(saddlebagContents.values.reduce(0) { $0 + $1.count })")
                    .font(.caption).foregroundStyle(gold)
            }
        case .cargo:
            saddlebagPanel
        case .calm:
            VStack(spacing: 10) {
                Text("Appoggia la mano sul collo del cavallo e mantienila ferma per un momento.")
                    .multilineTextAlignment(.center)
                Label("Tieni premuto per rassicurarlo", systemImage: "hand.raised.fill")
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(ink.opacity(0.8), in: RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.65)))
                    .contentShape(RoundedRectangle(cornerRadius: 10))
                    .onLongPressGesture(minimumDuration: 1.2) {
                        run(.calm, note: "Il cavallo abbassa le orecchie e si affida alla tua mano.")
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Tieni premuto per rassicurare il cavallo")
                    .accessibilityHint("L'alternativa con pulsante è disponibile qui sotto.")
                    .accessibilityAction(named: "Accarezza e rassicura") {
                        run(.calm, note: "Il cavallo abbassa le orecchie e si affida alla tua mano.")
                    }
                Button {
                    run(.calm, note: "Il cavallo abbassa le orecchie e si affida alla tua mano.")
                } label: {
                    Label("Accarezza e rassicura", systemImage: "hand.raised.fill")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(HorseCareButtonStyle(fill: gold, ink: ink))
                Text("Una carezza lunga aumenta la fiducia; puoi ripetere il gesto.").font(.caption).foregroundStyle(gold)
                Button {
                    run(.rest, note: "Dopo mezz’ora tranquilla, il cavallo è più riposato.")
                } label: {
                    Label("Lascia riposare · 30 min", systemImage: "moon.stars.fill")
                        .frame(maxWidth: .infinity, minHeight: 46)
                }
                .buttonStyle(HorseCareButtonStyle(fill: nil, ink: paper))
            }
        case .record:
            VStack(alignment: .leading, spacing: 9) {
                Text("IL REGISTRO DELLA VISITA").font(.headline).foregroundStyle(gold)
                Text(careActions == 0 ? "Non hai ancora registrato interventi." : "\(careActions) interventi registrati. Gli effetti sono già stati applicati al cavallo e alle provviste.")
                ForEach(Array(report.enumerated()), id: \.offset) { _, line in
                    Label(line, systemImage: "checkmark.circle.fill")
                        .font(.caption).frame(maxWidth: .infinity, alignment: .leading)
                }
                Button(action: close) {
                    Label("Concludi e torna alla scena", systemImage: "checkmark.seal.fill")
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                .buttonStyle(HorseCareButtonStyle(fill: gold, ink: ink))
            }
        }
    }

    private var manePanel: some View {
        VStack(spacing: 10) {
            Text("Sciogli i nodi in ordine: criniera, coda e ciuffo. Tocca ogni nodo senza tirare il pelo.")
                .font(.callout)
            if stroke < 3 {
                GeometryReader { proxy in
                    let size = proxy.size
                    ZStack {
                        Image(stationArtwork).resizable().scaledToFit()
                        ForEach(0..<3, id: \.self) { index in
                            let positions = [
                                CGPoint(x: size.width * 0.34, y: size.height * 0.30),
                                CGPoint(x: size.width * 0.76, y: size.height * 0.56),
                                CGPoint(x: size.width * 0.45, y: size.height * 0.22)
                            ]
                            Button {
                                guard index == stroke else {
                                    feedback = "Segui l’ordine dei nodi per non tirare la criniera."
                                    return
                                }
                                HapticManager.shared.buttonTap(settings: settings)
                                if stroke == 2 {
                                    guard run(.brushMane, note: "Criniera e coda sono ordinate senza tirare i nodi.") else { return }
                                    stroke = 3
                                } else {
                                    stroke += 1
                                    feedback = "Il nodo si scioglie con calma. Passa al successivo."
                                }
                            } label: {
                                Image(systemName: index < stroke ? "checkmark.circle.fill" : "circle.dotted")
                                    .font(.system(size: 38, weight: .bold))
                                    .foregroundStyle(index == stroke ? gold : paper)
                                    .shadow(color: .black, radius: 4)
                                    .frame(width: 50, height: 50)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .position(positions[index])
                            .accessibilityLabel(["Nodo della criniera", "Nodo della coda", "Ciuffo"][index])
                            .accessibilityValue(index < stroke ? "Sciolto" : index == stroke ? "Da sciogliere" : "In attesa")
                        }
                    }
                }
                .frame(height: 250)
                Text("Nodo \(stroke + 1) di 3").font(.caption.bold()).foregroundStyle(gold)
            } else {
                Label("Criniera e coda ordinate", systemImage: "checkmark.seal.fill")
                    .font(.callout.bold()).foregroundStyle(gold)
            }
        }
    }

    private var hoofCarePanel: some View {
        let hoofNames = ["Anteriore sinistro", "Anteriore destro", "Posteriore sinistro", "Posteriore destro"]
        return VStack(spacing: 10) {
            Text("Solleva ogni zoccolo, poi libera la suola dai tre sassolini.")
                .font(.callout)
            Image(stationArtwork).resizable().scaledToFit()
                .frame(maxWidth: 430).frame(height: 250)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(alignment: .topLeading) {
                    Label(hoof < 4 ? hoofNames[hoof] : "Tutti controllati", systemImage: "shoe")
                        .font(.caption.bold()).padding(8)
                        .background(ink.opacity(0.9), in: Capsule()).padding(8)
                }
                .contentShape(Rectangle())
                .onLongPressGesture(minimumDuration: 0.65) {
                    guard hoof < 4 else { return }
                    hoofLifted = true
                    hoofDebris = 0
                    feedback = "Zoccolo sollevato. Rimuovi i sassolini dalla suola."
                    HapticManager.shared.buttonTap(settings: settings)
                }
                .accessibilityLabel("Illustrazione della pulizia dello zoccolo")
                .accessibilityHint("Tieni premuto per sollevare lo zoccolo.")
            if hoof < 4 {
                if hoofLifted {
                    HStack(spacing: 10) {
                        ForEach(0..<3, id: \.self) { index in
                            Button {
                                guard index == hoofDebris else {
                                    feedback = "Rimuovi i sassolini uno alla volta."
                                    return
                                }
                                HapticManager.shared.buttonTap(settings: settings)
                                if hoofDebris == 2 {
                                    guard run(.pickHoof, note: "Hai liberato e controllato lo zoccolo.") else { return }
                                    hoof += 1
                                    hoofLifted = false
                                    hoofDebris = 0
                                    feedback = hoof == 4 ? "Tutti e quattro gli zoccoli sono stati controllati." : "Zoccolo pulito. Passa alla gamba successiva."
                                } else {
                                    hoofDebris += 1
                                }
                            } label: {
                                Label(index < hoofDebris ? "Rimosso" : "Sassolino \(index + 1)",
                                      systemImage: index < hoofDebris ? "checkmark.circle.fill" : "circle.fill")
                                    .font(.caption.bold())
                                    .frame(maxWidth: .infinity, minHeight: 48)
                                    .background(ink, in: RoundedRectangle(cornerRadius: 9))
                            }
                            .buttonStyle(.plain)
                            .disabled(index < hoofDebris)
                        }
                    }
                    Text("Sassolino \(hoofDebris + 1) di 3").font(.caption.bold()).foregroundStyle(gold)
                } else {
                    Text("Tieni premuto sull’illustrazione per sollevare lo zoccolo.")
                        .font(.caption.bold()).foregroundStyle(gold)
                }
                Text("Zoccolo \(hoof + 1) di 4").font(.caption.monospacedDigit())
            } else {
                Label("Controllo degli zoccoli completato", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(gold).font(.callout.bold())
            }
            Button("Completa questa pulizia") {
                guard run(.pickHoof, note: "Hai controllato lo zoccolo.") else { return }
                hoof += 1
                hoofLifted = false
                hoofDebris = 0
            }
            .buttonStyle(HorseCareButtonStyle(fill: nil, ink: paper))
            .accessibilityHint("Alternativa accessibile per completare il controllo dello zoccolo.")
            .disabled(hoof >= 4)
        }
    }

    private func reviewCheck(_ id: String, _ title: String, icon: String) -> some View {
        Button {
            guard inspected.insert(id).inserted else { return }
            feedback = title + " · controllo registrato."
            HapticManager.shared.buttonTap(settings: settings)
            if inspected.count == 4 { report.append("Visita generale completata") }
        } label: {
            Label(title, systemImage: inspected.contains(id) ? "checkmark.circle.fill" : icon)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 12)
                .background(ink.opacity(0.7), in: RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func tracePanel(paths: [HorseCareTracePath], count: Int, progress: Int, label: String, done: @escaping () -> Void) -> some View {
        let artwork = stationArtwork
        if progress < count {
            VStack(spacing: 8) {
                Text("\(label) · gesto \(progress + 1) di \(count)")
                    .font(.caption.bold()).foregroundStyle(gold)
                HorseCareTrace(artwork: artwork, path: paths[min(progress, paths.count - 1)], onSuccess: done) {
                    feedback = "La passata è uscita dalla traccia. Riparti dal segno iniziale e riprova."
                    HapticManager.shared.buttonTap(settings: settings)
                }
                .frame(height: 250)
                Text("Parti dal cerchio dorato e segui la linea fino al bersaglio.")
                    .font(.caption).foregroundStyle(gold)
                Button("Esegui il gesto guidato", action: done)
                    .buttonStyle(HorseCareButtonStyle(fill: nil, ink: paper))
                    .accessibilityHint("Alternativa accessibile alla passata sul dipinto.")
            }
        } else {
            Label("Questa fase è completa. Puoi ripassare o passare a un’altra stazione.", systemImage: "checkmark.seal.fill")
                .font(.callout.bold()).foregroundStyle(gold)
        }
    }

    @ViewBuilder
    private func provisionPicker(
        options: [WorldObject],
        selectedID: Binding<UUID?>,
        empty: String,
        kind: String,
        offer: @escaping (UUID) -> Void
    ) -> some View {
        if options.isEmpty {
            Text(empty).font(.callout).foregroundStyle(gold)
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Scegli \(kind) dall’inventario:").font(.caption.bold()).foregroundStyle(gold)
                ForEach(options) { item in
                    Button {
                        selectedID.wrappedValue = item.id
                        feedback = "\(item.name) pronto. Avvicinalo al cavallo con la passata."
                    } label: {
                        HStack {
                            Label(item.name, systemImage: item.customProperties["campObjectKey"] == "starter_horse_oats" ? "leaf.fill" : "drop.fill")
                            Spacer()
                            Text(item.customProperties["horseFeedUnits"].map { "\($0) unità" }
                                 ?? item.customProperties["waterMilliliters"].map { "\(Int(Double($0) ?? 0)) ml" } ?? "")
                                .font(.caption.monospacedDigit())
                        }
                        .padding(10).background(ink.opacity(0.74), in: RoundedRectangle(cornerRadius: 9))
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(selectedID.wrappedValue == item.id ? gold : .clear))
                    }
                    .buttonStyle(.plain)
                }
                if let id = selectedID.wrappedValue, options.contains(where: { $0.id == id }) {
                    feedTrace { offer(id) }
                }
            }
        }
    }

    @ViewBuilder
    private func feedTrace(action: @escaping () -> Void) -> some View {
        HorseCareTrace(
            artwork: stationArtwork,
            path: HorseCareTracePath(start: CGPoint(x: 0.20, y: 0.79), end: CGPoint(x: 0.28, y: 0.52)),
            onSuccess: action,
            onMiss: { feedback = "Il cavallo non ha raggiunto la razione. Ripeti il gesto verso il muso." }
        )
        .frame(height: 220)
        .overlay(alignment: .topLeading) {
            Text(station == .feed ? "DAL RECIPIENTE AL MUSO" : "DALL’OTRE AL MUSO")
                .font(.caption2.bold()).padding(7)
                .background(ink.opacity(0.9), in: Capsule()).padding(8)
        }
        Button(station == .feed ? "Offri la razione selezionata" : "Versa l’acqua selezionata", action: action)
            .buttonStyle(HorseCareButtonStyle(fill: gold, ink: ink))
            .accessibilityHint("Alternativa accessibile al gesto di avvicinare il recipiente.")
    }

    private var saddlebagPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if saddlebags.isEmpty {
                Text("Il cavallo non ha bisacce fissate alla sella.")
            } else {
                ForEach(saddlebags) { bag in
                    VStack(alignment: .leading, spacing: 7) {
                        Button {
                            selectedBagID = selectedBagID == bag.id ? nil : bag.id
                        } label: {
                            HStack {
                                Label(bag.name, systemImage: "shippingbox.fill")
                                Spacer()
                                Text("\((saddlebagContents[bag.id] ?? []).count) oggetti")
                            }
                            .padding(10).background(ink, in: RoundedRectangle(cornerRadius: 9))
                        }
                        .buttonStyle(.plain)
                        if selectedBagID == bag.id {
                            ForEach(saddlebagContents[bag.id] ?? []) { item in
                                HStack {
                                    Text(item.name).font(.caption)
                                    Spacer()
                                    Button("Recupera") { transfer { try retrieveFromSaddlebag(item.id) } }
                                        .font(.caption.bold())
                                }
                            }
                            let storable = carriedItems.filter {
                                $0.id != bag.id && $0.category != .container
                                    && InventoryStorageSlots.canStore($0, in: bag, compartment: "unico")
                            }
                            if storable.isEmpty {
                                Text("Nessun oggetto trasportabile compatibile al momento.")
                                    .font(.caption).foregroundStyle(gold)
                            }
                            ForEach(storable) { item in
                                HStack {
                                    Text(item.name).font(.caption)
                                    Spacer()
                                    Button("Riponi") { transfer { try storeInSaddlebag(item.id, bag.id) } }
                                        .font(.caption.bold())
                                }
                            }
                        }
                    }
                    .padding(8).background(.black.opacity(0.26), in: RoundedRectangle(cornerRadius: 10))
                }
            }
            Text("Il carico resta nel contenitore scelto e viaggia con il cavallo.")
                .font(.caption).foregroundStyle(gold)
        }
    }

    private var feedbackCard: some View {
        Label(feedback, systemImage: "text.bubble.fill")
            .font(.callout.bold())
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(11)
            .background(ink.opacity(0.83), in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.45)))
    }

    @discardableResult
    private func run(_ action: HorseCareAction, note: String) -> Bool {
        do {
            let result = try apply(action)
            careActions += 1
            feedback = result.isEmpty ? note : result
            report.append(result.isEmpty ? note : result)
            HapticManager.shared.buttonTap(settings: settings)
            return true
        } catch {
            problem = error.localizedDescription
            return false
        }
    }

    private func transfer(_ operation: () throws -> String) {
        do {
            let result = try operation()
            feedback = result
            report.append(result)
            HapticManager.shared.buttonTap(settings: settings)
        } catch {
            problem = error.localizedDescription
        }
    }
}

private struct HorseCareTracePath {
    let start: CGPoint
    let end: CGPoint
}

private struct HorseCareTrace: View {
    let artwork: String
    let path: HorseCareTracePath
    let onSuccess: () -> Void
    let onMiss: () -> Void
    @GestureState private var cursor: CGPoint?

    var body: some View {
        GeometryReader { proxy in
            let imageWidth = min(proxy.size.width, proxy.size.height * 1.5)
            let imageHeight = imageWidth * 2 / 3
            let origin = CGPoint(x: (proxy.size.width - imageWidth) / 2, y: (proxy.size.height - imageHeight) / 2)
            let start = CGPoint(x: origin.x + path.start.x * imageWidth, y: origin.y + path.start.y * imageHeight)
            let end = CGPoint(x: origin.x + path.end.x * imageWidth, y: origin.y + path.end.y * imageHeight)
            let length = hypot(end.x - start.x, end.y - start.y)
            let angle = atan2(end.y - start.y, end.x - start.x)
            let trace = Path { line in line.move(to: start); line.addLine(to: end) }

            ZStack {
                Image(artwork).resizable().scaledToFit()
                    .frame(width: imageWidth, height: imageHeight).position(x: proxy.size.width / 2, y: proxy.size.height / 2)
                trace.stroke(.black.opacity(0.72), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                trace.stroke(Color(red: 0.97, green: 0.86, blue: 0.65), style: StrokeStyle(lineWidth: 4, dash: [7, 6]))
                Circle().fill(Color(red: 0.97, green: 0.72, blue: 0.37))
                    .frame(width: 20, height: 20).overlay(Circle().stroke(.black, lineWidth: 2)).position(start)
                Image(systemName: "scope").font(.title2).foregroundStyle(.white)
                    .padding(5).background(.black.opacity(0.8), in: Circle()).position(end)
                if let cursor {
                    Image(systemName: "hand.point.up.fill").font(.title2).foregroundStyle(.white)
                        .shadow(color: .black, radius: 3).position(cursor)
                }
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .updating($cursor) { value, state, _ in state = value.location }
                .onEnded { value in
                    let delta = CGPoint(x: value.location.x - value.startLocation.x, y: value.location.y - value.startLocation.y)
                    let along = delta.x * cos(angle) + delta.y * sin(angle)
                    let tolerance = min(42, max(24, length * 0.34))
                    let beginsOnTarget = hypot(value.startLocation.x - start.x, value.startLocation.y - start.y) <= tolerance
                    let endsOnTarget = hypot(value.location.x - end.x, value.location.y - end.y) <= tolerance
                    if beginsOnTarget && endsOnTarget && along >= length * 0.60 { onSuccess() }
                    else { onMiss() }
                })
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Segui la traccia illustrata dal punto iniziale al bersaglio")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onSuccess() }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(red: 0.94, green: 0.73, blue: 0.41)))
    }
}

private struct HorseCareButtonStyle: ButtonStyle {
    let fill: Color?
    let ink: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .serif).bold())
            .foregroundStyle(fill == nil ? Color(red: 0.96, green: 0.87, blue: 0.69) : ink)
            .padding(.horizontal, 10)
            .background((fill ?? Color(red: 0.18, green: 0.11, blue: 0.07)).gradient,
                        in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Color(red: 0.94, green: 0.73, blue: 0.41).opacity(0.6)))
            .opacity(configuration.isPressed ? 0.72 : 1)
    }
}
