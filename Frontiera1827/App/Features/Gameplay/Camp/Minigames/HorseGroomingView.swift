import SwiftUI

enum HorseCareAction: Equatable {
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
    case coat, mane, hooves, feed, water, tack, cargo, calm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .coat: "Mantello"
        case .mane: "Criniera"
        case .hooves: "Zoccoli"
        case .feed: "Razione"
        case .water: "Acqua"
        case .tack: "Finimenti"
        case .cargo: "Bisacce"
        case .calm: "Fiducia"
        }
    }

    var icon: String {
        switch self {
        case .coat: "sparkles"
        case .mane: "wind"
        case .hooves: "shoe.fill"
        case .feed: "leaf.fill"
        case .water: "drop.fill"
        case .tack: "saddle.fill"
        case .cargo: "shippingbox.fill"
        case .calm: "heart.fill"
        }
    }

    var need: String {
        switch self {
        case .coat: "Togli polvere e sudore prima di sellare."
        case .mane: "Districa i nodi senza tirare."
        case .hooves: "Controlla ferri e suole, uno zoccolo alla volta."
        case .feed: "Scegli una razione dalle provviste che porti."
        case .water: "Offri acqua dall’otre o da un recipiente."
        case .tack: "Ispeziona sottopancia, sella e redini."
        case .cargo: "Sistema il peso prima di ripartire."
        case .calm: "Prenditi un momento per ristabilire la fiducia."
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
    @State private var station: HorseCareStation?
    @State private var completed: Set<HorseCareStation> = []
    @State private var feedback = "Fai il giro del cavallo e scegli da dove cominciare."
    @State private var problem: String?
    @State private var strokeProgress = 0
    @State private var hoofProgress = 0
    @State private var tackProgress = 0
    @State private var actionCount = 0
    @State private var report: [String] = []
    @State private var selectedBagID: UUID?

    private let gold = FrontierPalette.gold
    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let ink = Color(red: 0.18, green: 0.11, blue: 0.07)
    private let columns = [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)]

    private var bestNextStep: HorseCareStation {
        let options: [(HorseCareStation, Double)] = [
            (.feed, status.feed), (.water, status.water), (.coat, status.coat),
            (.hooves, status.hooves), (.tack, status.tack), (.calm, status.trust)
        ]
        return options
            .filter { item, _ in
                !completed.contains(item)
                    && (item != .feed || !feedOptions.isEmpty)
                    && (item != .water || !waterOptions.isEmpty)
            }
            .min { $0.1 < $1.1 }?.0 ?? .calm
    }

    private var allTasksDone: Bool { completed.count >= 6 }

    private var stationArtwork: String {
        let suffix = portrait == "FemaleCharacterBase" ? "Female" : "Male"
        let baseName: String

        switch station {
        case .coat: baseName = "HorseCareCoat"
        case .mane: baseName = "HorseCareMane"
        case .hooves: baseName = "HorseCareHoof"
        case .feed: baseName = "HorseCareFeed"
        case .water: baseName = "HorseCareWater"
        case .tack: baseName = "HorseCareTack"
        case .cargo: baseName = "HorseCareSaddlebags"
        case .calm: baseName = "HorseCareRest"
        case nil: baseName = "HorseCareHealth"
        }

        return baseName + suffix
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [
                Color(red: 0.055, green: 0.085, blue: 0.075),
                Color(red: 0.12, green: 0.085, blue: 0.055)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    header
                    horsePortraitCard
                    statusBoard

                    if let station {
                        activityPanel(station)
                    } else {
                        outingPlan
                        stationGrid
                        if !report.isEmpty { visitRecord }
                    }

                    Button(action: close) {
                        Label("Torna alla sosta", systemImage: "arrow.uturn.backward")
                            .font(.system(.subheadline, design: .serif).bold())
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .foregroundStyle(paper)
                            .background(ink, in: RoundedRectangle(cornerRadius: 13))
                            .overlay(RoundedRectangle(cornerRadius: 13).stroke(gold.opacity(0.55)))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 2)
                }
                .foregroundStyle(paper)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 22)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .font(.system(.body, design: .serif))
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
        .alert("Non è riuscito", isPresented: Binding(
            get: { problem != nil },
            set: { if !$0 { problem = nil } }
        )) {
            Button("Va bene", role: .cancel) { problem = nil }
        } message: {
            Text(problem ?? "")
        }
    }

    private var header: some View {
        HStack(spacing: 11) {
            Image(portrait)
                .resizable()
                .scaledToFill()
                .frame(width: 46, height: 46)
                .clipShape(Circle())
                .overlay(Circle().stroke(gold, lineWidth: 2))
                .accessibilityLabel("Ritratto del protagonista")

            VStack(alignment: .leading, spacing: 2) {
                Text("FRONTIERA · 1827")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.8)
                    .foregroundStyle(gold)
                Text(station?.title ?? "Il tuo compagno di viaggio")
                    .font(.system(.title3, design: .serif).bold())
            }
            Spacer(minLength: 4)
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 42, height: 42)
                    .background(ink.opacity(0.8), in: Circle())
                    .overlay(Circle().stroke(paper.opacity(0.25)))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Chiudi la gestione del cavallo")
        }
    }

    private var horsePortraitCard: some View {
        ZStack(alignment: .bottomLeading) {
            Image(stationArtwork)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipped()
                .accessibilityLabel("Il cavallo baio al campo")

            LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            HStack(spacing: 9) {
                Image(systemName: "horse.fill")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(gold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("BAIO · PRONTO A PARTIRE")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)
                    Text(station?.need ?? "Una buona sosta si sente al passo.")
                        .font(.system(.caption, design: .serif).weight(.medium))
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            .padding(13)
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(gold.opacity(0.7), lineWidth: 1))
        .shadow(color: .black.opacity(0.25), radius: 12, y: 7)
    }

    private var statusBoard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("CONDIZIONI", systemImage: "heart.text.square.fill")
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .tracking(1.4)
                    .foregroundStyle(gold)
                Spacer()
                Text(actionCount == 0 ? "Prima del viaggio" : "\(actionCount) gesti fatti")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(paper.opacity(0.7))
            }

            LazyVGrid(columns: columns, spacing: 9) {
                metric("Salute", status.condition, "heart.fill")
                metric("Foraggio", status.feed, "leaf.fill")
                metric("Acqua", status.water, "drop.fill")
                metric("Mantello", status.coat, "sparkles")
                metric("Zoccoli", status.hooves, "shoe.fill")
                metric("Finimenti", status.tack, "saddle.fill")
                metric("Fiducia", status.trust, "hand.raised.fill")
            }
        }
        .padding(13)
        .background(.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.08)))
    }

    private func metric(_ title: String, _ amount: Double, _ icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(amount < 35 ? Color.orange : gold)
                .frame(width: 19)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(title).font(.caption2.weight(.semibold))
                    Spacer(minLength: 2)
                    Text("\(Int(amount))%").font(.caption2.monospacedDigit().bold())
                }
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.12))
                        Capsule()
                            .fill(amount < 35 ? Color.orange : gold)
                            .frame(width: proxy.size.width * min(1, max(0, amount / 100)))
                    }
                }
                .frame(height: 4)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var outingPlan: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(allTasksDone ? "SI PARTE INSIEME" : "PREPARA LA PROSSIMA TAPPA")
                        .font(.system(size: 10, weight: .black, design: .serif))
                        .tracking(1.4)
                        .foregroundStyle(gold)
                    Text(allTasksDone ? "Il baio è in ordine." : "Scegli le cure che servono.")
                        .font(.system(.headline, design: .serif).weight(.semibold))
                }
                Spacer()
                Image(systemName: allTasksDone ? "checkmark.seal.fill" : "signpost.right.fill")
                    .font(.title2)
                    .foregroundStyle(gold)
            }
            ProgressView(value: Double(completed.count), total: 6)
                .tint(gold)
            HStack(spacing: 9) {
                Image(systemName: bestNextStep.icon)
                    .foregroundStyle(gold)
                Text(allTasksDone ? "La visita è riuscita: parti quando vuoi." : "Il prossimo gesto consigliato è \(bestNextStep.title.lowercased()).")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(paper.opacity(0.78))
                Spacer(minLength: 0)
                if !allTasksDone {
                    Button("Vai") {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                            station = bestNextStep
                            strokeProgress = 0
                            hoofProgress = 0
                            tackProgress = 0
                        }
                    }
                    .font(.caption.bold())
                    .foregroundStyle(ink)
                    .padding(.horizontal, 12)
                    .frame(minHeight: 34)
                    .background(gold, in: Capsule())
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
        .overlay(RoundedRectangle(cornerRadius: 15).stroke(gold.opacity(0.28)))
    }

    private var stationGrid: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(HorseCareStation.allCases) { item in
                Button {
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                        station = item
                        strokeProgress = 0
                        hoofProgress = 0
                        tackProgress = 0
                        selectedBagID = saddlebags.first?.id
                    }
                } label: {
                    VStack(alignment: .leading, spacing: 11) {
                        HStack {
                            Image(systemName: completed.contains(item) ? "checkmark.circle.fill" : item.icon)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(completed.contains(item) ? Color.green : gold)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption.bold())
                                .foregroundStyle(paper.opacity(0.48))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.title)
                                .font(.system(.subheadline, design: .serif).bold())
                            Text(stationSubtitle(item))
                                .font(.caption2)
                                .foregroundStyle(paper.opacity(0.65))
                                .lineLimit(2)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 89, alignment: .leading)
                    .padding(12)
                    .background(ink.opacity(0.76), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14)
                        .stroke(completed.contains(item) ? gold.opacity(0.8) : .white.opacity(0.10)))
                }
                .buttonStyle(HorseCareTileStyle())
            }
        }
    }

    private func stationSubtitle(_ item: HorseCareStation) -> String {
        if completed.contains(item) { return "Fatto per questa visita" }
        return switch item {
        case .coat: "Spazzola e lucida"
        case .mane: "Sciogli i nodi"
        case .hooves: "Quattro zoccoli"
        case .feed: feedOptions.isEmpty ? "Nessuna razione" : "\(feedOptions.count) provviste disponibili"
        case .water: waterOptions.isEmpty ? "Nessun recipiente" : "\(waterOptions.count) recipienti disponibili"
        case .tack: "Sella e redini"
        case .cargo: "\(saddlebags.count) bisacce"
        case .calm: "Calma e riposo"
        }
    }

    @ViewBuilder
    private func activityPanel(_ item: HorseCareStation) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 10) {
                Image(systemName: item.icon)
                    .font(.headline)
                    .foregroundStyle(ink)
                    .frame(width: 37, height: 37)
                    .background(gold, in: RoundedRectangle(cornerRadius: 11))
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title.uppercased())
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)
                    Text(item.need)
                        .font(.system(.caption, design: .serif).weight(.medium))
                        .foregroundStyle(paper.opacity(0.82))
                }
                Spacer(minLength: 0)
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { station = nil }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.bold())
                        .frame(width: 35, height: 35)
                        .background(.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Torna alla lista delle cure")
            }

            switch item {
            case .coat:
                strokeChallenge(title: "Passate di striglia", prompt: "Trascina lungo ogni riga, dalla spalla verso la groppa.", action: .brushCoat)
            case .mane:
                strokeChallenge(title: "Districa con calma", prompt: "Fai tre passate lunghe seguendo la direzione del pelo.", action: .brushMane)
            case .hooves:
                hoofChallenge
            case .feed:
                provisionPicker(options: feedOptions, icon: "leaf.fill", empty: "Non hai una razione adatta nelle provviste.", action: HorseCareAction.feed)
            case .water:
                provisionPicker(options: waterOptions, icon: "drop.fill", empty: "Non hai acqua trasportabile. Puoi riempire l’otre al torrente.", action: HorseCareAction.water)
            case .tack:
                tackChallenge
            case .cargo:
                saddlebagPanel
            case .calm:
                calmPanel
            }
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 17))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(gold.opacity(0.33)))
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func strokeChallenge(title: String, prompt: String, action: HorseCareAction) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            Text(prompt).font(.caption).foregroundStyle(paper.opacity(0.72))
            HorseCareStrokeChallenge(progress: strokeProgress, count: 3, gold: gold, ink: ink) { success in
                if success {
                    HapticManager.shared.buttonTap(settings: settings)
                    if strokeProgress == 2 {
                        let didComplete = finishCare(action, note: title + " completate. Il cavallo si rilassa sotto la striglia.")
                        if didComplete && action == .brushCoat { onCoatCareCompleted() }
                    } else {
                        strokeProgress += 1
                        feedback = "Buona passata. Ancora una, senza fretta."
                    }
                } else {
                    feedback = "Tieni il dito sulla traccia e completa la passata."
                }
            }
            Text(strokeProgress >= 3 ? "Cura completata" : "Passata \(strokeProgress + 1) di 3")
                .font(.caption.bold())
                .foregroundStyle(gold)
        }
    }

    private var hoofChallenge: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("Tocca gli zoccoli nell’ordine indicato. Se salti un passaggio, ricominci il giro.")
                .font(.caption)
                .foregroundStyle(paper.opacity(0.72))
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(Array(["AS", "AD", "PS", "PD"].enumerated()), id: \.offset) { index, shortName in
                    Button {
                        guard hoofProgress < 4 else { return }
                        if index == hoofProgress {
                            hoofProgress += 1
                            HapticManager.shared.buttonTap(settings: settings)
                            if hoofProgress == 4 {
                                finishCare(.pickHoof, note: "Tutti e quattro gli zoccoli sono stati controllati.")
                            } else {
                                feedback = "Bene. Ora controlla il prossimo zoccolo."
                            }
                        } else {
                            hoofProgress = 0
                            feedback = "Il baio sposta il peso. Riparti dall’anteriore sinistro."
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: index < hoofProgress ? "checkmark.circle.fill" : "shoe.fill")
                                .font(.title2)
                            Text(["Anteriore sx", "Anteriore dx", "Posteriore sx", "Posteriore dx"][index])
                                .font(.caption2.bold())
                        }
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .foregroundStyle(index < hoofProgress ? ink : paper)
                        .background(index < hoofProgress ? gold : ink, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(["Anteriore sinistro", "Anteriore destro", "Posteriore sinistro", "Posteriore destro"][index]), \(index < hoofProgress ? "controllato" : "da controllare"))")
                }
            }
        }
    }

    private var tackChallenge: some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("Fai il controllo in sequenza: sottopancia, sella, redini.")
                .font(.caption)
                .foregroundStyle(paper.opacity(0.72))
            ForEach(Array(["Sottopancia", "Sella", "Redini"].enumerated()), id: \.offset) { index, title in
                Button {
                    guard tackProgress < 3 else { return }
                    if index == tackProgress {
                        tackProgress += 1
                        if tackProgress == 3 {
                            finishCare(.cleanTack, note: "Finimenti verificati: niente fibbie allentate.")
                        } else {
                            feedback = "Controllo fatto. Passa al pezzo successivo."
                        }
                        HapticManager.shared.buttonTap(settings: settings)
                    } else {
                        tackProgress = 0
                        feedback = "Segui l’ordine dei finimenti e riparti dal sottopancia."
                    }
                } label: {
                    HStack {
                        Image(systemName: index < tackProgress ? "checkmark.circle.fill" : "circle")
                        Text(title).font(.system(.subheadline, design: .serif).weight(.semibold))
                        Spacer()
                        if index == tackProgress { Text("ORA").font(.caption2.weight(.black)).tracking(1) }
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 48)
                    .foregroundStyle(index < tackProgress ? ink : paper)
                    .background(index < tackProgress ? gold : ink, in: RoundedRectangle(cornerRadius: 11))
                }
                .buttonStyle(.plain)
                .disabled(tackProgress >= 3)
            }
        }
    }

    private func provisionPicker(
        options: [WorldObject],
        icon: String,
        empty: String,
        action: @escaping (UUID) -> HorseCareAction
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            if options.isEmpty {
                Label(empty, systemImage: "exclamationmark.circle")
                    .font(.subheadline)
                    .foregroundStyle(paper.opacity(0.75))
                    .padding(.vertical, 8)
            } else {
                Text("Scegli una provvista. Verrà consumata solo dopo la conferma.")
                    .font(.caption)
                    .foregroundStyle(paper.opacity(0.72))
                ForEach(options) { object in
                    Button {
                        let careAction = action(object.id)
                        finishCare(careAction, note: "\(object.name) offerta al cavallo.")
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: icon)
                                .foregroundStyle(gold)
                                .frame(width: 24)
                            Text(object.name)
                                .font(.system(.subheadline, design: .serif).weight(.semibold))
                            Spacer()
                            Image(systemName: "arrow.right.circle.fill")
                                .foregroundStyle(gold)
                        }
                        .padding(12)
                        .background(ink, in: RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var calmPanel: some View {
        VStack(spacing: 10) {
            Text("Un buon compagno sente quando ti fermi davvero.")
                .font(.caption)
                .foregroundStyle(paper.opacity(0.72))
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                finishCare(.calm, note: "Sei rimasto accanto al baio finché il respiro è tornato regolare.")
            } label: {
                Label("Calmalo con una carezza", systemImage: "hand.raised.fill")
                    .font(.system(.subheadline, design: .serif).bold())
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .foregroundStyle(ink)
                    .background(gold, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            Button {
                finishCare(.rest, note: "Il cavallo ha riposato mezz’ora prima della partenza.")
            } label: {
                Label("Fagli fare una pausa · 30 min", systemImage: "moon.stars.fill")
                    .font(.system(.subheadline, design: .serif).weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundStyle(paper)
                    .background(ink, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(paper.opacity(0.15)))
            }
            .buttonStyle(.plain)
        }
    }

    private var saddlebagPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Scegli una bisaccia e sposta il carico tra il cavallo e il tuo equipaggiamento.")
                .font(.caption)
                .foregroundStyle(paper.opacity(0.72))
            if saddlebags.isEmpty {
                Label("Non hai bisacce da sella equipaggiate.", systemImage: "shippingbox")
                    .font(.subheadline)
            } else {
                ForEach(saddlebags) { bag in
                    Button {
                        selectedBagID = bag.id
                    } label: {
                        HStack {
                            Image(systemName: "shippingbox.fill").foregroundStyle(gold)
                            Text(bag.name).font(.subheadline.bold())
                            Spacer()
                            Text("\((saddlebagContents[bag.id] ?? []).count) oggetti")
                                .font(.caption2)
                            if selectedBagID == bag.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(gold) }
                        }
                        .padding(11)
                        .background(ink, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }

                if let bagID = selectedBagID {
                    let contents = saddlebagContents[bagID] ?? []
                    if !contents.isEmpty {
                        Text("NELLA BISACCIA").font(.caption2.weight(.black)).tracking(1.2).foregroundStyle(gold)
                        ForEach(contents) { object in
                            cargoRow(object.name, icon: "arrow.up.left", action: {
                                runCargo { try retrieveFromSaddlebag(object.id) }
                            })
                        }
                    }
                    let bagItemIDs = Set(saddlebagContents.values.flatMap { $0.map(\.id) })
                    let available = carriedItems.filter { !bagItemIDs.contains($0.id) && $0.id != bagID }
                    if !available.isEmpty {
                        Text("DA RIPORRE").font(.caption2.weight(.black)).tracking(1.2).foregroundStyle(gold)
                        ForEach(available) { object in
                            cargoRow(object.name, icon: "arrow.down.right", action: {
                                runCargo { try storeInSaddlebag(object.id, bagID) }
                            })
                        }
                    }
                }
            }
        }
    }

    private func cargoRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack {
                Text(title).font(.caption)
                Spacer()
                Image(systemName: icon).foregroundStyle(gold)
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 39)
            .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 9))
        }
        .buttonStyle(.plain)
    }

    private var visitRecord: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("DIARIO DI STALLA", systemImage: "book.closed.fill")
                .font(.system(size: 10, weight: .black, design: .serif))
                .tracking(1.2)
                .foregroundStyle(gold)
            ForEach(Array(report.enumerated()), id: \.offset) { _, line in
                Label(line, systemImage: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(paper.opacity(0.82))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 14))
    }

    @discardableResult
    private func finishCare(_ action: HorseCareAction, note: String) -> Bool {
        do {
            let result = try apply(action)
            actionCount += 1
            if let station { completed.insert(station) }
            feedback = result
            report.insert(note, at: 0)
            HapticManager.shared.buttonTap(settings: settings)
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                station = nil
            }
            return true
        } catch {
            problem = error.localizedDescription
            return false
        }
    }

    private func runCargo(_ operation: () throws -> String) {
        do {
            feedback = try operation()
            actionCount += 1
            report.insert(feedback, at: 0)
            HapticManager.shared.buttonTap(settings: settings)
        } catch {
            problem = error.localizedDescription
        }
    }
}

