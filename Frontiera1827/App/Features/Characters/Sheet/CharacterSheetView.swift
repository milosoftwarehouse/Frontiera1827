import SwiftUI

private enum CharacterSheetTab: String, CaseIterable, Hashable {
    case identity = "Identità"
    case statistics = "Statistiche"
    case inventory = "Inventario"
    case diary = "Diario"

    var icon: String {
        switch self {
        case .identity: "person.crop.rectangle"
        case .statistics: "chart.bar.xaxis"
        case .inventory: "backpack"
        case .diary: "book.closed"
        }
    }
}

/// Presenta identità, statistiche, condizioni fisiche, inventario e diario.
struct CharacterSheetView: View {

    let character: PlayerCharacter
    var journalDate: Date? = nil
    var teachesQuestJournal = false
    var opensOnInventory = false
    var campService: CampWorldInteractionService? = nil
    var canDepositInSupplies = false

    var onRequestGroundPlacement: ((WorldObject) -> Void)? = { _ in }
    var onRequestSuppliesDeposit: (WorldObject) -> Void = { _ in }
    var onEat: (WorldObject) -> Void = { _ in }
    var onDrink: (WorldObject) -> Void = { _ in }
    var onBatchTransfer: (String) -> Void = { _ in }
    var onStoreInContainer: (WorldObject, WorldObject, String) -> Void = { _, _, _ in }
    var onRetrieveFromContainer: (WorldObject) -> Void = { _ in }
    var onMoveToBodySlot: (WorldObject, String) -> Void = { _, _ in }
    var onMoveToHand: (WorldObject, WorldObjectHand) -> Void = { _, _ in }
    var onRemoveClothing: (WorldObject, WorldObject) -> Void = { _, _ in }
    var onDrawWeapon: (WorldObject) -> Void = { _ in }
    var onReturnToOriginalPosition: (WorldObject) -> Void = { _ in }
    var onCharacterChange: (PlayerCharacter) -> Void = { _ in }

    var onBack: () -> Void = {}

    @State private var selectedTab: CharacterSheetTab = .identity
    @State private var showingNewJournalEntry = false
    @State private var showingQuestJournal = false
    @State private var journalTitle = ""
    @State private var journalText = ""
    @State private var journalEntryToDelete: CharacterJournalEntry?

    private let parchment = Color(red: 0.88, green: 0.78, blue: 0.59)
    private let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    private let darkInk = Color(red: 0.19, green: 0.12, blue: 0.07)
    private let fadedInk = Color(red: 0.39, green: 0.29, blue: 0.19)
    private let gold = FrontierPalette.gold
    private let backgroundBrown = Color(red: 0.10, green: 0.065, blue: 0.035)

    private var isFemale: Bool {
        let value = character.gender.lowercased()
        return value.contains("female") || value.contains("donna")
    }

    private var portraitImage: String {
        isFemale ? "FemaleCharacterBase" : "MaleCharacterBase"
    }

    private var attributes: [(name: String, value: Int)] {
        CharacterAttribute.allCases.map {
            ($0.rawValue, character.attributes[$0.rawValue, default: 0])
        }
    }

