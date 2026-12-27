import SwiftUI

/// Permette di ispezionare e spostare gli oggetti tra mani, equipaggiamento e contenitori.
struct CharacterInventoryView: View {
    let campService: CampWorldInteractionService?
    let canDepositInSupplies: Bool
    var tentCharacter: PlayerCharacter? = nil

    var transferLesson: TutorialStep?
    var onLessonUnavailable: () -> Void = {}
    var onTentTransfer: () -> Void = {}
    var onRequestGroundPlacement: (WorldObject) -> Void = { _ in }
    var onRequestSuppliesDeposit: (WorldObject) -> Void = { _ in }
    var onEat: (WorldObject) -> Void = { _ in }
    var onDrink: (WorldObject) -> Void = { _ in }
    var onStoreInContainer: (WorldObject, WorldObject, String) -> Void = { _, _, _ in }
    var onRetrieveFromContainer: (WorldObject) -> Void = { _ in }
    var onMoveToBodySlot: (WorldObject, String) -> Void = { _, _ in }
    var onMoveToHand: (WorldObject, WorldObjectHand) -> Void = { _, _ in }
    var onRemoveClothing: (WorldObject, WorldObject) -> Void = { _, _ in }
    var onDrawWeapon: (WorldObject) -> Void = { _ in }
    var onReturnToOriginalPosition: (WorldObject) -> Void = { _ in }

    @State private var heldObjects: [WorldObject] = []
    @State private var inventoryObjects: [WorldObject] = []
    @State private var selectedObject: WorldObject?
    @State private var selectedContainer: WorldObject?
    @State private var pendingStorageObject: WorldObject?
    @State private var actionMessage: String?
    @State private var searchText = ""
    @State private var expandedWornSlots: Set<String> = []

    private let parchment = Color(red: 0.88, green: 0.78, blue: 0.59)
    private let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    private let darkInk = Color(red: 0.19, green: 0.12, blue: 0.07)
    private let fadedInk = Color(red: 0.39, green: 0.29, blue: 0.19)
    private let gold = FrontierPalette.gold

    private var twoHandedObject: WorldObject? {
        heldObjects.first { $0.physicalProperties.requiredHands >= 2 }
    }

    private var leftObject: WorldObject? {
        twoHandedObject ?? heldObjects.first { $0.location.hand == .left }
    }

    private var rightObject: WorldObject? {
        twoHandedObject ?? heldObjects.first { $0.location.hand == .right }
    }

    private var totalMass: Double {
        inventoryObjects.reduce(0) {
            $0 + (($1.physicalProperties.massInGrams ?? 0) * Double($1.quantity))
        }
    }

    private var totalVolume: Double {
        inventoryObjects.reduce(0) {
            $0 + (($1.physicalProperties.volumeInMilliliters ?? 0) * Double($1.quantity))
        }
    }

    private var wornObjects: [WorldObject] {
        inventoryObjects.filter { $0.location.kind == .onBody }
    }

    private var backpackObjects: [WorldObject] {
        storedObjects(for: "backpack")
    }

    private var otherInventoryObjects: [WorldObject] {
        inventoryObjects.filter { object in
            object.location.kind == .attachedToSupport
                || (object.location.kind != .held && object.location.kind != .onBody
                    && object.location.kind != .insideContainer)
        }
    }

    private func removalDestinations(for object: WorldObject) -> [WorldObject] {
        ["starter_backpack", "starter_satchel", "tent_chest"].compactMap { key in
            guard let destination = campService?.object(withCampObjectKey: key),
                destination.id != object.id, !destination.isDestroyed,
                destination.location.kind == .onBody || key == "tent_chest"
            else { return nil }
            return destination
        }
    }

    private var storageContainers: [WorldObject] {
        inventoryObjects.filter { object in
            guard object.customProperties["containerType"] != "saddlebag",
                object.customProperties["storageClass"] != "saddlebag"
            else {
                return false
            }

            return object.category == .container || InventoryStorageSlots.magazine(for: object) != nil
                || [
                    "holster",
                    "shirtPocket",
                    "coatPocket",
                    "jeansPocket",
                    "bootStorage",
                    "belt",
                    "ammunitionBox"
                ].contains(object.customProperties["storageClass"])
        }
    }

    private func storedObjects(for containerType: String) -> [WorldObject] {
        inventoryObjects.filter { object in
            guard object.location.kind == .insideContainer,
                let containerID = object.location.parentObjectID,
                let container = campService?.object(withID: containerID)
            else {
                return false
            }

            return container.customProperties["containerType"] == containerType
                || container.customProperties["storageClass"] == containerType
        }
    }

    private var tentDressingSlots: [TentDressingSlot] {
        let definitions: [(id: String, title: String, symbol: String, group: TentDressingSlotGroup)] = [
            ("head", "Capo", "hat.fill", .clothing),
            ("neck", "Collo", "scarf", .clothing),
            ("torso", "Torso", "tshirt.fill", .clothing),
            ("shoulderSling", "Spalla", "figure.arms.open", .clothing),
            ("waist", "Jeans / vita", "figure.walk", .legs),
            ("leftFoot", "Piede SX", "shoe.fill", .legs),
            ("rightFoot", "Piede DX", "shoe.fill", .legs),
            ("leftHand", "Mano SX", "hand.raised.fill", .equipment),
            ("rightHand", "Mano DX", "hand.raised.fill", .equipment)
        ]

        let bothHandsOccupied = twoHandedObject != nil
        let bodySlots = definitions.filter { !bothHandsOccupied || $0.id != "rightHand" }.map { definition in
            let isHand = definition.id == "leftHand" || definition.id == "rightHand"
            let layers = wornObjects.filter { $0.location.bodyPosition == definition.id }
                .sorted { ($0.customProperties["equipmentLayer"] ?? "") < ($1.customProperties["equipmentLayer"] ?? "") }
            let object = handObject(for: definition.id) ?? layers.first ?? objectForBodySlot(definition.id)
            return TentDressingSlot(
                id: definition.id,
                title: isHand && bothHandsOccupied ? "Entrambe le mani" : definition.title,
                symbol: definition.symbol,
                objectName: object?.name,
                group: definition.group,
                bodySlotID: definition.id,
                objectID: object?.id,
                draggableObjectID: layers.count > 1 ? nil : object?.id,
                contents: !isHand && layers.count > 1 ? layers : []
            )
        }

        // Mantieni i colpi accanto all’arma anche quando cambia mano o passa alla spalla.
        var remaining = wearableContainerSlots
        var result: [TentDressingSlot] = []
        for body in bodySlots {
            result.append(body)
            guard let id = body.objectID else { continue }
            let rounds = remaining.filter { $0.containerID == id && $0.compartmentID?.hasPrefix("round_") == true }
            for var round in rounds {
                round.group = body.group
                result.append(round)
            }
            if !rounds.isEmpty { remaining.removeAll { $0.containerID == id } }
        }
        return result + remaining
    }

    // Le prove usano gli stessi oggetti e gli stessi alloggiamenti della partita.
    private var lessonSlots: [TentDressingSlot] {
        let slots = tentDressingSlots
        guard let transferLesson, transferLesson.inventoryLesson else { return slots }
        switch transferLesson {
        case .scarf, .wear:
            guard let source = slots.first(where: { slot in
                let correctPosition = transferLesson == .wear
                    ? slot.bodySlotID == "leftHand" || slot.bodySlotID == "rightHand"
                    : slot.bodySlotID == "neck"
                guard correctPosition, let id = slot.draggableObjectID else { return false }
                return inventoryObjects.contains { $0.id == id && WorldObjectCatalog.entry(for: $0)?.id == .scarf }
            }),
                let target = slots.first(where: {
                    let hand = $0.bodySlotID == "leftHand" || $0.bodySlotID == "rightHand"
                    return $0.objectID == nil && (transferLesson == .wear ? $0.bodySlotID == "neck" : hand)
                }) else { return [] }
            return [source, target]
        case .reload:
            guard let pistol = inventoryObjects.first(where: { WorldObjectCatalog.entry(for: $0)?.id == .pistol }),
                let target = slots.first(where: { $0.containerID == pistol.id && $0.contents.isEmpty }),
                let source = slots.first(where: { slot in
                    guard slot.compartmentID == "munizioni", let round = slot.contents.first else { return false }
                    return InventoryStorageSlots.canStore(round, in: pistol)
                }) else { return [] }
            return [source, target]
        default: return slots
        }
    }

