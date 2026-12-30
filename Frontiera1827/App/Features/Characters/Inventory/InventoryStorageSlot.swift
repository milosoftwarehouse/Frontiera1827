import Foundation

struct InventoryStorageSlot: Identifiable, Hashable {
    let id: String
    let title: String
}

/// Definisce gli alloggiamenti e le regole di compatibilità per ciascun contenitore.
enum InventoryStorageSlots {
    static func magazine(for object: WorldObject) -> (cartridge: WorldObjectCatalogID, capacity: Int)? {
        guard object.category == .weapon else { return nil }
        switch WorldObjectCatalog.entry(for: object)?.id {
        case .pistol: return (.pistolCartridge, 6)
        case .rifle: return (.rifleCartridge, 5)
        default: return nil
        }
    }

    static func equipmentDestination(for object: WorldObject) -> String? {
        if let slot = bodySlot(for: object) { return slot }
        switch WorldObjectCatalog.entry(for: object)?.id {
        case .rifle, .musket, .shotgun: return "shoulderSling"
        case .pistol, .revolver: return "holster"
        case .holster, .knife, .huntingKnife, .waterskin, .canteen, .woodenCanteen, .lantern: return "belt"
        default: return nil
        }
    }

    static func bodySlot(for object: WorldObject) -> String? {
        switch object.customProperties["campObjectKey"] {
        case "starter_backpack", "starter_satchel": return "torso"
        default: break
        }
        switch WorldObjectCatalog.entry(for: object)?.id {
        case .scarf: return "neck"
        case .shirt, .coat, .rainCape, .underwear, .backpack, .satchel: return "torso"
        case .belt, .jeans: return "waist"
        case .boots: return "leftFoot"
        case .hat: return "head"
        case .gloves: return "leftHand"
        default: return nil
        }
    }

    static func compartment(of item: WorldObject, in container: WorldObject) -> String? {
        let slots = slots(for: container)
        if isDocument(item), slots.contains(where: { $0.id == "documents" }) { return "documents" }
        if let saved = item.customProperties["storageCompartment"],
            slots.contains(where: { $0.id == saved })
        {
            return saved
        }
        if isDocument(item), slots.contains(where: { $0.id == "documents" }) { return "documents" }
        return slots.first { canStore(item, in: container, compartment: $0.id) }?.id ?? slots.first?.id
    }

    private static func isDocument(_ item: WorldObject) -> Bool {
        switch WorldObjectCatalog.entry(for: item)?.id {
        case .letter, .landDeed, .map: return true
        default: return false
        }
    }

    private static let pocketSizedCatalogIDs: Set<WorldObjectCatalogID> = [
        .rifleCartridge, .pistolCartridge, .revolverCartridge, .shotgunShell,
        .leadBall, .leadShot, .percussionCaps,
        .landDeed, .woodenHorse, .letter, .map, .pocketWatch, .sewingKit, .replacementFlint,
        .coin, .key, .bandage, .medicine, .tobacco,
        .medicinalHerbs, .matches, .compass, .driedFruit, .salt, .sugar
    ]

    static func canStore(_ item: WorldObject, in container: WorldObject) -> Bool {
        let storageClass =
            container.customProperties["storageClass"] ?? container.customProperties["containerType"] ?? ""
        let volume = item.physicalProperties.volumeInMilliliters ?? 0
        let mass = item.physicalProperties.massInGrams ?? 0
        let catalogID = WorldObjectCatalog.entry(for: item)?.id

        guard item.id != container.id, !item.isDestroyed, !container.isDestroyed else { return false }
        if let limit = Double(container.customProperties["capacityMassGrams"] ?? ""), mass > limit { return false }
        if let limit = Double(container.customProperties["capacityVolumeMilliliters"] ?? ""), volume > limit { return false }
        if item.isLooseWater || container.isWaterVessel {
            let amount = Double(item.customProperties["waterMilliliters"] ?? "") ?? volume
            return item.isLooseWater && container.isWaterVessel && amount > 0 && amount <= 1000
        }
        if let magazine = magazine(for: container) {
            return catalogID == magazine.cartridge && item.quantity == 1
        }
        if let cartridge = container.customProperties["cartridgeType"] {
            return catalogID?.rawValue == cartridge
        }

        switch storageClass {
        case "horseSaddle":
            return catalogID == .tent
        case "ammunitionBox", "ammunitionPouch":
            return item.category == .ammunition
        case "tentChest":
            let category = WorldObjectCatalog.entry(for: item)?.category
            return item.category != .furniture && item.category != .food && item.category != .drink
                && category != .food && category != .drink
        case "backpack", "saddlebag", "satchel":
            switch catalogID {
            case .rifle, .musket, .shotgun, .shovel, .fishingRod, .ramrod, .saddle, .horse,
                 .chest, .woodenBarrel, .woodenCrate, .campfire, .tent: return false
            case .backpack, .satchel, .saddlebag: return false
            case .woodLog, .axe, .saw: return storageClass != "satchel"
            default: return item.category != .furniture
            }
        case "holster":
            return (catalogID == .pistol || catalogID == .revolver) && volume <= 1_500 && mass <= 2_000
        case "belt":
            return
                (catalogID == .holster || catalogID == .knife || catalogID == .huntingKnife || catalogID == .waterskin
                || catalogID == .canteen || catalogID == .woodenCanteen || catalogID == .lantern) && volume <= 1_500 && mass <= 2_000
        case "shirtPocket", "coatPocket", "jeansPocket":
            let pocketVolumeLimit = storageClass == "jeansPocket" ? 500.0 : 600.0
            return catalogID.map(pocketSizedCatalogIDs.contains) == true && volume <= pocketVolumeLimit && mass <= 1_000
        case "bootStorage":
            if catalogID == .knife || catalogID == .huntingKnife {
                return volume <= 1_000 && mass <= 1_500
            }
            return catalogID.map(pocketSizedCatalogIDs.contains) == true && volume <= 350 && mass <= 500
        default:
            guard container.category == .container,
                item.category != .container,
                item.category != .furniture
            else {
                return false
            }
            return true
        }
    }