    private var abilities: [(name: String, value: Int)] {
        CharacterAbility.allCases.map {
            ($0.rawValue, character.abilities[$0.rawValue, default: 0])
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.72)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                tabBar

                ScrollView {
                    VStack(spacing: GameLayout.gap) {
                        switch teachesQuestJournal ? .diary : selectedTab {
                        case .identity:
                            identityContent
                        case .statistics:
                            statisticsContent
                        case .inventory:
                            inventoryContent
                        case .diary:
                            diaryContent
                        }

                        footer
                    }
                    .padding(GameLayout.margin)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)

                bottomBar
            }
            .frame(maxWidth: 620, maxHeight: .infinity)
            .background {
                LinearGradient(
                    colors: [
                        backgroundBrown,
                        Color(red: 0.24, green: 0.15, blue: 0.075),
                        backgroundBrown
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(gold.opacity(0.82), lineWidth: 1.5)
            }
            .shadow(color: .black.opacity(0.5), radius: 24, y: 12)
            .padding(GameLayout.margin)
        }
        .sheet(isPresented: $showingQuestJournal) {
            questJournalSheet
        }
        .sheet(isPresented: $showingNewJournalEntry) {
            newJournalEntrySheet
        }
        .alert("Eliminare questa nota?", isPresented: isJournalDeleteAlertPresented) {
            Button("Elimina", role: .destructive) {
                deletePendingJournalEntry()
            }
            Button("Annulla", role: .cancel) {
                journalEntryToDelete = nil
            }
        } message: {
            Text("La nota verrà rimossa definitivamente dal diario.")
        }
        .onAppear {
            if opensOnInventory { selectedTab = .inventory }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.text.rectangle")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(parchmentLight)
                .frame(width: 46, height: 46)
                .background(darkInk, in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 3) {
                Text("SCHEDA DEL PERSONAGGIO")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(darkInk.opacity(0.62))

                Text("\(character.firstName) \(character.lastName)")
                    .font(.system(size: 19, weight: .black, design: .serif))
                    .foregroundStyle(darkInk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(character.country.uppercased())
                    .font(.system(size: 9, weight: .semibold, design: .serif))
                    .tracking(1)
                    .foregroundStyle(darkInk.opacity(0.62))
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            Button(action: onBack) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(darkInk.opacity(0.72))
                    .frame(width: 36, height: 36)
                    .background(darkInk.opacity(0.09), in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Chiudi scheda del personaggio")
        }
        .padding(12)
        .background(parchmentLight.opacity(0.72), in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(gold.opacity(0.48), lineWidth: 1)
        }
        .padding(.horizontal, 14)
        .padding(.top, GameLayout.gap)
        .padding(.bottom, 12)
    }

    private var tabBar: some View {
        let activeTab: CharacterSheetTab = teachesQuestJournal ? .diary : selectedTab
        return HStack(spacing: 0) {
            ForEach(CharacterSheetTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 18, weight: .medium))

                        Text(tab.rawValue.uppercased())
                            .font(.system(size: 8, weight: .bold, design: .serif))
                            .tracking(0.5)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(activeTab == tab ? darkInk : parchment)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background {
                        if activeTab == tab {
                            parchment
                        } else {
                            darkInk.opacity(0.75)
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if activeTab == tab {
                            Rectangle()
                                .fill(gold)
                                .frame(height: 3)
                        }
                    }
                }
                .buttonStyle(.plain)
                .disabled(teachesQuestJournal && tab != .diary)
            }
        }
        .overlay(alignment: .top) {
            Rectangle().fill(gold).frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(gold).frame(height: 1)
        }
    }

    // MARK: - Identità

    private var identityContent: some View {
        VStack(spacing: 18) {
            VStack(spacing: 15) {
                sectionTitle("01", "IDENTITÀ DEL PERSONAGGIO")

                portrait
                    .frame(height: 230)

                VStack(spacing: 0) {
                    informationRow("NOME", value: character.firstName)
                    informationRow("COGNOME", value: character.lastName)
                    informationRow("SESSO", value: character.gender)
                    informationRow("ORIGINE", value: character.origin)
                    informationRow("PAESE", value: character.country)
                }

                HStack(spacing: 7) {
                    Image(systemName: "seal.fill")
                    Text("IDENTITÀ REGISTRATA")
                        .tracking(2)
                }
                .font(.system(size: 9, weight: .bold, design: .serif))
                .foregroundStyle(fadedInk)
            }
            .sheetStyle()

            currencySection
        }
    }

    private var currencySection: some View {
        VStack(spacing: 14) {
            sectionTitle("02", "DENARO")

            HStack(spacing: 14) {
                Image(systemName: "dollarsign.circle.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(gold)

                VStack(alignment: .leading, spacing: 4) {
                    Text("DOLLARI")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .tracking(1)
                        .foregroundStyle(fadedInk)
                    Text("$\(character.dollars)")
                        .font(.system(size: 28, weight: .black, design: .serif))
                        .foregroundStyle(darkInk)
                }

                Spacer()
            }
            .padding(14)
            .background(parchmentLight.opacity(0.7))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .sheetStyle()
    }

    private var portrait: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(red: 0.19, green: 0.13, blue: 0.08))

            Image(portraitImage)
                .resizable()
                .scaledToFit()

            RoundedRectangle(cornerRadius: 5)
                .stroke(gold, lineWidth: 2)

            VStack {
                HStack {
                    Spacer()

                    Text("RITRATTO")
                        .font(.system(size: 8, weight: .bold, design: .serif))
                        .tracking(2)
                        .foregroundStyle(parchmentLight)
                        .padding(8)
                        .background(darkInk.opacity(0.8))
                }

                Spacer()
            }
            .padding(10)
        }
        .compositingGroup()
        .clipShape(RoundedRectangle(cornerRadius: 5))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(gold.opacity(0.7), lineWidth: 1)
                .padding(4)
        }
    }

    // MARK: - Statistiche

    private var statisticsContent: some View {
        VStack(spacing: 18) {
            VStack(spacing: 16) {
                sectionTitle("03", "ATTRIBUTI")

                Text("LE CARATTERISTICHE FONDAMENTALI")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.2)
                    .foregroundStyle(fadedInk)

                ForEach(Array(attributes.enumerated()), id: \.offset) { item in
                    statRow(
                        name: item.element.name,
                        value: item.element.value,
                        maximum: 4
                    )
                }
            }
            .sheetStyle()

            VStack(spacing: 16) {
                sectionTitle("04", "ABILITÀ")

                Text("LE COMPETENZE DEL PERSONAGGIO")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.2)
                    .foregroundStyle(fadedInk)

                ForEach(Array(abilities.enumerated()), id: \.offset) { item in
                    abilityRow(name: item.element.name, value: item.element.value)
                }
            }
            .sheetStyle()

            VStack(spacing: 15) {
                sectionTitle("05", "ESPERIENZA")

                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PUNTI ESPERIENZA")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(fadedInk)

                        Text("Progressione del personaggio")
                            .font(.system(size: 11, design: .serif))
                            .foregroundStyle(fadedInk)
                    }

                    Spacer()

                    Text("\(character.experiencePoints)")
                        .font(.system(size: 30, weight: .black, design: .serif))
                        .foregroundStyle(darkInk)

                    Text("EXP")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .foregroundStyle(gold)
                }
                .padding(14)
                .background(parchmentLight.opacity(0.65))
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(gold.opacity(0.5), lineWidth: 1)
                }
            }
            .sheetStyle()

        }
    }

    // MARK: - Stato fisico

    private var physiologyContent: some View {
        VStack(spacing: 16) {
            sectionTitle("06", "STATO FISICO")

            Text("LE CONDIZIONI ATTUALI DEL PERSONAGGIO")
                .font(.system(size: 9, weight: .bold, design: .serif))
                .tracking(1.2)
                .foregroundStyle(fadedInk)

            physiologyRow(
                title: "IDRATAZIONE",
                value: character.physiologyState.hydration,
                symbol: "drop.fill"
            )

            physiologyRow(
                title: "ENERGIA",
                value: character.physiologyState.energy,
                symbol: "bolt.fill"
            )

            physiologyRow(
                title: "FATICA",
                value: character.physiologyState.fatigue,
                symbol: "figure.walk"
            )

            HStack {
                Label("TEMPERATURA CORPOREA", systemImage: "thermometer.medium")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .foregroundStyle(fadedInk)

                Spacer()

                Text(
                    character.physiologyState.bodyTemperatureCelsius,
                    format: .number.precision(.fractionLength(1))
                )
                .font(.system(size: 13, weight: .black, design: .serif))
                .foregroundStyle(darkInk)

                Text("°C")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .foregroundStyle(gold)
            }
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(gold.opacity(0.25))
                    .frame(height: 0.6)
            }

            HStack(spacing: 14) {
                consumptionValue(
                    title: "CALORIE ASSUNTE",
                    value: character.physiologyState.caloriesConsumed,
                    suffix: "kcal"
                )

                consumptionValue(
                    title: "ACQUA ASSUNTA",
                    value: character.physiologyState.waterConsumedMilliliters,
                    suffix: "ml"
                )
            }
        }
        .sheetStyle()
    }

    private func physiologyRow(
        title: String,
        value: Double,
        symbol: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Label(title, systemImage: symbol)
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .foregroundStyle(fadedInk)

                Spacer()

                Text("\(Int(value))%")
                    .font(.system(size: 13, weight: .black, design: .serif))
                    .foregroundStyle(darkInk)
            }

            ProgressView(value: min(max(value / 100, 0), 1))
                .tint(gold)
        }
    }

    private func consumptionValue(
        title: String,
        value: Double,
        suffix: String
    ) -> some View {
        VStack(spacing: 4) {
            Text(String(format: "%.0f", value))
                .font(.system(size: 17, weight: .black, design: .serif))
                .foregroundStyle(darkInk)

            Text(suffix)
                .font(.system(size: 9, weight: .bold, design: .serif))
                .foregroundStyle(gold)

            Text(title)
                .font(.system(size: 8, weight: .bold, design: .serif))
                .tracking(0.6)
                .foregroundStyle(fadedInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(parchmentLight.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 5))
    }

    // MARK: - Inventario

    private var inventoryContent: some View {
        CharacterInventoryView(
            campService: campService,
            canDepositInSupplies: canDepositInSupplies,
            character: character,
            onBatchTransfer: onBatchTransfer,
            onRequestGroundPlacement: onRequestGroundPlacement,
            onRequestSuppliesDeposit: onRequestSuppliesDeposit,
            onEat: onEat,
            onDrink: onDrink,
            onStoreInContainer: onStoreInContainer,
            onRetrieveFromContainer: onRetrieveFromContainer,
            onMoveToBodySlot: onMoveToBodySlot,
            onMoveToHand: onMoveToHand,
            onRemoveClothing: onRemoveClothing,
            onDrawWeapon: onDrawWeapon,
            onReturnToOriginalPosition: onReturnToOriginalPosition
        )
    }

    // MARK: - Diario

    private var diaryContent: some View {
        VStack(spacing: 18) {
            if teachesQuestJournal {
                VStack(alignment: .leading, spacing: 8) {
                    Label("La tua prima missione", systemImage: "scroll")
                        .font(.headline)
                    Text("Tocca «Apri il diario», poi il nome della missione per leggerne i dettagli. «In corso» indica una missione aperta. La bandiera mostra il prossimo obiettivo. Qui puoi seguire i progressi del tuo ranch.")
                    Text("Con + puoi aggiungere un promemoria personale. Quando hai finito, torna alla radura e tocca «Riprendi il viaggio» nei comandi della scena.")
                }
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(darkInk)
                .sheetStyle()
                questJournal
                DisclosureGroup("In viaggio sulla Frontiera") {
                    VStack(alignment: .leading, spacing: 10) {
                        Label("«Al prossimo incontro» e «Vai alla meta» accelerano il viaggio. A ogni scelta il tempo si ferma.", systemImage: "clock")
                        Label("Con «Fai una sosta» puoi bere, riposare o rimontare la tenda.", systemImage: "tent.fill")
                        Label("All’arrivo puoi entrare nella località. Nei Diari di viaggio ritrovi il racconto del percorso.", systemImage: "book.closed")
                    }
                    .padding(.top, 8)
                }
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(darkInk)
                .tint(darkInk)
                .sheetStyle()
            }
            personalNotes
            if !teachesQuestJournal { questJournal }
            collectionSection(
                number: "11",
                title: "PNG MEMORABILI",
                icon: "person.2",
                values: character.encounteredCharacters,
                emptyText: "I personaggi incontrati durante il viaggio appariranno qui."
            )
            collectionSection(
                number: "12",
                title: "LUOGHI VISITATI",
                icon: "map",
                values: character.visitedLocations,
                emptyText: "I luoghi scoperti e visitati nella Frontiera appariranno qui."
            )
        }
    }

    private var personalNotes: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                sectionTitle("09", "DIARIO DI FRONTIERA")

                Button {
                    journalTitle = ""
                    journalText = ""
                    showingNewJournalEntry = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundStyle(gold)
                }
                .accessibilityLabel("Aggiungi una nota al diario")
            }

            if character.journalEntries.isEmpty {
                diaryEmptyState(
                    icon: "book.closed",
                    text: "Il diario è ancora vuoto. Registra qui ricordi, avvenimenti e decisioni importanti."
                )
            } else {
                ForEach(character.journalEntries) { entry in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(entry.title)
                                .font(.system(size: 13, weight: .bold, design: .serif))
                                .foregroundStyle(darkInk)

                            Spacer()

                            Text(entry.date, format: .dateTime.day().month().year())
                                .font(.system(size: 9, design: .serif))
                                .foregroundStyle(fadedInk)

                            Button {
                                journalEntryToDelete = entry
                            } label: {
                                Image(systemName: "trash")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(Color(red: 0.55, green: 0.18, blue: 0.12))
                                    .frame(width: 30, height: 30)
                                    .background(
                                        Color(red: 0.55, green: 0.18, blue: 0.12).opacity(0.10),
                                        in: Circle()
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Elimina nota: \(entry.title)")
                        }

                        Text(entry.text)
                            .font(.system(size: 12, design: .serif))
                            .foregroundStyle(fadedInk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(parchmentLight.opacity(0.72), in: RoundedRectangle(cornerRadius: 9))
                    .overlay {
                        RoundedRectangle(cornerRadius: 9)
                            .stroke(gold.opacity(0.32), lineWidth: 1)
                    }
                }
            }
        }
        .sheetStyle()
    }

    private var questJournal: some View {
        Button {
            showingQuestJournal = true
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("10", "DIARIO DELLE MISSIONI")
                HStack(spacing: 12) {
                    Image(systemName: "book.closed.fill")
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 4) {
                        if let current = character.quests.first(where: { !$0.isCompleted }) {
                            Text(current.quest.title(isFemale: isFemale))
                                .font(.headline)
                            Label(current.objective, systemImage: "flag")
                                .font(.subheadline)
                        } else {
                            Text(character.quests.isEmpty ? "Nessuna missione ricevuta" : "Tutte le missioni completate")
                        }
                        Text("Apri il diario (\(character.quests.count))")
                            .font(.footnote.bold())
                            .foregroundStyle(fadedInk)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                }
                .fontDesign(.serif)
                .foregroundStyle(darkInk)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheetStyle()
    }

    private var questJournalSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if character.quests.isEmpty {
                        diaryEmptyState(icon: "scroll", text: "Non hai ancora ricevuto missioni.")
                    } else {
                        Text("Tocca una missione per leggerne la storia e l’obiettivo.")
                            .font(.subheadline)
                            .foregroundStyle(fadedInk)
                        ForEach(character.quests) { entry in
                            DisclosureGroup {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text(entry.quest.summary(isFemale: isFemale))
                                    Label(entry.objective, systemImage: entry.isCompleted ? "checkmark.circle.fill" : "flag.fill")
                                        .font(.subheadline.bold())
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 10)
                            } label: {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(entry.quest.title(isFemale: isFemale))
                                        .font(.headline)
                                    Label(entry.isCompleted ? "Completata" : "In corso",
                                          systemImage: entry.isCompleted ? "checkmark.seal.fill" : "scroll")
                                        .font(.caption.bold())
                                        .foregroundStyle(fadedInk)
                                }
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                            }
                            .padding(14)
                            .background(parchmentLight, in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .frame(maxWidth: 620, alignment: .leading)
                .padding()
            }
            .background(parchment.ignoresSafeArea())
            .fontDesign(.serif)
            .foregroundStyle(darkInk)
            .navigationTitle("Diario delle missioni")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(parchmentLight, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Chiudi") { showingQuestJournal = false }
                }
            }
        }
        .tint(darkInk)
        .preferredColorScheme(.light)
    }

    private func diaryEmptyState(icon: String, text: String) -> some View {
        VStack(spacing: 10) {
            placeholderIcon(icon)

            Text(text)
                .font(.system(size: 12, design: .serif))
                .foregroundStyle(fadedInk)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private func collectionSection(
        number: String,
        title: String,
        icon: String,
        values: [String],
        emptyText: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle(number, title)

            if values.isEmpty {
                diaryEmptyState(icon: icon, text: emptyText)
            } else {
                ForEach(values, id: \.self) { value in
                    Label(value, systemImage: icon)
                        .font(.system(size: 13, weight: .semibold, design: .serif))
                        .foregroundStyle(darkInk)
                        .padding(.vertical, 7)
                }
            }
        }
        .sheetStyle()
    }

    private var newJournalEntrySheet: some View {
        NavigationStack {
            Form {
                Section("Nuova annotazione") {
                    TextField("Titolo", text: $journalTitle)
                    TextField("Cosa è successo?", text: $journalText, axis: .vertical)
                        .lineLimit(4...8)
                }
            }
            .navigationTitle("Diario")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annulla") {
                        showingNewJournalEntry = false
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        saveJournalEntry()
                    }
                    .disabled(
                        journalTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || journalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private var isJournalDeleteAlertPresented: Binding<Bool> {
        Binding(
            get: { journalEntryToDelete != nil },
            set: { isPresented in
                if !isPresented {
                    journalEntryToDelete = nil
                }
            }
        )
    }

    private func deletePendingJournalEntry() {
        guard let entry = journalEntryToDelete else { return }

        var updatedCharacter = character
        updatedCharacter.journalEntries.removeAll { $0.id == entry.id }
        onCharacterChange(updatedCharacter)
        journalEntryToDelete = nil
    }

    private func saveJournalEntry() {
        let title = journalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let text = journalText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !title.isEmpty, !text.isEmpty else { return }

        var updatedCharacter = character
        updatedCharacter.addJournalEntry(title: title, text: text, date: journalDate ?? Date())
        onCharacterChange(updatedCharacter)
        showingNewJournalEntry = false
    }

    // MARK: - Componenti grafici

    private func appearanceDetail(
        icon: String,
        title: String,
        value: String
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(gold)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 8, weight: .bold, design: .serif))
                    .tracking(0.7)
                    .foregroundStyle(fadedInk)

                Text(value)
                    .font(.system(size: 12, weight: .semibold, design: .serif))
                    .foregroundStyle(darkInk)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(parchmentLight.opacity(0.65))
        .overlay {
            RoundedRectangle(cornerRadius: 5)
                .stroke(gold.opacity(0.35), lineWidth: 0.8)
        }
    }

    private func statRow(
        name: String,
        value: Int,
        maximum: Int
    ) -> some View {
        HStack(spacing: 10) {
            Text(name.uppercased())
                .font(.system(size: 11, weight: .bold, design: .serif))
                .foregroundStyle(darkInk)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 5) {
                ForEach(1...maximum, id: \.self) { point in
                    Circle()
                        .fill(point <= value ? gold : fadedInk.opacity(0.16))
                        .frame(width: 12, height: 12)
                        .overlay {
                            Circle().stroke(gold.opacity(0.65), lineWidth: 0.7)
                        }
                }
            }

            Text("\(value)")
                .font(.system(size: 14, weight: .black, design: .serif))
                .foregroundStyle(darkInk)
                .frame(width: 20)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(parchmentLight.opacity(0.72), in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(gold.opacity(0.25), lineWidth: 0.8)
        }
    }

    private func abilityRow(name: String, value: Int) -> some View {
        HStack(spacing: 10) {
            Text(name)
                .font(.system(size: 11, weight: .semibold, design: .serif))
                .foregroundStyle(darkInk)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 4) {
                ForEach(1...max(5, value), id: \.self) { point in
                    Circle()
                        .fill(point <= value ? gold : fadedInk.opacity(0.15))
                        .frame(width: 9, height: 9)
                        .overlay {
                            Circle().stroke(gold.opacity(0.55), lineWidth: 0.6)
                        }
                }
            }

            Text("\(value)")
                .font(.system(size: 13, weight: .black, design: .serif))
                .foregroundStyle(darkInk)
                .frame(width: 20)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(parchmentLight.opacity(0.72), in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(gold.opacity(0.25), lineWidth: 0.8)
        }
    }

    private func informationRow(_ title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(0.8)
                .foregroundStyle(fadedInk)

            Spacer(minLength: 5)

            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .serif))
                .foregroundStyle(darkInk)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            Rectangle().fill(gold.opacity(0.35)).frame(height: 0.6)
        }
    }

    private func sectionTitle(_ number: String, _ title: String) -> some View {
        HStack(spacing: 10) {
            Text(number)
                .font(.system(size: 12, weight: .black, design: .serif))
                .foregroundStyle(parchmentLight)
                .frame(width: 28, height: 28)
                .background(darkInk)
                .clipShape(Circle())
                .overlay {
                    Circle().stroke(gold, lineWidth: 1)
                }

            Text(title)
                .font(.system(size: 14, weight: .black, design: .serif))
                .tracking(1)
                .foregroundStyle(darkInk)
                .minimumScaleFactor(0.75)
                .lineLimit(1)

            Spacer(minLength: 0)

            Image(systemName: "star.fill")
                .font(.system(size: 9))
                .foregroundStyle(gold)
        }
        .padding(.bottom, 9)
        .overlay(alignment: .bottom) {
            Rectangle().fill(gold).frame(height: 1)
        }
    }

    private func placeholderIcon(_ icon: String) -> some View {
        Image(systemName: icon)
            .font(.system(size: 35, weight: .light))
            .foregroundStyle(gold)
            .frame(width: 75, height: 75)
            .background(parchmentLight.opacity(0.65))
            .clipShape(Circle())
            .overlay {
                Circle().stroke(gold.opacity(0.5), lineWidth: 1)
            }
    }

    private var footer: some View {
        VStack(spacing: 8) {
            Rectangle().fill(gold).frame(height: 1)

            Text("FRONTIERA 1827")
                .font(.system(size: 11, weight: .black, design: .serif))
                .tracking(3)
                .foregroundStyle(parchment)

            Text("LA FRONTIERA NON DIMENTICA")
                .font(.system(size: 8, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(parchment.opacity(0.65))

            Rectangle().fill(gold).frame(height: 1)
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 8)
    }

    private var bottomBar: some View {
        Button {
            onBack()
        } label: {
            HStack(spacing: 9) {
                Image(systemName: "xmark")

                Text(teachesQuestJournal ? "TORNA ALLA RADURA" : "CHIUDI SCHEDA")
                    .tracking(2)
            }
            .font(.system(size: 12, weight: .bold, design: .serif))
            .foregroundStyle(parchmentLight)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(darkInk)
            .overlay(alignment: .top) {
                Rectangle().fill(gold).frame(height: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private extension View {
    func sheetStyle() -> some View {
        self
            .padding(18)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.96, green: 0.90, blue: 0.77),
                        Color(red: 0.91, green: 0.83, blue: 0.67)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color(red: 0.48, green: 0.34, blue: 0.20).opacity(0.42), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.16), radius: 8, y: 4)
    }
}

#Preview {
    CharacterSheetView(
        character: PlayerCharacter(
            firstName: "John",
            lastName: "Morgan",
            gender: "male",
            origin: "northAmerica",
            country: "Stati Uniti",
            skinColor: "Medio-chiara",
            eyeColor: "Marrone",
            hairColor: "Castano scuro",
            attributes: [
                "Corpo": 4,
                "Agilità": 3,
                "Mente": 3,
                "Volontà": 2,
                "Socialità": 2
            ],
            abilities: [
                "Cavalcare": 3,
                "Sparare": 3,
                "Allevare": 2,
                "Commerciare": 2,
                "Cucinare": 2,
                "Pescare": 1,
                "Cacciare": 1,
                "Costruire": 1,
                "Cucire": 1,
                "Negoziare": 1,
                "Investigare": 1,
                "Guidare un carro": 0
            ]
        )
    )
}
