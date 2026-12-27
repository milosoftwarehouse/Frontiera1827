import SwiftUI

enum TentDressingSlotGroup: Equatable {
    case clothing
    case legs
    case equipment
    case storage
}

struct TentDressingSlot: Identifiable {
    let id: String
    let title: String
    let symbol: String
    let objectName: String?
    var group: TentDressingSlotGroup
    let bodySlotID: String?
    let objectID: UUID?
    let draggableObjectID: UUID?
    let contents: [WorldObject]
    let containerID: UUID?
    let compartmentID: String?

    // Nelle scatole monocalibro basta una riga trascinabile per prelevare un colpo.
    var displayedContents: [WorldObject] {
        guard compartmentID == "munizioni", let first = contents.first,
            contents.allSatisfy({
                $0.name == first.name && $0.condition == first.condition
                    && $0.customProperties == first.customProperties && $0.physicalProperties == first.physicalProperties
            })
        else { return contents }
        return [first]
    }

    init(
        id: String,
        title: String,
        symbol: String,
        objectName: String?,
        group: TentDressingSlotGroup,
        bodySlotID: String? = nil,
        objectID: UUID? = nil,
        draggableObjectID: UUID? = nil,
        contents: [WorldObject] = [],
        containerID: UUID? = nil,
        compartmentID: String? = nil
    ) {
        self.id = id
        self.title = title
        self.symbol = symbol
        self.objectName = objectName
        self.group = group
        self.bodySlotID = bodySlotID
        self.objectID = objectID
        self.draggableObjectID = draggableObjectID
        self.contents = contents
        self.containerID = containerID
        self.compartmentID = compartmentID
    }
}

/// Organizza i capi per posizione sul corpo e permette di cambiare abbigliamento.
struct TentDressingRoomView: View {
    let character: PlayerCharacter
    let slots: [TentDressingSlot]
    let lesson: TutorialStep?
    let onLessonUnavailable: () -> Void
    let onDrop: (UUID, String) -> Bool
    let onDropToStorage: (UUID, UUID, String) -> Bool
    let onSelect: (String) -> Void
    let onSelectObject: (UUID) -> Void

    private let ink = Color(red: 0.19, green: 0.12, blue: 0.07)
    private let gold = FrontierPalette.gold
    private let paper = Color(red: 0.94, green: 0.86, blue: 0.70)
    private let occupied = Color(red: 0.34, green: 0.48, blue: 0.29)

    @State private var query = ""
    @State private var occupiedOnly = false