    private var wearableContainerSlots: [TentDressingSlot] {
        storageContainers
            .flatMap { container in
                let storageClass =
                    container.customProperties["storageClass"] ?? container.customProperties["containerType"] ?? ""
                let group: TentDressingSlotGroup =
                    storageClass == "belt" || storageClass == "holster"
                    ? .equipment
                    : .storage

                return InventoryStorageSlots.slots(for: container).map { compartment in
                    let contents =
                        inventoryObjects
                        .filter { object in
                            guard object.location.kind == .insideContainer,
                                object.location.parentObjectID == container.id
                            else {
                                return false
                            }

                            return InventoryStorageSlots.compartment(of: object, in: container) == compartment.id
                        }
                        .sorted {
                            if $0.createdAt == $1.createdAt {
                                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                            }
                            return $0.createdAt < $1.createdAt
                        }

                    return TentDressingSlot(
                        id: "container-\(container.id.uuidString)-\(compartment.id)",
                        title: "\(container.name) · \(compartment.title)",
                        symbol: storageSymbol(for: storageClass),
                        objectName: contents.first?.name,
                        group: group,
                        objectID: contents.first?.id ?? container.id,
                        contents: contents,
                        containerID: container.id,
                        compartmentID: compartment.id
                    )
                }
            }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    private func handObject(for slotID: String) -> WorldObject? {
        guard slotID == "leftHand" || slotID == "rightHand" else { return nil }
        let hand: WorldObjectHand = slotID == "leftHand" ? .left : .right
        return twoHandedObject ?? heldObjects.first { $0.location.hand == hand }
    }

    private func storageSymbol(for storageClass: String) -> String {
        switch storageClass {
        case "belt": return "belt"
        case "holster": return "pistol"
        case "shirtPocket", "coatPocket", "jeansPocket": return "rectangle.grid.1x2"
        case "bootStorage": return "shoeprints.fill"
        case "ammunitionBox": return "shippingbox.fill"
        default: return "tray"
        }
    }

    // MARK: - Trasferimenti nella tenda

    private func moveObjectToTentSlot(_ objectID: UUID, slot: String) -> Bool {
        performTentTransfer(objectID) { service in
            switch slot {
            case "leftHand", "rightHand":
                try service.moveObjectToHand(objectID: objectID, hand: slot == "leftHand" ? .left : .right)
            default:
                try service.moveToBodySlot(objectID: objectID, slot: slot)
            }
        }
    }

    private func performTentTransfer(
        _ objectID: UUID, move: (CampWorldInteractionService) throws -> Void
    ) -> Bool {
        guard let campService, inventoryObjects.contains(where: { $0.id == objectID }) else { return false }
        do {
            try move(campService)
            refreshInventory()
            onTentTransfer()
            return true
        } catch {
            actionMessage = error.localizedDescription
            return false
        }
    }

    private func selectTentSlotObject(_ slotID: String) {
        guard let slot = tentDressingSlots.first(where: { $0.id == slotID }) else { return }
        if let objectID = slot.objectID {
            selectedObject =
                inventoryObjects.first(where: { $0.id == objectID }) ?? heldObjects.first(where: { $0.id == objectID })
        } else if let bodySlotID = slot.bodySlotID {
            selectedObject = objectForBodySlot(bodySlotID)
        } else {
            selectedObject = nil
        }
    }

    private func selectTentObject(_ objectID: UUID) {
        selectedObject =
            inventoryObjects.first(where: { $0.id == objectID }) ?? heldObjects.first(where: { $0.id == objectID })
    }

    private func storeObjectInTentCompartment(_ objectID: UUID, containerID: UUID, compartmentID: String) -> Bool {
        performTentTransfer(objectID) { service in
            try service.storeInContainer(objectID: objectID, containerID: containerID, compartment: compartmentID)
        }
    }

    var body: some View {
        VStack(spacing: GameLayout.gap) {
            if let tentCharacter {
                TentDressingRoomView(
                    character: tentCharacter,
                    slots: lessonSlots,
                    lesson: transferLesson,
                    onLessonUnavailable: onLessonUnavailable,
                    onDrop: moveObjectToTentSlot,
                    onDropToStorage: storeObjectInTentCompartment,
                    onSelect: selectTentSlotObject,
                    onSelectObject: selectTentObject
                )
            } else {
                inventorySummary
                searchField
                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    handsSection
                    equipmentSection
                } else {
                    searchResultsSection
                }
            }

            refreshButton
        }
        .onAppear {
            refreshInventory()
        }
        .sheet(item: $selectedObject) { object in
            objectDetailSheet(for: object)
        }
        .sheet(item: $selectedContainer) { container in
            containerDetailSheet(for: container)
        }
        .alert(
            "Interazione con l'oggetto",
            isPresented: Binding(
                get: { actionMessage != nil },
                set: { if !$0 { actionMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                actionMessage = nil
            }
        } message: {
            Text(actionMessage ?? "")
        }
    }

    // MARK: - Riepilogo

    private var inventorySummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "backpack.fill")
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(Color(red: 0.97, green: 0.84, blue: 0.58))
                    .frame(width: 46, height: 46)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 3) {
                    Text("IL TUO EQUIPAGGIAMENTO")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(parchmentLight)
                    Text("\(inventoryObjects.count) oggetti · ogni unità è separata")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(parchmentLight.opacity(0.72))
                }

                Spacer(minLength: 0)

                Image(systemName: "sparkle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(red: 0.91, green: 0.69, blue: 0.35))
            }