    static func canStore(
        _ item: WorldObject,
        in container: WorldObject,
        compartment: String
    ) -> Bool {
        guard canStore(item, in: container) else { return false }
        if (container.customProperties["storageClass"] ?? container.customProperties["containerType"]) == "satchel" {
            return compartment == "documents" ? isDocument(item) : compartment == "unico" && !isDocument(item)
        }
        if let magazine = magazine(for: container) {
            return (1...magazine.capacity).contains { compartment == "round_\($0)" }
        }
        guard (container.customProperties["storageClass"] ?? container.customProperties["containerType"]) == "belt"
        else {
            return true
        }

        let catalogID = WorldObjectCatalog.entry(for: item)?.id
        switch compartment {
        case "fondina_sx", "fondina_dx":
            return catalogID == .holster
        case "fodero_coltello":
            return catalogID == .knife || catalogID == .huntingKnife
        case "gancio":
            return catalogID == .waterskin || catalogID == .canteen || catalogID == .woodenCanteen || catalogID == .lantern
        default:
            return false
        }
    }

    static func slots(for object: WorldObject) -> [InventoryStorageSlot] {
        if let magazine = magazine(for: object) {
            return (1...magazine.capacity).map {
                InventoryStorageSlot(id: "round_\($0)", title: "Colpo \($0) di \(magazine.capacity)")
            }
        }
        switch object.customProperties["storageClass"] ?? object.customProperties["containerType"] {
        case "tentChest":
            return [InventoryStorageSlot(id: "unico", title: "Baule della tenda")]
        case "backpack":
            return [InventoryStorageSlot(id: "unico", title: "Zaino")]
        case "saddlebag": return [InventoryStorageSlot(id: "unico", title: object.name)]
        case "waterskin": return [InventoryStorageSlot(id: "unico", title: "Acqua · 1 litro")]
        case "satchel":
            return [
                InventoryStorageSlot(id: "unico", title: "Bisaccia personale"),
                InventoryStorageSlot(id: "documents", title: "Lettere e Documenti")
            ]
        case "horseSaddle":
            return [InventoryStorageSlot(id: "tenda", title: "Tenda")]
        case "ammunitionBox":
            return [InventoryStorageSlot(id: "munizioni", title: "Munizioni")]
        case "shirtPocket":
            return [InventoryStorageSlot(id: "taschino", title: "Taschino frontale")]
        case "coatPocket":
            return [
                InventoryStorageSlot(id: "tasca_laterale_sinistra", title: "Tasca laterale sinistra"),
                InventoryStorageSlot(id: "tasca_laterale_destra", title: "Tasca laterale destra"),
                InventoryStorageSlot(id: "tasca_interna", title: "Tasca interna")
            ]
        case "jeansPocket":
            return [
                InventoryStorageSlot(id: "tasca_laterale_sinistra", title: "Tasca laterale sinistra"),
                InventoryStorageSlot(id: "tasca_laterale_destra", title: "Tasca laterale destra"),
                InventoryStorageSlot(id: "tasca_posteriore_sinistra", title: "Tasca posteriore sinistra"),
                InventoryStorageSlot(id: "tasca_posteriore_destra", title: "Tasca posteriore destra")
            ]
        case "holster":
            return [InventoryStorageSlot(id: "pistola", title: "Alloggiamento pistola")]
        case "belt":
            return [
                InventoryStorageSlot(id: "fondina_sx", title: "Fondina SX"),
                InventoryStorageSlot(id: "fondina_dx", title: "Fondina DX"),
                InventoryStorageSlot(id: "fodero_coltello", title: "Fodero Coltello"),
                InventoryStorageSlot(id: "gancio", title: "Gancio")
            ]
        case "bootStorage":
            return [InventoryStorageSlot(id: "stivale", title: "Alloggiamento nello stivale")]
        default:
            if object.category == .container {
                return [InventoryStorageSlot(id: "unico", title: "Spazio unico")]
            }
            return []
        }
    }

    static func title(for id: String, in object: WorldObject) -> String {
        slots(for: object).first { $0.id == id }?.title ?? id.capitalized
    }
}
