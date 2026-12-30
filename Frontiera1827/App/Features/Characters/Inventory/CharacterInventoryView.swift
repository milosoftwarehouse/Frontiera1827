import SwiftUI

/// Permette di ispezionare e spostare gli oggetti tra mani, equipaggiamento e contenitori.
struct CharacterInventoryView: View {
    let campService: CampWorldInteractionService?
    let canDepositInSupplies: Bool
    let character: PlayerCharacter
    var onBatchTransfer: (String) -> Void
    @State private var expanded: Set<UUID> = []
    @State private var amount = 1
    var includesTentChest = false
    var onRequestGroundPlacement: ((WorldObject) -> Void)? = { _ in }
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
    @State private var actionMessage: String?
    private var openingMessengerStorySeen: Bool { character.hasMessengerLetter }
    @State private var searchText = ""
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

    var opensChest = false
    var onTakeFromChest: ((WorldObject) -> Void)?
    @State private var showingChest = false
    @State private var chest: WorldObject?
    @State private var chestItems: [WorldObject] = []
    @State private var selectedID: UUID?
    @State private var showsDeed = false
    @State private var showsMessengerLetter = false
    @State private var showsStage = false

    private func storageKind(_ object: WorldObject) -> String {
        object.customProperties["storageClass"] ?? object.customProperties["containerType"] ?? ""
    }