    private var visibleSlots: [TentDressingSlot] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return slots.filter { slot in
            if occupiedOnly && slot.objectName == nil && slot.contents.isEmpty { return false }
            return term.isEmpty || slot.title.localizedStandardContains(term)
                || slot.objectName?.localizedStandardContains(term) == true
                || slot.contents.contains { $0.name.localizedStandardContains(term) }
        }
    }

    private var isFemale: Bool {
        let value = character.gender.lowercased()
        return value.contains("female") || value.contains("donna")
    }

    private var clothingSlots: [TentDressingSlot] {
        visibleSlots.filter { $0.group == .clothing }
    }

    private var legSlots: [TentDressingSlot] {
        visibleSlots.filter { $0.group == .legs }
    }

    private var handAndEquipmentSlots: [TentDressingSlot] {
        visibleSlots.filter { $0.group == .equipment }
    }

    private var storageSlots: [TentDressingSlot] {
        visibleSlots.filter { $0.group == .storage }
    }

    private var occupiedCount: Int {
        slots.filter { $0.objectName != nil || !$0.contents.isEmpty }.count
    }

    private var objectCount: Int {
        slots.reduce(into: 0) { count, slot in
            count +=
                slot.contents.isEmpty
                ? (slot.objectName == nil ? 0 : 1)
                : slot.contents.count
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: GameLayout.gap) {
            if let lesson, lesson.inventoryLesson {
                transferLesson(lesson)
            } else {
                wardrobe
            }
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color(red: 0.25, green: 0.18, blue: 0.12), Color(red: 0.15, green: 0.12, blue: 0.09)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(gold.opacity(0.55), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.2), radius: 12, y: 5)
    }

    @ViewBuilder
    private var wardrobe: some View {
        header
        characterCard
        HStack {
            Image(systemName: "magnifyingglass")
            TextField("Cerca un capo, una tasca o un oggetto", text: $query)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button("Cancella", systemImage: "xmark.circle.fill") { query = "" }
                    .labelStyle(.iconOnly)
            }
        }
        .padding(12)
        .background(paper, in: RoundedRectangle(cornerRadius: 10))
        .foregroundStyle(ink)
        Toggle("Solo spazi occupati", isOn: $occupiedOnly)
            .foregroundStyle(paper)
            .tint(occupied)
        if visibleSlots.isEmpty {
            Button("Nessun risultato · Mostra tutto") {
                query = ""
                occupiedOnly = false
            }
            .foregroundStyle(paper)
            .padding(.vertical, 12)
        }
        if !clothingSlots.isEmpty {
            slotSection(
                title: "ABBIGLIAMENTO",
                subtitle: "Indumenti della parte superiore",
                icon: "tshirt.fill",
                slots: clothingSlots
            )
        }
        if !legSlots.isEmpty {
            slotSection(
                title: "GAMBE",
                subtitle: "Jeans e calzature",
                icon: "figure.walk",
                slots: legSlots
            )
        }
        if !handAndEquipmentSlots.isEmpty {
            slotSection(
                title: "MANI E ATTREZZATURA",
                subtitle: "Oggetti impugnati e agganciati alla cintura",
                icon: "hand.raised.fill",
                slots: handAndEquipmentSlots
            )
        }
        if !storageSlots.isEmpty {
            slotSection(
                title: "TASCHE E CAPI CONTENITORE",
                subtitle: "Scomparti, scatole e armi trasportate",
                icon: "shippingbox.fill",
                slots: storageSlots
            )
        }
    }

    @ViewBuilder
    private func transferLesson(_ step: TutorialStep) -> some View {
        let instruction = switch step {
        case .scarf: "Trascina il foulard dal collo alla mano libera."
        case .wear: "Ora trascina il foulard sul collo per indossarlo di nuovo."
        default: "Trascina un colpo dalla scatola nella pistola. Ogni alloggiamento accetta una sola cartuccia."
        }
        Text("EQUIPAGGIAMENTO · \(step.number)/\(TutorialStep.count)")
            .font(.caption.bold()).foregroundStyle(paper)
        if slots.count == 2, let source = slots.first, let target = slots.last,
            let objectID = source.draggableObjectID ?? source.contents.first?.id {
            Text(instruction).font(.headline).multilineTextAlignment(.center).foregroundStyle(paper)
            Label(source.contents.first?.name ?? source.objectName ?? source.title, systemImage: source.symbol)
                .font(.headline).padding().frame(maxWidth: .infinity)
                .background(paper, in: RoundedRectangle(cornerRadius: 10)).foregroundStyle(ink)
                .draggable(objectID.uuidString)
            Image(systemName: "arrow.down").foregroundStyle(paper).accessibilityHidden(true)
            Button {
                _ = transfer(objectID, to: target)
            } label: {
                Label(target.title, systemImage: target.symbol)
                    .padding().frame(maxWidth: .infinity, minHeight: 72)
                    .foregroundStyle(paper)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(paper, style: StrokeStyle(lineWidth: 2, dash: [6])))
            }
            .accessibilityHint("Tocca due volte per trasferire l’oggetto.")
            .dropDestination(for: String.self) { ids, _ in
                guard ids.first == objectID.uuidString else { return false }
                return transfer(objectID, to: target)
            }
            Text("Puoi anche toccare la destinazione tratteggiata.")
                .font(.footnote).foregroundStyle(paper)
        } else {
            Text("Oggetto o spazio libero non disponibile. Puoi proseguire senza questa prova.")
                .foregroundStyle(paper)
            Button("Prosegui", action: onLessonUnavailable).buttonStyle(.borderedProminent)
        }
    }

    private func transfer(_ id: UUID, to target: TentDressingSlot) -> Bool {
        if let position = target.bodySlotID { return onDrop(id, position) }
        guard let container = target.containerID, let slot = target.compartmentID else { return false }
        return onDropToStorage(id, container, slot)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Image(systemName: "person.crop.rectangle.stack.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(gold)
                .frame(width: 42, height: 42)
                .background(gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                Text("SPOGLIATOIO DA CAMPO")
                    .font(.system(size: 15, weight: .black, design: .serif))
                    .tracking(0.7)
                    .foregroundStyle(paper)
                Text("Tocca un oggetto per vedere le azioni disponibili.")
                    .font(.system(size: 11, weight: .medium, design: .serif))
                    .foregroundStyle(paper.opacity(0.72))
            }

            Spacer(minLength: 0)
        }
    }

    private var characterCard: some View {
        HStack(spacing: 14) {
            Image(isFemale ? "TentProtagonistFemale" : "TentProtagonistMale")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 108)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text("PERSONAGGIO")
                    .font(.system(size: 9, weight: .black, design: .serif))
                    .tracking(1.2)
                    .foregroundStyle(paper.opacity(0.65))

                Text("\(character.firstName)\n\(character.lastName)")
                    .font(.system(size: 18, weight: .bold, design: .serif))
                    .foregroundStyle(paper)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)

                Rectangle()
                    .fill(gold.opacity(0.55))
                    .frame(width: 44, height: 1)

                Text("\(objectCount) oggetti · \(occupiedCount) spazi occupati")
                    .font(.system(size: 11, weight: .medium, design: .serif))
                    .foregroundStyle(paper.opacity(0.8))

                Label("Trascina dalle mani o dalle tasche per spostare un oggetto.", systemImage: "hand.draw")
                    .font(.system(size: 13, weight: .medium, design: .serif))
                    .foregroundStyle(gold)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
        .background(
            LinearGradient(
                colors: [Color(red: 0.34, green: 0.25, blue: 0.16), Color(red: 0.21, green: 0.16, blue: 0.11)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 15, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(gold.opacity(0.45), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private func slotSection(
        title: String,
        subtitle: String,
        icon: String,
        slots: [TentDressingSlot]
    ) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(gold)
                    .frame(width: 25, height: 25)
                    .background(gold.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 11, weight: .black, design: .serif))
                        .tracking(0.6)
                        .foregroundStyle(paper)
                    Text(subtitle)
                        .font(.system(size: 9, design: .serif))
                        .foregroundStyle(paper.opacity(0.65))
                }
                Spacer(minLength: 0)
            }

            if slots.isEmpty {
                Text("Nessuno slot disponibile")
                    .font(.system(size: 10, design: .serif))
                    .foregroundStyle(paper.opacity(0.55))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 7)
            } else {
                VStack(spacing: 7) {
                    ForEach(slots) { slot in
                        slotCard(slot)
                    }
                }
            }
        }
        .padding(11)
        .background(ink.opacity(0.34), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(paper.opacity(0.09), lineWidth: 1)
        }
    }

    private func slotCard(_ slot: TentDressingSlot) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                if slot.objectID != nil { onSelect(slot.id) }
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: slot.symbol)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(slot.objectName == nil && slot.contents.isEmpty ? gold : paper)
                        .frame(width: 30, height: 30)
                        .background(
                            slot.objectName == nil && slot.contents.isEmpty
                                ? gold.opacity(0.12) : occupied.opacity(0.8),
                            in: Circle()
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(slot.title)
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .foregroundStyle(paper)
                            .lineLimit(2)

                        if slot.contents.isEmpty {
                            Text(slot.objectName ?? "Vuoto")
                                .font(
                                    .system(
                                        size: 13, weight: slot.objectName == nil ? .regular : .semibold, design: .serif)
                                )
                                .foregroundStyle(slot.objectName == nil ? paper.opacity(0.58) : paper.opacity(0.9))
                                .lineLimit(2)
                        } else {
                            Text("\(slot.contents.count) oggett\(slot.contents.count == 1 ? "o" : "i")")
                                .font(.system(size: 9, weight: .medium, design: .serif))
                                .foregroundStyle(paper.opacity(0.68))
                        }
                    }

                    Spacer(minLength: 4)

                    if slot.objectName != nil || !slot.contents.isEmpty {
                        Circle()
                            .fill(occupied)
                            .frame(width: 7, height: 7)
                            .overlay(Circle().stroke(paper.opacity(0.8), lineWidth: 0.7))
                    }

                    Image(systemName: slot.objectID == nil ? "arrow.down.to.line" : "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(paper.opacity(0.45))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(slot.objectID == nil)

            if !slot.contents.isEmpty {
                VStack(spacing: 4) {
                    if slot.displayedContents.count < slot.contents.count {
                        Text("Trascina la riga per spostare un colpo alla volta.")
                            .font(.footnote)
                            .foregroundStyle(paper)
                    }
                    ForEach(slot.displayedContents) { object in
                        Button {
                            onSelectObject(object.id)
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 5))
                                    .foregroundStyle(gold)
                                Text(object.name)
                                    .font(.system(.footnote, design: .serif, weight: .medium))
                                    .foregroundStyle(paper.opacity(0.92))
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer(minLength: 0)
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 8, weight: .semibold))
                                    .foregroundStyle(paper.opacity(0.48))
                            }
                            .padding(.horizontal, 9)
                            .frame(minHeight: 44)
                            .background(ink.opacity(0.32), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .draggable(object.id.uuidString)
                        .accessibilityLabel("\(object.name), contenuto di \(slot.title)")
                    }
                }
                .padding(.leading, 39)
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(red: 0.30, green: 0.23, blue: 0.16), in: RoundedRectangle(cornerRadius: 11, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(
                    slot.objectName != nil || !slot.contents.isEmpty ? gold.opacity(0.65) : gold.opacity(0.26),
                    lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        .dropDestination(for: String.self) { values, _ in
            guard let rawID = values.first, let id = UUID(uuidString: rawID) else { return false }
            if let bodySlotID = slot.bodySlotID {
                return onDrop(id, bodySlotID)
            }
            if let containerID = slot.containerID, let compartmentID = slot.compartmentID {
                return onDropToStorage(id, containerID, compartmentID)
            }
            return false
        }
        .draggable(slot.draggableObjectID?.uuidString ?? "")
        .accessibilityHint(
            slot.containerID != nil
                ? "Trascina qui per riporre un oggetto in questo scomparto. Tocca un contenuto per i dettagli."
                : "Trascina qui un oggetto compatibile o tocca per selezionare.")
    }
}