            HStack(spacing: 8) {
                summaryItem(icon: "scalemass", title: "PESO", value: formattedMass)
                summaryItem(icon: "cube", title: "VOLUME", value: formattedVolume)
                summaryItem(icon: "tshirt", title: "INDOSSO", value: "\(wornObjects.count)")
            }
        }
        .padding(15)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.25, green: 0.18, blue: 0.12),
                    Color(red: 0.15, green: 0.12, blue: 0.09)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.16), radius: 12, y: 5)
    }

    // MARK: - Ricerca nell’inventario

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(fadedInk)

            TextField("Cerca tra i tuoi oggetti", text: $searchText)
                .font(.system(size: 14, design: .rounded))
                .foregroundStyle(darkInk)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .accessibilityLabel("Cerca nell'inventario")

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(fadedInk.opacity(0.7))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Cancella ricerca")
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(parchmentLight, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(darkInk.opacity(0.08), lineWidth: 1)
        }
    }

    private var searchResultsSection: some View {
        let matches = inventoryObjects.filter(matchesSearch)
        return inventoryObjectsSection(
            number: "⌕",
            title: "RISULTATI",
            icon: "magnifyingglass",
            description: matches.isEmpty
                ? "Nessun oggetto corrisponde alla ricerca." : "\(matches.count) oggetti trovati",
            objects: matches,
            emptyMessage: "PROVA UN ALTRO NOME"
        )
    }

    private func matchesSearch(_ object: WorldObject) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return true }
        return object.name.localizedCaseInsensitiveContains(query)
            || object.category.rawValue.localizedCaseInsensitiveContains(query)
            || objectLocationDescription(object).localizedCaseInsensitiveContains(query)
            || (object.customProperties["description"]?.localizedCaseInsensitiveContains(query) ?? false)
    }

    private var formattedMass: String {
        if totalMass >= 1000 {
            return String(format: "%.2f kg", totalMass / 1000)
        }

        return String(format: "%.0f g", totalMass)
    }

    private var formattedVolume: String {
        if totalVolume >= 1_000 {
            return String(format: "%.1f L", totalVolume / 1_000)
        }

        return String(format: "%.0f ml", totalVolume)
    }

    private func summaryItem(
        icon: String,
        title: String,
        value: String
    ) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color(red: 0.95, green: 0.78, blue: 0.49))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .tracking(0.7)
                    .foregroundStyle(parchmentLight.opacity(0.68))
                Text(value)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(parchmentLight)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .padding(.horizontal, 10)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    // MARK: - Mani

    private var handsSection: some View {
        VStack(spacing: 14) {
            sectionTitle("08", "OGGETTI IN MANO")

            if let twoHandedObject {
                twoHandedHandCard(twoHandedObject)
            } else {
                HStack(spacing: 10) {
                    handCard(
                        title: "MANO SINISTRA",
                        object: leftObject,
                        icon: "hand.point.left.fill",
                        hand: .left
                    )

                    handCard(
                        title: "MANO DESTRA",
                        object: rightObject,
                        icon: "hand.point.right.fill",
                        hand: .right
                    )
                }
            }

            ForEach(heldObjects) { weapon in
                if InventoryStorageSlots.magazine(for: weapon) != nil {
                    wornStorageSlots(for: weapon)
                }
            }

            Text("Tocca un oggetto per aprirne le azioni.")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(fadedInk)
        }
        .sheetStyle()
    }

    private func twoHandedHandCard(_ object: WorldObject) -> some View {
        Button {
            selectedObject = object
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "hand.point.left.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(gold)

                frontierIcon(for: object, size: 52)

                VStack(alignment: .leading, spacing: 5) {
                    Text("ENTRAMBE LE MANI")
                        .font(.system(size: 9, weight: .black, design: .serif))
                        .tracking(1)
                        .foregroundStyle(fadedInk)
                    Text(object.name)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(darkInk)
                    Text("Oggetto a due mani · \(object.category.rawValue.uppercased())")
                        .font(.system(size: 9, weight: .semibold, design: .serif))
                        .foregroundStyle(fadedInk)
                    Text("TOCCA PER INTERAGIRE")
                        .font(.system(size: 7, weight: .bold, design: .serif))
                        .tracking(0.5)
                        .foregroundStyle(gold)
                }

                Spacer(minLength: 4)

                Image(systemName: "hand.point.right.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(gold)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 112)
            .background(parchmentLight, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .stroke(gold.opacity(0.35), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        }
        .buttonStyle(.plain)
        .draggable(object.id.uuidString)
        .dropDestination(for: String.self) { items, _ in
            guard let id = items.first.flatMap(UUID.init(uuidString:)),
                let dragged = inventoryObjects.first(where: { $0.id == id })
            else { return false }
            onMoveToHand(dragged, .right)
            refreshInventory()
            return true
        }
        .accessibilityLabel("\(object.name), equipaggiato con entrambe le mani")
    }

    private func handCard(
        title: String,
        object: WorldObject?,
        icon: String,
        hand: WorldObjectHand
    ) -> some View {
        Button {
            selectedObject = object
        } label: {
            VStack(spacing: 9) {
                Image(systemName: icon)
                    .font(.system(size: 25))
                    .foregroundStyle(gold)

                Text(title)
                    .font(.system(size: 8, weight: .bold, design: .serif))
                    .tracking(0.7)
                    .foregroundStyle(fadedInk)
                    .multilineTextAlignment(.center)

                Rectangle()
                    .fill(gold.opacity(0.45))
                    .frame(height: 1)

                if let object {
                    Text(object.name)
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .foregroundStyle(darkInk)
                        .multilineTextAlignment(.center)

                    Text(object.category.rawValue.uppercased())
                        .font(.system(size: 8, weight: .semibold, design: .serif))
                        .foregroundStyle(fadedInk)

                    if object.physicalProperties.requiredHands >= 2 {
                        Text("RICHIEDE ENTRAMBE LE MANI")
                            .font(.system(size: 8, weight: .black, design: .serif))
                            .foregroundStyle(object.isHeld ? Color(red: 0.48, green: 0.20, blue: 0.12) : gold)
                            .multilineTextAlignment(.center)
                    }

                    if let mass = object.physicalProperties.massInGrams {
                        Text(String(format: "%.0f g", mass))
                            .font(.system(size: 9, design: .serif))
                            .foregroundStyle(fadedInk)
                    }

                    Text("TOCCA PER INTERAGIRE")
                        .font(.system(size: 7, weight: .bold, design: .serif))
                        .tracking(0.5)
                        .foregroundStyle(gold)
                } else {
                    Text("MANO LIBERA")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .foregroundStyle(fadedInk)

                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 17))
                        .foregroundStyle(gold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 145)
            .padding(11)
            .background(parchmentLight, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(darkInk.opacity(0.07), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(object == nil)
        .draggable(object?.id.uuidString ?? "")
        .dropDestination(for: String.self) { items, _ in
            guard let id = items.first.flatMap(UUID.init(uuidString:)),
                let dragged = inventoryObjects.first(where: { $0.id == id })
            else { return false }
            onMoveToHand(dragged, hand)
            refreshInventory()
            return true
        }
    }

    // MARK: - Dettagli dell'oggetto

    private func objectDetailSheet(for object: WorldObject) -> some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 10) {
                        frontierIcon(for: object, size: 78)
                            .frame(width: 78, height: 70)

                        Text(object.name.uppercased())
                            .font(.system(size: 20, weight: .black, design: .serif))
                            .foregroundStyle(darkInk)
                            .multilineTextAlignment(.center)

                        Text(object.category.rawValue.uppercased())
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(1.5)
                            .foregroundStyle(fadedInk)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(parchmentLight.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    VStack(alignment: .leading, spacing: 12) {
                        detailRow(
                            "Unità",
                            value: "Oggetto singolo"
                        )

                        detailRow(
                            "Massa",
                            value: object.physicalProperties.massInGrams.map {
                                String(format: "%.0f g", $0)
                            } ?? "Non specificata"
                        )

                        detailRow(
                            "Condizione",
                            value: String(format: "%.0f%%", object.condition)
                        )

                        detailRow(
                            "Posizione",
                            value: objectLocationDescription(object)
                        )

                        if let description = object.customProperties["description"] {
                            Rectangle()
                                .fill(gold.opacity(0.4))
                                .frame(height: 1)

                            Text("DESCRIZIONE")
                                .font(.system(size: 10, weight: .bold, design: .serif))
                                .tracking(1)
                                .foregroundStyle(fadedInk)

                            Text(description)
                                .font(.system(size: 14, design: .serif))
                                .foregroundStyle(darkInk)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(parchmentLight.opacity(0.55))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    if object.category == .container || !InventoryStorageSlots.slots(for: object).isEmpty {
                        let contents = inventoryObjects.filter {
                            $0.location.kind == .insideContainer && $0.location.parentObjectID == object.id
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            Label("CONTENUTO INTERNO", systemImage: "shippingbox.fill")
                                .font(.system(size: 10, weight: .black, design: .serif))
                                .tracking(0.8)
                                .foregroundStyle(darkInk)

                            if contents.isEmpty {
                                Text("Il contenitore è vuoto.")
                                    .font(.system(size: 12, design: .serif))
                                    .foregroundStyle(fadedInk)
                            } else {
                                ForEach(contents) { content in
                                    HStack(spacing: 8) {
                                        Button {
                                            selectedObject = content
                                        } label: {
                                            HStack(spacing: 8) {
                                                Image(
                                                    systemName: WorldObjectCatalog.entry(for: content)?.systemSymbolName
                                                        ?? "shippingbox"
                                                )
                                                .foregroundStyle(gold)
                                                Text(content.name)
                                                    .font(.system(size: 12, weight: .semibold, design: .serif))
                                                    .foregroundStyle(darkInk)
                                            }
                                        }
                                        .buttonStyle(.plain)

                                        Spacer()

                                        Button("RIPRENDI") {
                                            selectedObject = nil
                                            onRetrieveFromContainer(content)
                                            refreshInventory()
                                        }
                                        .font(.system(size: 9, weight: .bold, design: .serif))
                                        .foregroundStyle(parchmentLight)
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 7)
                                        .background(darkInk)
                                        .clipShape(RoundedRectangle(cornerRadius: 4))
                                    }
                                    .padding(9)
                                    .background(parchmentLight.opacity(0.65), in: RoundedRectangle(cornerRadius: 6))
                                }
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(parchmentLight.opacity(0.55))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    VStack(spacing: 10) {
                        actionButton(
                            title: "ESAMINA OGGETTO",
                            icon: "eye",
                            color: darkInk
                        ) {
                            actionMessage =
                                object.customProperties["description"]
                                ?? "Non sono disponibili ulteriori informazioni su questo oggetto."
                        }

                        if clothingBodySlot(for: object) != nil,
                            object.location.kind == .onBody
                        {
                            Label("GIÀ EQUIPAGGIATO", systemImage: "checkmark.circle.fill")
                                .font(.system(size: 11, weight: .bold, design: .serif))
                                .foregroundStyle(Color(red: 0.35, green: 0.48, blue: 0.28))
                                .frame(maxWidth: .infinity, alignment: .leading)

                            ForEach(removalDestinations(for: object)) { destination in
                                actionButton(
                                    title: "TOGLI E RIPONI · \(destination.name.uppercased())",
                                    icon: "shippingbox",
                                    color: darkInk
                                ) {
                                    selectedObject = nil
                                    onRemoveClothing(object, destination)
                                    refreshInventory()
                                }
                            }
                        }

                        if object.location.kind != .onBody,
                            let bodySlot = clothingBodySlot(for: object)
                        {
                            actionButton(
                                title: "EQUIPAGGIA",
                                icon: "tshirt.fill",
                                color: darkInk
                            ) {
                                selectedObject = nil
                                onMoveToBodySlot(object, bodySlot)
                                refreshInventory()
                            }
                        }

                        if object.category == .weapon,
                            object.location.kind == .onBody,
                            object.location.bodyPosition == "shoulderSling"
                        {
                            if object.physicalProperties.requiredHands < 2 || campService?.areBothHandsFree == true {
                                actionButton(
                                    title: object.physicalProperties.requiredHands >= 2
                                        ? "IMPUGNA CON ENTRAMBE LE MANI" : "EQUIPAGGIA IN MANO",
                                    icon: "hand.raised.fill",
                                    color: darkInk
                                ) {
                                    selectedObject = nil
                                    onDrawWeapon(object)
                                    refreshInventory()
                                }
                            } else {
                                Label(
                                    "Libera entrambe le mani prima di equipaggiare questo oggetto.",
                                    systemImage: "hand.raised.slash"
                                )
                                .font(.system(size: 12, weight: .semibold, design: .serif))
                                .foregroundStyle(fadedInk)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        if object.category == .weapon,
                            object.location.kind == .held
                        {
                            actionButton(
                                title: "RIPONI SULLA CINGHIA",
                                icon: "figure.arms.open",
                                color: darkInk
                            ) {
                                selectedObject = nil
                                onMoveToBodySlot(object, "shoulderSling")
                                refreshInventory()
                            }
                        }

                        if object.category == .food,
                            let calories = object.customProperties["calories"],
                            (Double(calories) ?? 0) > 0
                        {
                            actionButton(
                                title: "MANGIA",
                                icon: "fork.knife",
                                color: Color(red: 0.35, green: 0.48, blue: 0.28)
                            ) {
                                selectedObject = nil
                                onEat(object)
                                refreshInventory()
                            }
                        }

                        if let water = object.customProperties["waterMilliliters"],
                            (Double(water) ?? 0) > 0,
                            object.location.kind == .insideContainer,
                            object.location.parentObjectID == campService?.equippedWaterskin?.id
                        {
                            actionButton(
                                title: "BEVI",
                                icon: "drop.fill",
                                color: Color(red: 0.20, green: 0.40, blue: 0.62)
                            ) {
                                selectedObject = nil
                                onDrink(object)
                                refreshInventory()
                            }
                        }

                        if object.location.kind == .insideContainer {
                            if object.category == .weapon {
                                let shoulderIsAvailable = !inventoryObjects.contains { other in
                                    other.id != object.id && !other.isDestroyed && other.location.kind == .onBody
                                        && other.location.bodyPosition == "shoulderSling"
                                }
                                if shoulderIsAvailable {
                                    actionButton(
                                        title: "PORTA SULLA CINGHIA",
                                        icon: "figure.arms.open",
                                        color: darkInk
                                    ) {
                                        selectedObject = nil
                                        onMoveToBodySlot(object, "shoulderSling")
                                        refreshInventory()
                                    }
                                }
                            }

                            let hasRequiredHands =
                                object.physicalProperties.requiredHands >= 2
                                ? campService?.areBothHandsFree == true
                                : campService?.hasFreeHand == true

                            if hasRequiredHands {
                                actionButton(
                                    title: object.physicalProperties.requiredHands >= 2
                                        ? "RECUPERA CON ENTRAMBE LE MANI" : "PORTA IN MANO",
                                    icon: "hand.raised.fill",
                                    color: darkInk
                                ) {
                                    selectedObject = nil
                                    onRetrieveFromContainer(object)
                                    refreshInventory()
                                }
                            } else {
                                Label(
                                    object.physicalProperties.requiredHands >= 2
                                        ? "Libera entrambe le mani per recuperare questo oggetto."
                                        : "Libera una mano per recuperare questo oggetto.",
                                    systemImage: "hand.raised.slash"
                                )
                                .font(.system(size: 12, weight: .semibold, design: .serif))
                                .foregroundStyle(fadedInk)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }

                        if object.category != .furniture,
                            object.location.kind != .onBody,
                            !storageContainers.isEmpty
                        {
                            Text("SISTEMA NEI CONTENITORI")
                                .font(.system(size: 9, weight: .black, design: .serif))
                                .tracking(1.1)
                                .foregroundStyle(fadedInk)

                            ForEach(storageContainers.filter { InventoryStorageSlots.canStore(object, in: $0) }) {
                                container in
                                ForEach(
                                    storageCompartments(for: container).filter {
                                        InventoryStorageSlots.canStore(object, in: container, compartment: $0)
                                    }, id: \.self
                                ) { compartment in
                                    if object.id != container.id
                                        && (object.location.parentObjectID != container.id
                                            || InventoryStorageSlots.compartment(of: object, in: container)
                                                != compartment)
                                    {
                                        actionButton(
                                            title: storageActionTitle(
                                                for: container,
                                                compartment: compartment
                                            ),
                                            icon: "shippingbox",
                                            color: Color(red: 0.30, green: 0.25, blue: 0.18)
                                        ) {
                                            selectedObject = nil
                                            onStoreInContainer(object, container, compartment)
                                            refreshInventory()
                                        }
                                    }
                                }
                            }
                        }

                        if canDepositInSupplies,
                            object.customProperties["campArea"] == CampObjectArea.supplies.rawValue
                        {
                            actionButton(
                                title: "RIPONI NELLE PROVVISTE",
                                icon: "shippingbox",
                                color: Color(red: 0.35, green: 0.25, blue: 0.14)
                            ) {
                                selectedObject = nil
                                onRequestSuppliesDeposit(object)
                                refreshInventory()
                            }
                        }

                        if object.isHeld {
                            actionButton(
                                title: "LASCIA A TERRA",
                                icon: "hand.raised",
                                color: Color(red: 0.48, green: 0.20, blue: 0.12)
                            ) {
                                dropObject(object)
                            }
                        }

                    }
                }
                .padding(18)
            }
            .background(parchment.ignoresSafeArea())
            .navigationTitle("OGGETTO")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Chiudi") {
                        selectedObject = nil
                    }
                    .foregroundStyle(darkInk)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func detailRow(
        _ title: String,
        value: String
    ) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(fadedInk)

            Spacer()

            Text(value)
                .foregroundStyle(darkInk)
                .multilineTextAlignment(.trailing)
        }
        .font(.system(size: 12, design: .serif))
    }

    private func storageCompartments(for container: WorldObject) -> [String] {
        InventoryStorageSlots.slots(for: container).map(\.id)
    }

    private func clothingBodySlot(for object: WorldObject) -> String? {
        InventoryStorageSlots.bodySlot(for: object)
    }

    private func storageActionTitle(
        for container: WorldObject,
        compartment: String
    ) -> String {
        "\(container.name.uppercased()) · \(InventoryStorageSlots.title(for: compartment, in: container).uppercased())"
    }

    private func objectLocationDescription(_ object: WorldObject) -> String {
        switch object.location.kind {
        case .held:
            return handDescription(object.location.hand)
        case .onBody:
            return object.location.bodyPosition.map { "Indossato: \($0)" } ?? "Indossato"
        case .insideContainer:
            guard let containerID = object.location.parentObjectID,
                let container = campService?.object(withID: containerID)
            else {
                return "Nel contenitore"
            }

            let compartment =
                object.customProperties["storageCompartment"]
                .map { " · \(InventoryStorageSlots.title(for: $0, in: container))" } ?? ""
            return "\(container.name)\(compartment)"
        case .attachedToSupport:
            return "Agganciato"
        case .onGround:
            return "A terra"
        case .installed:
            return "Installato"
        }
    }

    private func handDescription(_ hand: WorldObjectHand?) -> String {
        switch hand {
        case .left:
            return "Mano sinistra"
        case .right:
            return "Mano destra"
        case nil:
            return "Non specificata"
        }
    }

    @ViewBuilder
    private func frontierIcon(for object: WorldObject, size: CGFloat) -> some View {
        if let kind = frontierIconKind(for: object) {
            FrontierInventoryIcon(kind: kind, size: size)
        } else {
            let symbol =
                WorldObjectCatalog.entry(for: object)?.systemSymbolName
                ?? iconForCategory(object.category)

            Image(systemName: symbol)
                .font(.system(size: size * 0.72, weight: .semibold))
                .foregroundStyle(gold)
                .frame(width: size, height: size)
                .background(darkInk.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: size * 0.14))
                .overlay {
                    RoundedRectangle(cornerRadius: size * 0.14)
                        .stroke(gold.opacity(0.45), lineWidth: 1)
                }
                .accessibilityLabel(object.name)
        }
    }

    private func frontierIconKind(for object: WorldObject) -> FrontierInventoryIconKind? {
        guard let iconKey = WorldObjectCatalog.entry(for: object)?.iconKey else {
            return nil
        }

        switch iconKey {
        case "rifle":
            return .rifle
        case "axe", "hatchet":
            return .axe
        case "backpack":
            return .backpack
        case "saddlebag":
            return .saddlebag
        case "holster":
            return .holster
        case "oats":
            return .oats
        case "canteen", "waterskin":
            return .canteen
        case "raw_venison", "smoked_meat":
            return .rawMeat
        case "cooked_venison", "cooked_meat", "cooked_hunted_meat":
            return .cookedMeat
        case "dry_branch", "firewood", "kindling":
            return .wood
        default:
            return nil
        }
    }

    private func iconForCategory(_ category: WorldObjectCategory) -> String {
        switch category {
        case .clothing:
            return "tshirt"
        case .weapon:
            return "scope"
        case .ammunition:
            return "circle.grid.2x2"
        case .container:
            return "shippingbox"
        case .tool:
            return "wrench.and.screwdriver"
        case .food:
            return "carrot"
        case .drink:
            return "waterbottle"
        case .accessory:
            return "watch"
        case .furniture:
            return "chair"
        case .material:
            return "tree"
        case .other:
            return "cube"
        }
    }

    private func actionButton(
        title: String,
        icon: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon)

                Text(title)
                    .tracking(0.8)

                Spacer()

                Image(systemName: "chevron.right")
            }
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(parchmentLight)
            .padding(.horizontal, 15)
            .frame(maxWidth: .infinity, minHeight: 49)
            .background(color, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Deposito

    private func dropObject(_ object: WorldObject) {
        // Chiudiamo il dettaglio dell'oggetto e chiediamo alla
        // schermata di gioco di avviare il posizionamento.
        //
        // Il deposito effettivo verrà eseguito soltanto dopo
        // che il giocatore avrà scelto un punto sulla scena.

        selectedObject = nil
        onRequestGroundPlacement(object)
    }

    // MARK: - Mappa del corpo e degli alloggiamenti

    private var bodyStorageSection: some View {
        let wornContainers = storageContainers.filter {
            $0.location.kind == .onBody && $0.customProperties["storageClass"] != "backpack"
        }

        return VStack(spacing: 14) {
            sectionTitle("07", "TASCHE E ALLOGGIAMENTI")

            Text("Ogni indumento e accessorio mostra solo gli spazi che possiede.")
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(fadedInk)
                .multilineTextAlignment(.center)

            if wornContainers.isEmpty {
                Text("Nessun alloggiamento disponibile. Indossa un indumento o un accessorio con tasche.")
                    .font(.system(size: 12, design: .serif))
                    .foregroundStyle(fadedInk)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(12)
            } else {
                ForEach(wornContainers) { container in
                    VStack(alignment: .leading, spacing: 8) {
                        Label(
                            container.name,
                            systemImage: bodyStorageIcon(for: container.customProperties["storageClass"] ?? "")
                        )
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .foregroundStyle(darkInk)

                        ForEach(InventoryStorageSlots.slots(for: container)) { slot in
                            let storedObject = storedObjects(in: container, compartment: slot.id).first
                            HStack(spacing: 10) {
                                Image(systemName: storedObject == nil ? "plus.circle" : "checkmark.circle.fill")
                                    .foregroundStyle(storedObject == nil ? fadedInk : gold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(slot.title)
                                        .font(.system(size: 11, weight: .semibold, design: .serif))
                                        .foregroundStyle(darkInk)
                                    Text(storedObject?.name ?? "Vuoto · trascina qui un oggetto")
                                        .font(.system(size: 10, design: .serif))
                                        .foregroundStyle(fadedInk)
                                }
                                Spacer()
                                if storedObject != nil {
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(gold)
                                }
                            }
                            .padding(10)
                            .background(parchmentLight.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedObject = storedObject
                            }
                            .dropDestination(for: String.self) { itemIDs, _ in
                                guard let itemID = itemIDs.first,
                                    let objectID = UUID(uuidString: itemID),
                                    let object = inventoryObjects.first(where: { $0.id == objectID })
                                else {
                                    return false
                                }
                                onStoreInContainer(object, container, slot.id)
                                refreshInventory()
                                return true
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(parchmentLight.opacity(0.35))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .sheetStyle()
    }

    private func bodyStorageSlot(_ slot: String) -> some View {
        let object = objectForBodySlot(slot)

        return Button {
            selectedObject = object
        } label: {
            HStack(spacing: 10) {
                Image(systemName: bodyStorageIcon(for: slot))
                    .font(.system(size: 20))
                    .foregroundStyle(gold)
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 3) {
                    Text(bodyStorageTitle(for: slot))
                        .font(.system(size: 9, weight: .bold, design: .serif))
                        .tracking(0.7)
                        .foregroundStyle(fadedInk)

                    Text(object?.name ?? "SLOT LIBERO")
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .foregroundStyle(object == nil ? fadedInk : darkInk)
                        .lineLimit(1)

                    Text(object == nil ? "DISPONIBILE" : "TOCCA PER GESTIRE")
                        .font(.system(size: 7, weight: .bold, design: .serif))
                        .tracking(0.4)
                        .foregroundStyle(object == nil ? fadedInk : gold)
                }

                Spacer()

                Image(systemName: object == nil ? "plus.circle" : "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(gold)
            }
            .padding(10)
            .frame(minHeight: 72)
            .background(parchmentLight.opacity(0.7))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(gold.opacity(0.45), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .dropDestination(for: String.self) { itemIDs, _ in
            guard let itemID = itemIDs.first,
                let objectID = UUID(uuidString: itemID),
                let object = inventoryObjects.first(where: { $0.id == objectID })
            else {
                return false
            }

            onMoveToBodySlot(object, slot)
            refreshInventory()
            return true
        }
    }

    private func objectForBodySlot(_ slot: String) -> WorldObject? {
        if let container = storageContainers.first(where: {
            $0.customProperties["storageClass"] == slot
                && ($0.location.kind == .onBody
                    || (slot == "holster"
                        && $0.location.parentObjectID
                            == wornObjects.first(where: {
                                $0.customProperties["storageClass"] == "belt"
                            })?.id))
        }) {
            return inventoryObjects.first { object in
                object.location.kind == .insideContainer && object.location.parentObjectID == container.id
            }
        }

        if slot == "leftFoot" || slot == "rightFoot",
            let boots = wornObjects.first(where: {
                WorldObjectCatalog.entry(for: $0)?.id == .boots
            })
        {
            return boots
        }

        return wornObjects.first { wornObject in
            wornObject.location.bodyPosition == slot || wornObject.customProperties["storageClass"] == slot
        }
    }

    private func bodyStorageTitle(for slot: String) -> String {
        switch slot {
        case "neck":
            return "COLLO"
        case "torso":
            return "TORSO / ZAINO"
        case "shoulderSling":
            return "CINGHIA SPALLA"
        case "waist":
            return "CINTURONE"
        case "holster":
            return "FONDINA"
        case "shirtPocket":
            return "TASCHE CAMICIA"
        case "coatPocket":
            return "TASCHE CAPPOTTO"
        case "jeansPocket":
            return "TASCHE JEANS"
        case "bootStorage":
            return "STIVALE"
        default:
            return slot.uppercased()
        }
    }

    private func bodyStorageIcon(for slot: String) -> String {
        switch slot {
        case "neck":
            return "scarf"
        case "torso":
            return "tshirt"
        case "shoulderSling":
            return "figure.walk"
        case "waist", "holster", "belt":
            return "rectangle.and.hand.point.up.left"
        case "shirtPocket", "coatPocket", "jeansPocket":
            return "rectangle.grid.1x2"
        case "bootStorage":
            return "shoeprints.fill"
        default:
            return "circle.dashed"
        }
    }

    // MARK: - Equipaggiamento

    private var equipmentSection: some View {
        inventoryObjectsSection(
            number: "09",
            title: "EQUIPAGGIAMENTO INDOSSATO",
            icon: "tshirt.fill",
            description: "Abiti, cintura, armi, accessori e altri oggetti indossati sul corpo.",
            objects: wornObjects,
            emptyMessage: "NESSUN OGGETTO INDOSSATO"
        )
    }

    // MARK: - Zaino

    @ViewBuilder
    private var backpackSection: some View {
        if let backpack = storageContainers.first(where: {
            $0.customProperties["storageClass"] == "backpack"
        }) {
            Button {
                selectedContainer = backpack
            } label: {
                VStack(spacing: 12) {
                    sectionTitle("10", "ZAINO")

                    Image(systemName: "backpack.fill")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(gold)

                    Text("Tocca lo zaino per vedere e riordinare tutto il contenuto.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(fadedInk)
                        .multilineTextAlignment(.center)

                    Text("\(storedObjects(in: backpack, compartment: "unico").count) OGGETTI · SPAZIO CONDIVISO")
                        .font(.system(size: 9, weight: .bold, design: .serif))
                        .tracking(0.7)
                        .foregroundStyle(darkInk)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(gold.opacity(0.18))
                        .clipShape(Capsule())
                    HStack(spacing: 7) {
                        Text("APRI ORGANIZZATORE")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .tracking(0.5)
                        Image(systemName: "arrow.up.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .foregroundStyle(darkInk)
                    .padding(.top, 2)
                }
                .padding(14)
                .frame(maxWidth: .infinity)
                .background(parchmentLight, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(darkInk.opacity(0.08), lineWidth: 1)
                }
                .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .dropDestination(for: String.self) { itemIDs, _ in
                guard let itemID = itemIDs.first,
                    let objectID = UUID(uuidString: itemID),
                    let object = inventoryObjects.first(where: { $0.id == objectID })
                else {
                    return false
                }

                pendingStorageObject = object
                return true
            }
            .sheetStyle()

            if backpackObjects.isEmpty {
                Label("Lo zaino è vuoto", systemImage: "tray")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(fadedInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(13)
                    .background(parchmentLight.opacity(0.6), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            } else {
                VStack(spacing: 8) {
                    ForEach(backpackObjects) { object in
                        inventoryObjectRow(object)
                    }
                }
            }

            if let pendingStorageObject {
                pendingStorageChoice(
                    object: pendingStorageObject,
                    container: backpack
                )
            }
        } else {
            inventoryObjectsSection(
                number: "10",
                title: "ZAINO",
                icon: "backpack.fill",
                description: "Lo zaino non è ancora equipaggiato.",
                objects: [],
                emptyMessage: "ZAINO NON DISPONIBILE"
            )
        }
    }

    private func storedObjects(
        in container: WorldObject,
        compartment: String
    ) -> [WorldObject] {
        inventoryObjects.filter {
            $0.location.kind == .insideContainer && $0.location.parentObjectID == container.id
                && InventoryStorageSlots.compartment(of: $0, in: container) == compartment
        }
    }

    private func pendingStorageChoice(
        object: WorldObject,
        container: WorldObject
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("OGGETTO PRONTO DA RIPORRE")
                .font(.system(size: 9, weight: .bold, design: .serif))
                .tracking(0.7)
                .foregroundStyle(fadedInk)

            Text(object.name)
                .font(.system(size: 13, weight: .bold, design: .serif))
                .foregroundStyle(darkInk)

            Text("Seleziona il contenitore in cui riporre l'oggetto.")
                .font(.system(size: 10, design: .serif))
                .foregroundStyle(fadedInk)

            ForEach(
                InventoryStorageSlots.slots(for: container)
                    .map(\.id)
                    .filter { InventoryStorageSlots.canStore(object, in: container, compartment: $0) },
                id: \.self
            ) { compartment in
                Button {
                    onStoreInContainer(object, container, compartment)
                    pendingStorageObject = nil
                    refreshInventory()
                } label: {
                    HStack {
                        Text("RIPONI NEL CONTENITORE")
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .foregroundStyle(parchmentLight)
                    .padding(11)
                    .frame(maxWidth: .infinity)
                    .background(darkInk)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(parchmentLight, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(darkInk.opacity(0.08), lineWidth: 1)
        }
    }

    // MARK: - Scomparti e destinazioni di deposito

    private func containerDetailSheet(for container: WorldObject) -> some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Text("ORGANIZZA IL CONTENUTO")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(1)
                        .foregroundStyle(fadedInk)

                    if let pendingStorageObject {
                        Text("Scegli dove riporre: \(pendingStorageObject.name)")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .foregroundStyle(darkInk)
                            .multilineTextAlignment(.center)
                    } else {
                        Text("Esamina gli oggetti contenuti oppure riprendili da qui.")
                            .font(.system(size: 10, design: .serif))
                            .foregroundStyle(fadedInk)
                            .multilineTextAlignment(.center)
                    }

                    ForEach(
                        storageCompartments(for: container).filter { compartment in
                            pendingStorageObject.map {
                                InventoryStorageSlots.canStore($0, in: container, compartment: compartment)
                            } ?? true
                        }, id: \.self
                    ) { compartment in
                        compartmentDropZone(
                            container: container,
                            compartment: compartment
                        )
                    }
                }
                .padding(18)
            }
            .background(parchment.ignoresSafeArea())
            .navigationTitle(container.name.uppercased())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Chiudi") {
                        selectedContainer = nil
                    }
                    .foregroundStyle(darkInk)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func compartmentDropZone(
        container: WorldObject,
        compartment: String
    ) -> some View {
        let objects = storedObjects(in: container, compartment: compartment)

        return VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(compartment == "unico" ? "SPAZIO UNICO" : InventoryStorageSlots.title(for: compartment, in: container).uppercased())
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .tracking(0.7)
                    .foregroundStyle(darkInk)

                Spacer()

                Text("\(objects.count) OGGETTI")
                    .font(.system(size: 8, weight: .bold, design: .serif))
                    .foregroundStyle(fadedInk)
            }

            if let pendingStorageObject,
                InventoryStorageSlots.canStore(
                    pendingStorageObject,
                    in: container,
                    compartment: compartment
                )
            {
                Button {
                    onStoreInContainer(
                        pendingStorageObject,
                        container,
                        compartment
                    )
                    self.pendingStorageObject = nil
                    refreshInventory()
                } label: {
                    HStack {
                        Image(systemName: "tray.and.arrow.down.fill")
                        Text("RIPONI \(pendingStorageObject.name.uppercased()) QUI")
                    }
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .foregroundStyle(parchmentLight)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(darkInk)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }

            if objects.isEmpty {
                Text("TRASCINA QUI UN OGGETTO")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(0.7)
                    .foregroundStyle(gold)
                    .frame(maxWidth: .infinity, minHeight: 55)
            } else {
                ForEach(objects) { object in
                    storedObjectRow(object)
                }
            }
        }
        .padding(12)
        .background(parchmentLight, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(darkInk.opacity(0.07), lineWidth: 1)
        }
        .dropDestination(for: String.self) { itemIDs, _ in
            guard let itemID = itemIDs.first,
                let objectID = UUID(uuidString: itemID),
                let object = inventoryObjects.first(where: { $0.id == objectID }),
                InventoryStorageSlots.canStore(object, in: container, compartment: compartment)
            else {
                return false
            }

            onStoreInContainer(object, container, compartment)
            refreshInventory()
            return true
        }
    }

    // MARK: - Altri oggetti

    private var carriedObjectsSection: some View {
        inventoryObjectsSection(
            number: "12",
            title: "ALTRI POSSEDIMENTI",
            icon: "shippingbox.fill",
            description: "Materiali, strumenti, provviste e oggetti personali non assegnati a un contenitore.",
            objects: otherInventoryObjects,
            emptyMessage: "NESSUN ALTRO POSSEDIMENTO"
        )
    }

    // MARK: - Sezione riutilizzabile

    private func inventoryObjectsSection(
        number: String,
        title: String,
        icon: String,
        description: String,
        objects: [WorldObject],
        emptyMessage: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(darkInk)
                    .frame(width: 40, height: 40)
                    .background(gold.opacity(0.20), in: RoundedRectangle(cornerRadius: 13, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(title.capitalized)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(darkInk)
                    Text(description)
                        .font(.system(size: 10, design: .rounded))
                        .foregroundStyle(fadedInk)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                Text("\(objects.count)")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(darkInk)
                    .frame(minWidth: 30, minHeight: 30)
                    .background(.white.opacity(0.62), in: Circle())
            }

            if objects.isEmpty {
                Label(emptyMessage.capitalized, systemImage: "tray")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(fadedInk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(.white.opacity(0.42), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else {
                VStack(spacing: 8) {
                    ForEach(objects) { object in
                        inventoryObjectRow(object)
                        if object.location.kind == .onBody,
                            !InventoryStorageSlots.slots(for: object).isEmpty
                        {
                            wornStorageSlots(for: object)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(parchmentLight.opacity(0.58), in: RoundedRectangle(cornerRadius: 19, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 19, style: .continuous)
                .stroke(darkInk.opacity(0.07), lineWidth: 1)
        }
    }

    private func wornStorageSlots(for container: WorldObject) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            ForEach(InventoryStorageSlots.slots(for: container)) { slot in
                let key = "\(container.id.uuidString):\(slot.id)"
                let isExpanded = expandedWornSlots.contains(key)
                let contents = storedObjects(in: container, compartment: slot.id)

                VStack(alignment: .leading, spacing: 7) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            if isExpanded {
                                expandedWornSlots.remove(key)
                            } else {
                                expandedWornSlots.insert(key)
                            }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                                .font(.system(size: 9, weight: .bold))
                            Text(slot.title.uppercased())
                                .font(.system(size: 9, weight: .black, design: .serif))
                                .tracking(0.7)
                            Spacer()
                            Text(
                                contents.map(\.name).joined(separator: ", ").isEmpty
                                    ? "VUOTO"
                                    : contents.map(\.name).joined(separator: ", ")
                            )
                            .font(.system(size: 9, weight: .medium, design: .serif))
                            .lineLimit(1)
                        }
                        .foregroundStyle(darkInk)
                        .padding(.horizontal, 10)
                        .frame(minHeight: 34)
                        .background(gold.opacity(0.14), in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if isExpanded {
                        if contents.isEmpty {
                            Text("Trascina un oggetto compatibile qui.")
                                .font(.system(size: 10, design: .serif))
                                .foregroundStyle(fadedInk)
                                .frame(maxWidth: .infinity, minHeight: 42, alignment: .center)
                        } else {
                            ForEach(contents) { object in
                                storedObjectRow(object)
                            }
                        }
                    }
                }
                .padding(8)
                .background(parchmentLight.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                .dropDestination(for: String.self) { itemIDs, _ in
                    guard let id = itemIDs.first.flatMap(UUID.init(uuidString:)),
                        let object = inventoryObjects.first(where: { $0.id == id }),
                        InventoryStorageSlots.canStore(object, in: container, compartment: slot.id)
                    else {
                        return false
                    }
                    onStoreInContainer(object, container, slot.id)
                    refreshInventory()
                    return true
                }
            }
        }
        .padding(.leading, 14)
    }

    private func storedObjectRow(_ object: WorldObject) -> some View {
        HStack(spacing: 9) {
            NavigationLink {
                storedContainerItemDetail(object)
            } label: {
                HStack(spacing: 9) {
                    frontierIcon(for: object, size: 34)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(object.name)
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(darkInk)
                        Text("Apri i dettagli dell'oggetto")
                            .font(.system(size: 9, design: .rounded))
                            .foregroundStyle(fadedInk)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(clothingBodySlot(for: object) == nil ? "RIPRENDI" : "EQUIPAGGIA") {
                if let slot = clothingBodySlot(for: object) {
                    onMoveToBodySlot(object, slot)
                } else {
                    onRetrieveFromContainer(object)
                }
                refreshInventory()
            }
            .font(.system(size: 9, weight: .bold, design: .serif))
            .foregroundStyle(parchmentLight)
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .background(darkInk)
            .clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .padding(9)
        .background(.white.opacity(0.58), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .draggable(object.id.uuidString)
        .accessibilityLabel("\(object.name), contenuto nel contenitore. Trascina su una mano per impugnarlo.")
    }

    private func storedContainerItemDetail(_ object: WorldObject) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    frontierIcon(for: object, size: 54)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(object.name.uppercased())
                            .font(.system(size: 17, weight: .black, design: .serif))
                            .foregroundStyle(darkInk)
                        Text(object.category.rawValue.uppercased())
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(fadedInk)
                    }
                }

                Text(
                    object.customProperties["description"]
                        ?? "Non sono disponibili altre informazioni su questo oggetto."
                )
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(darkInk)
                .fixedSize(horizontal: false, vertical: true)

                if object.category == .container || !InventoryStorageSlots.slots(for: object).isEmpty {
                    let contents = inventoryObjects.filter {
                        $0.location.kind == .insideContainer && $0.location.parentObjectID == object.id
                    }
                    Text("CONTENUTO INTERNO")
                        .font(.system(size: 10, weight: .black, design: .serif))
                        .tracking(0.8)
                        .foregroundStyle(darkInk)
                    if contents.isEmpty {
                        Text("Il contenitore è vuoto.")
                            .font(.system(size: 12, design: .serif))
                            .foregroundStyle(fadedInk)
                    } else {
                        ForEach(contents) { content in
                            HStack(spacing: 8) {
                                Image(
                                    systemName: WorldObjectCatalog.entry(for: content)?.systemSymbolName
                                        ?? "shippingbox"
                                )
                                .foregroundStyle(gold)
                                Text(content.name)
                                    .font(.system(size: 12, weight: .semibold, design: .serif))
                                    .foregroundStyle(darkInk)
                                Spacer()
                                Button("RIPRENDI") {
                                    onRetrieveFromContainer(content)
                                    refreshInventory()
                                }
                                .font(.system(size: 9, weight: .bold, design: .serif))
                                .foregroundStyle(parchmentLight)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 7)
                                .background(darkInk)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                            .padding(9)
                            .background(parchmentLight.opacity(0.65), in: RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }

                if object.location.kind == .insideContainer {
                    Button("RIPRENDI \(object.name.uppercased())") {
                        onRetrieveFromContainer(object)
                        refreshInventory()
                    }
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .foregroundStyle(parchmentLight)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(darkInk)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(parchment.ignoresSafeArea())
        .navigationTitle(object.name.uppercased())
        .navigationBarTitleDisplayMode(.inline)
    }

    private func inventoryObjectRow(_ object: WorldObject) -> some View {
        Button {
            selectedObject = object
        } label: {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(gold.opacity(0.16))
                        .frame(width: 48, height: 48)
                    frontierIcon(for: object, size: 38)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(object.name)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(darkInk)
                        .lineLimit(1)

                    Text("\(object.category.rawValue.capitalized) · \(objectLocationDescription(object))")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .foregroundStyle(fadedInk)
                        .lineLimit(1)
                }

                Spacer(minLength: 3)

                Image(systemName: "hand.draw")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(gold)
                    .frame(width: 31, height: 31)
                    .background(gold.opacity(0.12), in: Circle())

                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(fadedInk.opacity(0.7))
            }
            .padding(9)
            .frame(minHeight: 66)
            .background(.white.opacity(0.58), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(darkInk.opacity(0.055), lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .draggable(object.id.uuidString)
        .accessibilityLabel(
            "\(object.name), \(objectLocationDescription(object)). Tocca per i dettagli o trascina per riporlo.")
    }

    private func inventorySection(
        number: String,
        title: String,
        icon: String,
        description: String,
        status: String
    ) -> some View {
        VStack(spacing: 13) {
            sectionTitle(number, title)

            Image(systemName: icon)
                .font(.system(size: 29, weight: .light))
                .foregroundStyle(gold)
                .frame(width: 65, height: 65)
                .background(parchmentLight.opacity(0.7))
                .clipShape(Circle())
                .overlay {
                    Circle().stroke(gold.opacity(0.5), lineWidth: 1)
                }

            Text(description)
                .font(.system(size: 11, design: .serif))
                .foregroundStyle(fadedInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(status)
                .font(.system(size: 8, weight: .bold, design: .serif))
                .tracking(1)
                .foregroundStyle(fadedInk)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(gold.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 4))
        }
        .sheetStyle()
    }

    // MARK: - Aggiornamento

    private var refreshButton: some View {
        Button {
            refreshInventory()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.clockwise")

                Text("AGGIORNA INVENTARIO")
                    .tracking(1)
            }
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(parchmentLight)
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.vertical, 2)
            .background(darkInk, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .stroke(gold.opacity(0.48), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private func refreshInventory() {
        heldObjects = campService?.heldObjects() ?? []

        inventoryObjects = campService?.inventoryObjects() ?? []
    }

    // MARK: - Componenti grafici

    private func sectionTitle(
        _ number: String,
        _ title: String
    ) -> some View {
        HStack(spacing: 9) {
            Capsule()
                .fill(gold)
                .frame(width: 4, height: 20)

            Text(title.capitalized)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(darkInk)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text(number)
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .foregroundStyle(fadedInk.opacity(0.65))
        }
        .frame(minHeight: 24)
    }
}

private extension View {
    func sheetStyle() -> some View {
        modifier(CharacterInventoryCardStyle())
    }
}

enum FrontierInventoryIconKind {
    case rifle
    case axe
    case backpack
    case saddlebag
    case holster
    case oats
    case canteen
    case rawMeat
    case cookedMeat
    case wood
    case circleHotspot
    case squareHotspot

    var gridPosition: (column: Int, row: Int) {
        switch self {
        case .rifle: return (0, 0)
        case .axe: return (1, 0)
        case .backpack: return (2, 0)
        case .saddlebag: return (3, 0)
        case .holster: return (0, 1)
        case .oats: return (1, 1)
        case .canteen: return (2, 1)
        case .rawMeat: return (3, 1)
        case .cookedMeat: return (0, 2)
        case .wood: return (1, 2)
        case .circleHotspot: return (2, 2)
        case .squareHotspot: return (3, 2)
        }
    }
}

struct FrontierInventoryIcon: View {
    let kind: FrontierInventoryIconKind
    let size: CGFloat

    var body: some View {
        let tileHeight = size * 0.889
        let position = kind.gridPosition

        ZStack {
            RoundedRectangle(cornerRadius: size * 0.14)
                .fill(Color(red: 0.20, green: 0.13, blue: 0.08).opacity(0.18))

            Image("FrontierInventoryIcons")
                .resizable()
                .frame(width: size * 4, height: tileHeight * 3)
                .offset(
                    x: -CGFloat(position.column) * size,
                    y: -CGFloat(position.row) * tileHeight
                )
                .frame(width: size, height: tileHeight, alignment: .topLeading)
                .clipped()
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.14))
        .overlay {
            RoundedRectangle(cornerRadius: size * 0.14)
                .stroke(Color(red: 0.66, green: 0.45, blue: 0.21).opacity(0.55), lineWidth: 1)
        }
        .accessibilityHidden(true)
    }
}

private struct CharacterInventoryCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(15)
            .frame(maxWidth: .infinity)
            .background(
                Color(red: 0.95, green: 0.90, blue: 0.79), in: RoundedRectangle(cornerRadius: 19, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 19, style: .continuous)
                    .stroke(Color(red: 0.32, green: 0.23, blue: 0.15).opacity(0.09), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.09), radius: 11, y: 4)
    }
}