    private func heading(_ title: String, symbol: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: symbol).foregroundStyle(gold)
            Text(title).font(.system(.subheadline, design: .serif).bold()).tracking(1.6)
            Rectangle().fill(gold.opacity(0.55)).frame(minWidth: 12, maxWidth: .infinity, maxHeight: 1)
            Image(systemName: "diamond.fill").font(.system(size: 7)).foregroundStyle(gold).accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .foregroundStyle(Color(red: 1, green: 0.94, blue: 0.8))
        .background(InventoryFinish.leather, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 6).inset(by: 3).stroke(gold.opacity(0.5)))
        .padding(.top, 5)
        .accessibilityAddTraits(.isHeader)
    }

    private func handSpace(_ title: String, item: WorldObject?) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title).font(.system(.caption, design: .serif).bold()).tracking(1.2).foregroundStyle(fadedInk)
            Text(item?.name ?? "Libera").font(.system(.body, design: .serif))
        }
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .padding(10)
        .background(InventoryFinish.paper, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(fadedInk.opacity(0.35),
            style: StrokeStyle(lineWidth: 1, dash: item == nil ? [5, 4] : [])))
    }

    @ViewBuilder
    private func orderedInventory(_ children: [UUID: [WorldObject]]) -> some View {
        let equipment = wornObjects
        let belt = equipment.filter { storageKind($0) == "belt" }
        let satchel = equipment.filter { storageKind($0) == "satchel" }
        let backpack = equipment.filter { storageKind($0) == "backpack" }
        let dedicated = Set((belt + satchel + backpack).map(\.id))
        let clothes = equipment.filter { $0.category == .clothing && !dedicated.contains($0.id) }
        let other = equipment.filter { $0.category != .clothing && !dedicated.contains($0.id) }

        heading("MANI", symbol: "hand.raised.fill")
        HStack(alignment: .top, spacing: 10) {
            handSpace("SINISTRA", item: leftObject)
            handSpace("DESTRA", item: rightObject)
        }
        rows(heldObjects, children: children)

        heading("VESTITI", symbol: "tshirt.fill")
        if clothes.isEmpty { Text("Nessun vestito indossato.").font(.subheadline) }
        rows(clothes, children: children)

        if !belt.isEmpty {
            heading("CINTURONE", symbol: "rectangle.split.3x1")
            rows(belt, children: children)
        }
        if !satchel.isEmpty {
            heading("BISACCIA", symbol: "bag.fill")
            rows(satchel, children: children)
        }
        if !backpack.isEmpty {
            heading("ZAINO", symbol: "backpack.fill")
            rows(backpack, children: children)
        }
        if !other.isEmpty {
            heading("ALTRO EQUIPAGGIAMENTO", symbol: "figure.stand")
            rows(other, children: children)
        }
    }

    private func rows(_ objects: [WorldObject], children: [UUID: [WorldObject]]) -> some View {
        ForEach(InventoryStack.grouped(objects)) { stack in
            InventoryNode(inventory: self, stack: stack, children: children)
        }
    }

    // Ogni livello mostra solo i figli diretti, anche per fondina, pistola e cartucce.
    private struct InventoryNode: View {
        let inventory: CharacterInventoryView
        let stack: InventoryStack
        let children: [UUID: [WorldObject]]

        var body: some View {
            let item = stack.item
            let contents = children[item.id] ?? []
            if !contents.isEmpty || !InventoryStorageSlots.slots(for: item).isEmpty {
                inventory.containerPanel(item, contents: contents, children: children)
            } else {
                inventory.itemRow(stack)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            InventoryPortrait(character: character, mass: totalMass, volume: totalVolume,
                              left: leftObject?.name, right: rightObject?.name,
                              openStage: { showsStage = true }) {
                searchText = ""
                showingChest = false
            }
            if chest != nil {
                Picker("Inventario", selection: $showingChest) {
                    Text("Personaggio").tag(false)
                    Text("Baule").tag(true)
                }
                .pickerStyle(.segmented)
            }
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Cerca oggetto o posizione", text: $searchText)
                    .submitLabel(.search)
                if !searchText.isEmpty {
                    Button("Cancella", systemImage: "xmark.circle.fill") { searchText = "" }
                        .labelStyle(.iconOnly)
                }
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 46)
            .background(InventoryFinish.paper, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(InventoryFinish.edge))
            let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let children = Dictionary(grouping: inventoryObjects.filter { $0.location.parentObjectID != nil },
                                      by: { $0.location.parentObjectID ?? $0.id })
            LazyVStack(alignment: .leading, spacing: 10) {
                if !query.isEmpty {
                    let found = (showingChest ? chestItems : inventoryObjects).filter {
                        $0.name.localizedStandardContains(query)
                            || objectLocationDescription($0).localizedStandardContains(query)
                    }
                    heading("RISULTATI", symbol: "magnifyingglass")
                    if found.isEmpty { Text("Nessun risultato.") }
                    ForEach(InventoryStack.grouped(found)) { stack in itemRow(stack) }
                } else if showingChest {
                    heading("BAULE", symbol: "archivebox.fill")
                    if chestItems.isEmpty { Text("Il baule è vuoto.") }
                    ForEach(InventoryStack.grouped(chestItems)) { stack in itemRow(stack) }
                } else {
                    orderedInventory(children)
                }
            }
        }
        .foregroundStyle(darkInk)
        .tint(darkInk)
        .fontDesign(.serif)
        .fullScreenCover(isPresented: $showsDeed) {
            LandDeedReader(owner: "\(character.firstName) \(character.lastName)")
        }
        .fullScreenCover(isPresented: $showsMessengerLetter) {
            MessengerLetterReader(isFemaleCharacter: character.gender.localizedCaseInsensitiveContains("female")
                || character.gender.localizedCaseInsensitiveContains("donna"))
        }
        .fullScreenCover(isPresented: $showsStage) {
            CharacterStageView(character: character, objects: inventoryObjects)
        }
        .onAppear {
            refreshInventory()
            if opensChest && chest != nil { showingChest = true }
        }
        .onChange(of: openingMessengerStorySeen) {
            refreshInventory()
        }
        .onChange(of: showingChest) {
            selectedID = nil
            searchText = ""
        }
        .alert("Inventario", isPresented: Binding(
            get: { actionMessage != nil }, set: { if !$0 { actionMessage = nil } }
        )) {
            Button("Chiudi", role: .cancel) { actionMessage = nil }
        } message: { Text(actionMessage ?? "") }
    }

    private func containerPanel(
        _ container: WorldObject, contents: [WorldObject], children: [UUID: [WorldObject]]
    ) -> some View {
        let slots = InventoryStorageSlots.slots(for: container)
        let magazine = InventoryStorageSlots.magazine(for: container)
        let isBelt = storageKind(container) == "belt" && container.location.kind == .onBody
        let isOpen = isBelt != expanded.contains(container.id)
        return VStack(alignment: .leading, spacing: 10) {
            Button {
                if !expanded.insert(container.id).inserted { expanded.remove(container.id) }
                selectedID = nil
            } label: {
                HStack {
                    InventoryObjectIcon(object: container, size: 38)
                    VStack(alignment: .leading) {
                        Text(container.name).font(.system(.headline, design: .serif))
                        Text(objectLocationDescription(container)).font(.caption).foregroundStyle(fadedInk)
                    }
                    Spacer()
                    Text(magazine.map { "\(contents.count)/\($0.capacity)" } ?? "\(contents.count)")
                        .modifier(InventoryCountStyle())

                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.caption.bold()).foregroundStyle(fadedInk)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            InventoryCapacity(container: container, contents: contents)
            if let magazine, contents.count < magazine.capacity,
               let source = InventoryStack.grouped(inventoryObjects.filter {
                   $0.location.kind == .insideContainer && $0.location.parentObjectID != container.id
                       && WorldObjectCatalog.entry(for: $0)?.id == magazine.cartridge
                       && $0.location.parentObjectID.flatMap { campService?.object(withID: $0) }
                           .map { InventoryStorageSlots.magazine(for: $0) == nil } == true
               }).max(by: { $0.units.count < $1.units.count }) {
                let count = min(magazine.capacity - contents.count, source.units.count)
                Button("Carica \(count) colpi", systemImage: "plus.circle.fill") {
                    move(source, count: count, to: container, slot: "round_1")
                }
                .buttonStyle(InventoryActionStyle())
            }
            if isOpen {
                Divider()
                if !slots.isEmpty && magazine == nil {
                    ForEach(slots) { slot in
                        let items = contents.filter { InventoryStorageSlots.compartment(of: $0, in: container) == slot.id }
                        HStack {
                            Text(slot.title).font(.subheadline.bold())
                            Spacer()
                            if items.isEmpty { Text("Libero").font(.caption).foregroundStyle(fadedInk) }
                        }
                        .padding(.vertical, 6)
                        rows(items, children: children)
                    }
                } else {
                    if contents.isEmpty { Text("Vuoto").font(.subheadline) }
                    rows(contents, children: children)
                }
                DisclosureGroup("Gestisci " + container.name.lowercased()) {
                    actions(for: container).buttonStyle(InventoryActionStyle())
                }
                .font(.subheadline)
            }
        }
        .padding(10)
        .background(InventoryFinish.paper, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(InventoryFinish.edge))
    }

    private func move(_ stack: InventoryStack, count: Int, to container: WorldObject, slot: String) {
        guard let campService else { return }
        do {
            try campService.transferUnits(Array(stack.units.prefix(count)), to: container, slot: slot)
            selectedID = nil
            expanded.insert(container.id)
            refreshInventory()
            onBatchTransfer("\(count) × \(stack.item.name) → \(container.name)")
        } catch {
            actionMessage = error.localizedDescription
            refreshInventory()
        }
    }

    @ViewBuilder
    private func quantityActions(_ stack: InventoryStack) -> some View {
        let count = min(amount, stack.units.count)
        Stepper("Quantità   \(count) / \(stack.units.count)", value: $amount, in: 1...stack.units.count)
        HStack {
            Button("Uno") { amount = 1 }
            Button("Metà") { amount = max(1, stack.units.count / 2) }
            Button("Tutti") { amount = stack.units.count }
        }
        let targets = destinations(for: stack.item).filter { $0.container.id != stack.item.location.parentObjectID }
        let grouped = Dictionary(grouping: targets, by: { $0.container.id })
        ForEach(storageContainers.filter { grouped[$0.id] != nil }) { target in
            if let options = grouped[target.id], let first = options.first {
                if InventoryStorageSlots.magazine(for: target) != nil {
                    let rounds = min(count, options.count)
                    Button("Carica \(rounds) · \(target.name)") {
                        move(stack, count: rounds, to: target, slot: first.slot.id)
                    }
                } else if campService?.requiresEmptySlot(target) == false {
                    Button("Sposta \(count) · \(target.name)") {
                        move(stack, count: count, to: target, slot: first.slot.id)
                    }
                }
            }
        }
        if !showingChest, let chest, InventoryStorageSlots.canStore(stack.item, in: chest) {
            Button("Deposita \(count) nel baule") { move(stack, count: count, to: chest, slot: "unico") }
        }
        if count == 1 { Text("Azioni singole").font(.caption.bold()) }
    }

    private func itemRow(_ stack: InventoryStack) -> some View {
        let item = stack.item
        return VStack(alignment: .leading, spacing: 12) {
            Button {
                amount = 1
                selectedID = selectedID == item.id ? nil : item.id
            } label: {
                HStack {
                    InventoryObjectIcon(object: item, size: 42)
                    VStack(alignment: .leading) {
                        Text(item.name).font(.system(.headline, design: .serif))
                        Text(objectLocationDescription(item)).font(.caption).foregroundStyle(fadedInk)
                    }
                    Spacer()
                    if stack.units.count > 1 { Text("×\(stack.units.count)").modifier(InventoryCountStyle()) }
                    Image(systemName: selectedID == item.id ? "chevron.up" : "chevron.down")
                        .font(.caption.bold()).foregroundStyle(fadedInk)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if selectedID == item.id {
                Divider()
                if let description = item.customProperties["description"] { Text(description) }
                Text(String(format: "Condizione %.0f%%", item.condition))
                if let grams = item.physicalProperties.massInGrams {
                    Text(String(format: "Massa %.0f g", grams * Double(stack.units.count)))
                }
                if stack.units.count > 1 {
                    quantityActions(stack).buttonStyle(InventoryActionStyle())
                }
                if stack.units.count == 1 || amount == 1 {
                    actions(for: item).buttonStyle(InventoryActionStyle())
                }
            }
        }
        .sheetStyle()
    }

    @ViewBuilder
    private func actions(for item: WorldObject) -> some View {
        if WorldObjectCatalog.entry(for: item)?.id == .landDeed {
            Button("Leggi l’atto", systemImage: "doc.text") { showsDeed = true }
        }
        if WorldObjectCatalog.entry(for: item)?.id == .letter {
            Button("Leggi la lettera", systemImage: "envelope") { showsMessengerLetter = true }
        }
        let carried = !showingChest
        if !carried, let onTakeFromChest {
            Button("Recupera", systemImage: "backpack") {
                perform { onTakeFromChest(item) }
            }
        }
        if let slot = InventoryStorageSlots.equipmentDestination(for: item), item.location.kind != .onBody {
            Button("Equipaggia", systemImage: "figure.stand") {
                perform { onMoveToBodySlot(item, slot) }
            }
        }
        if item.isLooseWater {
            Text("Si può travasare solo in un otre o in una borraccia.").font(.caption)
        } else if item.physicalProperties.requiredHands >= 2 {
            if !item.isHeld {
                Button("Impugna con entrambe le mani") {
                    perform { onMoveToHand(item, .left) }
                }.disabled(leftObject != nil || rightObject != nil)
            }
        } else {
            HStack {
                Button("Mano sinistra") { perform { onMoveToHand(item, .left) } }
                    .disabled(leftObject != nil)
                Button("Mano destra") { perform { onMoveToHand(item, .right) } }
                    .disabled(rightObject != nil)
            }
        }
        let targets = destinations(for: item)
        if !targets.isEmpty {
            Menu("Riponi in…", systemImage: "tray.and.arrow.down") {
                ForEach(targets) { target in
                    Button(target.title) {
                        perform { onStoreInContainer(item, target.container, target.slot.id) }
                    }
                }
            }
        }
        if carried, let chest, InventoryStorageSlots.canStore(item, in: chest) {
            Button("Deposita nel baule", systemImage: "archivebox") {
                perform { onStoreInContainer(item, chest, "unico") }
            }
        }
        if carried {
            if item.category == .food, (Double(item.customProperties["calories"] ?? "") ?? 0) > 0 {
                Button("Mangia") { perform { onEat(item) } }
            }
            if item.location.kind == .insideContainer,
               item.location.parentObjectID == campService?.equippedWaterskin?.id,
               (Double(item.customProperties["waterMilliliters"] ?? "") ?? 0) > 0 {
                Button("Bevi") { perform { onDrink(item) } }
            }
            if !item.isLooseWater, canDepositInSupplies, item.customProperties["campArea"] == CampObjectArea.supplies.rawValue {
                Button("Riponi nelle provviste") { perform { onRequestSuppliesDeposit(item) } }
            }
            if !item.isLooseWater, item.isHeld, let onRequestGroundPlacement {
                Button("Lascia a terra") { perform { onRequestGroundPlacement(item) } }
            }
        }
    }

    private func destinations(for item: WorldObject) -> [InventoryDestination] {
        storageContainers.flatMap { container -> [InventoryDestination] in
            guard let campService else { return [] }
            return campService.availableInventorySlots(for: item, in: container).map {
                InventoryDestination(container: container, slot: $0)
            }
        }
    }

    private func perform(_ action: () -> Void) {
        action()
        selectedID = nil
        refreshInventory()
    }

    private func refreshInventory() {
        let objects = campService?.inventoryObjects() ?? []
        inventoryObjects = openingMessengerStorySeen
            ? objects
            : objects.filter { WorldObjectCatalog.entry(for: $0)?.id != .letter }
        heldObjects = inventoryObjects.filter(\.isHeld)
        chest = includesTentChest ? campService?.object(withCampObjectKey: "tent_chest") : nil
        chestItems = chest.flatMap { campService?.containerContents(of: $0.id) } ?? []
        if chest == nil { showingChest = false }
    }
    private func objectLocationDescription(_ object: WorldObject) -> String {
        switch object.location.kind {
        case .held:
            return object.physicalProperties.requiredHands >= 2 ? "Entrambe le mani" : handDescription(object.location.hand)
        case .onBody:
            switch object.location.bodyPosition {
            case "head": return "Testa"
            case "neck": return "Collo"
            case "torso": return "Torso"
            case "waist": return "Vita"
            case "shoulderSling": return "Spalla"
            case "leftFoot", "rightFoot": return "Piedi"
            case "leftHand", "rightHand": return "Mani"
            default: return "Indossato"
            }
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

}

struct InventoryObjectIcon: View {
    let object: WorldObject
    let size: CGFloat

    var body: some View {
        if let tile = WorldObjectCatalog.entry(for: object)?.id.profile.tile {
            let side = tile >= 125 ? 2 : 5
            Image("InventoryAtlas\(tile / 25)")
                .resizable()
                .frame(width: size * CGFloat(side), height: size * CGFloat(side))
                .offset(x: -CGFloat(tile % 25 % side) * size, y: -CGFloat(tile % 25 / side) * size)
                .frame(width: size, height: size, alignment: .topLeading)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(InventoryFinish.edge))
                .accessibilityHidden(true)
        } else {
            Image(systemName: iconForCategory(object.category)).frame(width: size, height: size)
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

}

private struct InventoryStack: Identifiable {
    let item: WorldObject
    var units: [WorldObject]
    var id: UUID { item.id }

    static func grouped(_ objects: [WorldObject]) -> [Self] {
        var groups: [Self] = []
        for object in objects {
            if object.location.kind == .insideContainer, object.quantity == 1,
               InventoryStorageSlots.slots(for: object).isEmpty,
               let index = groups.firstIndex(where: { group in
                   let other = group.item
                   return other.location == object.location && other.name == object.name
                       && other.category == object.category && other.condition == object.condition
                       && other.physicalProperties == object.physicalProperties
                       && other.customProperties.filter { $0.key != "storageCompartment" }
                           == object.customProperties.filter { $0.key != "storageCompartment" }
               }) {
                groups[index].units.append(object)
            } else {
                groups.append(Self(item: object, units: [object]))
            }
        }
        return groups
    }
}

private struct InventoryPortrait: View {
    let character: PlayerCharacter
    let mass: Double
    let volume: Double
    let left: String?
    let right: String?
    let openStage: () -> Void
    let showHands: () -> Void

    var body: some View {
        let gender = character.gender.lowercased()
        let female = gender.contains("female") || gender.contains("donna")
        HStack(spacing: 12) {
            Button(action: openStage) {
                Image(female ? "TentProtagonistFemale" : "TentProtagonistMale")
                    .resizable().scaledToFit()
                    .frame(maxWidth: 150, maxHeight: 255)
                    .shadow(color: .black.opacity(0.45), radius: 5, y: 4)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "rotate.3d")
                            .padding(8)
                            .background(InventoryFinish.leather, in: Circle())
                            .overlay(Circle().stroke(FrontierPalette.gold))
                    }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Apri il personaggio in 3D")
            VStack(alignment: .leading, spacing: 10) {
                Text("EQUIPAGGIAMENTO").font(.system(.caption2, design: .serif).bold()).tracking(1).foregroundStyle(FrontierPalette.gold)
                Text("\(character.firstName) \(character.lastName)")
                    .font(.system(.title2, design: .serif).bold())
                    .fixedSize(horizontal: false, vertical: true)
                Divider().overlay(FrontierPalette.gold)
                Text(String(format: "%.2f kg  ·  %.2f L", mass / 1000, volume / 1000))
                    .font(.subheadline.monospacedDigit())
                Button(action: showHands) {
                    VStack(alignment: .leading, spacing: 6) {
                        Label(left ?? "Sinistra libera", systemImage: "hand.raised")
                        Label(right ?? "Destra libera", systemImage: "hand.raised.fill")
                    }
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(9)
                    .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .foregroundStyle(Color(red: 1, green: 0.94, blue: 0.8))
        .background(InventoryFinish.leather, in: RoundedRectangle(cornerRadius: 20))

        .overlay(RoundedRectangle(cornerRadius: 16).inset(by: 5).stroke(FrontierPalette.gold.opacity(0.55)))
    }
}

private struct InventoryCapacity: View {
    let container: WorldObject
    let contents: [WorldObject]

    var body: some View {
        let slots = InventoryStorageSlots.slots(for: container)
        let used = contents.reduce(0.0) { $0 + ($1.physicalProperties.volumeInMilliliters ?? 0) * Double($1.quantity) }
        if InventoryStorageSlots.magazine(for: container) != nil || slots.count > 1 {
            HStack(spacing: 5) {
                ForEach(slots) { slot in
                    let full = contents.contains { InventoryStorageSlots.compartment(of: $0, in: container) == slot.id }
                    Capsule().fill(full ? InventoryFinish.bronze : InventoryFinish.bronze.opacity(0.18)).frame(height: 7)
                }
            }
        } else if let limit = Double(container.customProperties["capacityVolumeMilliliters"] ?? ""), limit > 0 {
            ProgressView(value: min(used, limit), total: limit).tint(InventoryFinish.bronze)
            Text(String(format: "%.2f / %.2f L", used / 1000, limit / 1000))
                .font(.caption.monospacedDigit()).foregroundStyle(InventoryFinish.bronze)
        }
    }
}

private struct InventoryDestination: Identifiable {
    let container: WorldObject
    let slot: InventoryStorageSlot

    var id: String { "\(container.id)-\(slot.id)" }
    var title: String { "\(container.name) · \(slot.title)" }
}

private extension View {
    func sheetStyle() -> some View {
        modifier(CharacterInventoryCardStyle())
    }
}

private struct LandDeedReader: View {
    let owner: String
    @Environment(\.dismiss) private var dismiss

    private var inscription: String {
        """
        Nell’anno del Signore 1827

        Con la presente cedo a
        \(owner)
        la piena proprietà della radura oltre Redstone County, al margine del bosco, dal palo di confine fra i pini fino alla riva del torrente.

        In fede, di mia mano e col mio sigillo.
        Tuo padre
        """
    }

    var body: some View {
        VStack {
            HStack {
                Text("Atto di proprietà").font(.headline)
                Spacer()
                Button("Chiudi") { dismiss() }.buttonStyle(.bordered)
            }
            .padding(.horizontal)
            ScrollView {
                Image("LandDeed")
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        GeometryReader { proxy in
                            Text(inscription)
                                .font(.system(size: proxy.size.width * 0.041, design: .serif).italic())
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.55)
                                .foregroundStyle(Color(red: 0.19, green: 0.10, blue: 0.04))
                                .frame(width: proxy.size.width * 0.77, height: proxy.size.height * 0.44)
                                .position(x: proxy.size.width / 2, y: proxy.size.height * 0.405)
                        }
                    }
                    .accessibilityHidden(true)
                DisclosureGroup("Trascrizione") {
                    Text(inscription).font(.system(.body, design: .serif)).padding(.vertical)
                }
                .padding()
            }
            .frame(maxWidth: 620)
        }
        .foregroundStyle(.white)
        .tint(.white)
        .background(Color(red: 0.12, green: 0.08, blue: 0.05).ignoresSafeArea())
    }
}

private struct MessengerLetterReader: View {
    let isFemaleCharacter: Bool
    @Environment(\.dismiss) private var dismiss

    private var sender: String { isFemaleCharacter ? "Ector Douglas" : "Jessie Cooper" }
    private var artworkName: String { isFemaleCharacter ? "MessengerLetterFemale" : "MessengerLetterMale" }

    private var letterText: String {
        """
        Pine Ridge, 1827

        \(isFemaleCharacter ? "Cara amica" : "Caro amico"),

        ho affidato questa lettera a un uomo che parte stamattina da Pine Ridge. Gli ho chiesto di cercarti lungo la strada per la radura. Spero che ti trovi prima che tu riparta.

        Ricordi quell’estate in cui tornavamo a casa per la strada più lunga? Una sera mi chiedesti se conoscevo una scorciatoia. Ti dissi di no. La conoscevo benissimo.

        Vorrei rivederti. Vieni a Pine Ridge e fermati da me. C’è un posto per te vicino al fuoco. Mi racconterai della tua terra e io ti dirò da quanto tempo penso di scriverti.

        Con tutto il mio affetto,
        \(sender)
        """
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Lettera di \(sender)").font(.headline)
                Spacer()
                Button("Chiudi") { dismiss() }.buttonStyle(.bordered)
            }
            .padding(.horizontal)
            ScrollView {
                Image(artworkName)
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        GeometryReader { proxy in
                            Text(letterText)
                                .font(.system(size: proxy.size.width * 0.033, design: .serif).italic())
                                .lineSpacing(3)
                                .multilineTextAlignment(.leading)
                                .minimumScaleFactor(0.6)
                                .foregroundStyle(Color(red: 0.20, green: 0.13, blue: 0.07))
                                .frame(width: proxy.size.width * 0.76, height: proxy.size.height * 0.58, alignment: .topLeading)
                                .position(x: proxy.size.width * 0.50, y: proxy.size.height * 0.42)
                        }
                    }
                    .accessibilityHidden(true)
                    .padding(20)
                DisclosureGroup("Trascrizione") {
                    Text(letterText).font(.system(.body, design: .serif)).padding(.vertical)
                }
                .padding(.horizontal, 20)
            }
            .frame(maxWidth: 620)
        }
        .foregroundStyle(.white)
        .tint(.white)
        .background(Color(red: 0.12, green: 0.08, blue: 0.05).ignoresSafeArea())
    }
}

private enum InventoryFinish {
    static let bronze = Color(red: 0.41, green: 0.25, blue: 0.12)
    static let edge = Color(red: 0.48, green: 0.34, blue: 0.20).opacity(0.42)
    static let paper = LinearGradient(
        colors: [Color(red: 0.96, green: 0.90, blue: 0.77), Color(red: 0.91, green: 0.83, blue: 0.67)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let leather = LinearGradient(
        colors: [Color(red: 0.31, green: 0.20, blue: 0.11), Color(red: 0.14, green: 0.09, blue: 0.06)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

private struct InventoryCountStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.system(.subheadline, design: .serif).bold().monospacedDigit())
            .foregroundStyle(InventoryFinish.bronze)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(InventoryFinish.bronze.opacity(0.08), in: Capsule())
            .overlay(Capsule().stroke(InventoryFinish.edge))
    }
}

private struct InventoryActionStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .serif).bold())
            .multilineTextAlignment(.center)
            .foregroundStyle(Color(red: 1, green: 0.94, blue: 0.8))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .background(InventoryFinish.leather, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 7).inset(by: 3).stroke(FrontierPalette.gold.opacity(0.54)))
            .opacity(isEnabled ? (configuration.isPressed ? 0.78 : 1) : 0.46)
    }
}

private struct CharacterInventoryCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(InventoryFinish.paper, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(InventoryFinish.edge))
            .shadow(color: .black.opacity(0.07), radius: 3, y: 2)
    }
}