private struct HorseCareStrokeChallenge: View {
    let progress: Int
    let count: Int
    let gold: Color
    let ink: Color
    let onSwipe: (Bool) -> Void

    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)

    var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let height = max(72, proxy.size.height)
                ZStack {
                    RoundedRectangle(cornerRadius: 13).fill(ink)
                    Path { path in
                        path.move(to: CGPoint(x: 22, y: height / 2))
                        path.addLine(to: CGPoint(x: proxy.size.width - 22, y: height / 2))
                    }
                    .stroke(gold.opacity(0.32), style: StrokeStyle(lineWidth: 12, lineCap: .round, dash: [8, 8]))
                    .overlay {
                        HStack {
                            Image(systemName: "arrow.left").foregroundStyle(gold.opacity(0.75))
                            Spacer()
                            Image(systemName: "arrow.right").foregroundStyle(gold)
                        }
                        .padding(.horizontal, 22)
                    }
                    HStack(spacing: 6) {
                        ForEach(0..<count, id: \.self) { index in
                            Circle()
                                .fill(index < progress ? gold : paper.opacity(0.24))
                                .frame(width: 8, height: 8)
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(10)
                }
                .contentShape(RoundedRectangle(cornerRadius: 13))
                .gesture(
                    DragGesture(minimumDistance: 14)
                        .onEnded { value in
                            let movedRight = value.translation.width > proxy.size.width * 0.38
                            let stayedLevel = abs(value.translation.height) < height * 0.32
                            onSwipe(movedRight && stayedLevel)
                        }
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Traccia della passata di spazzola")
                .accessibilityHint("Trascina il dito da sinistra a destra seguendo la linea.")
                .accessibilityAction { onSwipe(true) }
            }
            .frame(height: 78)

            Button("Completa la passata guidata") { onSwipe(true) }
                .font(.caption.bold())
                .foregroundStyle(paper)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
                .buttonStyle(.plain)
        }
    }
}

private struct HorseCareTileStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}
