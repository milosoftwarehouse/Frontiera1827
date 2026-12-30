import Foundation

enum WorldObjectCategory: String, Codable, CaseIterable {
    case clothing
    case weapon
    case ammunition
    case container
    case tool
    case food
    case drink
    case accessory
    case furniture
    case material
    case other
}

enum WorldObjectLocationKind: String, Codable {
    case onBody
    case held
    case insideContainer
    case attachedToSupport
    case onGround
    case installed
}

enum WorldObjectHand: String, Codable {
    case left
    case right
}

struct WorldPosition: Codable, Equatable {
    var x: Double
    var y: Double
    var z: Double
    var regionID: String?
}

struct WorldObjectDimensions: Codable, Equatable {
    var width: Double
    var height: Double
    var depth: Double
}

struct WorldObjectPhysicalProperties: Codable, Equatable {
    var massInGrams: Double?
    var volumeInMilliliters: Double?
    var dimensions: WorldObjectDimensions?
    var requiredHands: Int
    var isWaterproof: Bool?
    var isFragile: Bool?

    init(
        massInGrams: Double? = nil,
        volumeInMilliliters: Double? = nil,
        dimensions: WorldObjectDimensions? = nil,
        requiredHands: Int = 0,
        isWaterproof: Bool? = nil,
        isFragile: Bool? = nil
    ) {
        self.massInGrams = massInGrams
        self.volumeInMilliliters = volumeInMilliliters
        self.dimensions = dimensions
        self.requiredHands = min(max(requiredHands, 0), 2)
        self.isWaterproof = isWaterproof
        self.isFragile = isFragile
    }
}

struct WorldObjectLocation: Codable, Equatable {
    var kind: WorldObjectLocationKind
    var bodyPosition: String?
    var hand: WorldObjectHand?
    var parentObjectID: UUID?
    var supportPosition: String?
    var worldPosition: WorldPosition?

    static func onBody(_ position: String) -> Self {
        Self(kind: .onBody, bodyPosition: position)
    }

    static func held(in hand: WorldObjectHand) -> Self {
        Self(kind: .held, hand: hand)
    }

    static func inside(_ containerID: UUID) -> Self {
        Self(kind: .insideContainer, parentObjectID: containerID)
    }

    static func attached(
        to supportID: UUID,
        at position: String
    ) -> Self {
        Self(
            kind: .attachedToSupport,
            parentObjectID: supportID,
            supportPosition: position
        )
    }

    static func onGround(at position: WorldPosition) -> Self {
        Self(kind: .onGround, worldPosition: position)
    }

    static func installed(on objectID: UUID) -> Self {
        Self(kind: .installed, parentObjectID: objectID)
    }
}

/// Rappresenta gli oggetti del mondo con posizione, proprietà fisiche e dati di gioco.
struct WorldObject: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var category: WorldObjectCategory
    var quantity: Int
    var physicalProperties: WorldObjectPhysicalProperties
    var location: WorldObjectLocation
    var condition: Double
    var isDestroyed: Bool
    var createdAt: Date
    var customProperties: [String: String]

    init(
        id: UUID = UUID(),
        name: String,
        category: WorldObjectCategory,
        quantity: Int = 1,
        physicalProperties: WorldObjectPhysicalProperties = .init(),
        location: WorldObjectLocation,
        condition: Double = 100,
        isDestroyed: Bool = false,
        createdAt: Date = Date(),
        customProperties: [String: String] = [:]
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = max(1, quantity)
        self.physicalProperties = physicalProperties
        self.location = location
        self.condition = min(max(condition, 0), 100)
        self.isDestroyed = isDestroyed
        self.createdAt = createdAt
        self.customProperties = customProperties
        if let entry = WorldObjectCatalog.entry(for: self) {
            let profile = entry.id.profile
            if physicalProperties.massInGrams == nil { self.physicalProperties.massInGrams = profile.grams }
            if physicalProperties.volumeInMilliliters == nil { self.physicalProperties.volumeInMilliliters = profile.volume }
            if physicalProperties.requiredHands == 0 { self.physicalProperties.requiredHands = profile.hands }
            if let storage = entry.id.storage, customProperties["storageClass"] == nil,
                customProperties["containerType"] == nil {
                self.customProperties["storageClass"] = storage.kind
                self.customProperties["capacityMassGrams"] = customProperties["capacityMassGrams"] ?? String(storage.grams)
                self.customProperties["capacityVolumeMilliliters"] = customProperties["capacityVolumeMilliliters"] ?? String(storage.volume)
            }
        }
    }

    var isOnGround: Bool {
        location.kind == .onGround
    }

    var isHeld: Bool {
        location.kind == .held
    }

    var isStored: Bool {
        location.kind == .insideContainer
    }
}

enum WorldObjectCatalogID: String, Codable, CaseIterable {
    // Abbigliamento
    case scarf
    case shirt
    case coat
    case jeans
    case boots
    case belt
    case holster
    case hat
    case gloves
    case underwear
    case rainCape
    case woolBlanket
    case waistcoat
    case suspenders
    case woolStockings

    // Armi e munizioni
    case rifle
    case musket
    case revolver
    case pistol
    case shotgun
    case rifleCartridge
    case pistolCartridge
    case shotgunShell
    case revolverCartridge
    case gunpowder
    case leadBall
    case leadShot
    case percussionCaps
    case powderHorn
    case ramrod
    case replacementFlint
    case bulletMold
    case patchCloth
    case leatherCartridgeBox
    case knife
    case huntingKnife

    // Contenitori e attrezzatura
    case backpack
    case saddlebag
    case satchel
    case bedroll
    case ammunitionPouch
    case ammunitionBox
    case waterskin
    case canteen
    case cookingPot
    case fryingPan
    case rope
    case lantern
    case compass
    case spyglass
    case woodenCanteen
    case haversack
    case tinderbox
    case tinCup
    case candle
    case pocketWatch
    case sewingKit
    case soap
    case spoon

    // Cibo e bevande
    case oats
    case rawVenison
    case cookedVenison
    case smokedMeat
    case beans
    case driedFruit
    case bread
    case coffee
    case tea
    case salt
    case sugar
    case cleanWater
    case whiskey
    case hardtack
    case cornmeal
    case saltPork

    // Utensili e materiali
    case axe
    case hatchet
    case shovel
    case hammer
    case saw
    case fishingRod
    case matches
    case dryBranch
    case woodLog
    case choppedFirewood
    case dryLeaves
    case firewood
    case kindling
    case leather
    case cloth
    case twine
    case ironScrap
    case nails
    case medicinalHerbs
    case bandage
    case medicine
    case tobacco

    // Oggetti di scena e documenti
    case map
    case journal
    case letter
    case coin
    case key
    case horseBrush
    case horseshoe
    case saddle
    case bridle
    case tent
    case campfire
    case woodenCrate
    case woodenBarrel
    case landDeed
    case woodenHorse
    case rice
    case potatoes
    case driedApples
    case carrots
    case onions
    case pumpkin
    case lentils
    case meal
    case horse
    case chest
    case trout
    case roastedTrout
}

struct WorldObjectCatalogEntry: Identifiable, Codable, Equatable {
    let id: WorldObjectCatalogID
    let displayName: String
    let category: WorldObjectCategory
    let iconKey: String

    var systemSymbolName: String {
        switch iconKey {
        case "rifle", "shotgun": "scope"
        case "revolver", "pistol": "pistol"
        case "rifle_cartridge", "pistol_cartridge", "shotgun_shell", "revolver_cartridge", "gunpowder", "lead_ball",
            "lead_shot", "percussion_caps":
            "circle.grid.2x2.fill"
        case "powder_horn", "cartridge_box": "shippingbox.fill"
        case "ramrod", "bullet_mold": "wrench.and.screwdriver.fill"
        case "flint": "sparkle"
        case "patch_cloth": "square.grid.3x3.fill"
        case "backpack": "backpack.fill"
        case "saddlebag", "satchel", "ammunition_pouch", "haversack": "bag.fill"
        case "ammunition_box": "shippingbox.fill"
        case "wooden_canteen": "waterbottle.fill"
        case "bedroll", "blanket": "bed.double.fill"
        case "canteen", "waterskin", "clean_water": "waterbottle.fill"
        case "tinderbox", "candle": "flame.fill"
        case "tin_cup": "cup.and.saucer.fill"
        case "pocket_watch": "clock.fill"
        case "sewing_kit": "scissors"
        case "soap": "bubbles.fill"
        case "spoon": "spoon.fill"
        case "waistcoat", "suspenders", "wool_stockings", "trousers": "tshirt.fill"
        case "cooking_pot": "cooktop.fill"
        case "frying_pan": "frying.pan.fill"
        case "rope", "twine": "point.3.connected.trianglepath.dotted"
        case "lantern": "lamp.table.fill"
        case "compass": "safari.fill"
        case "spyglass": "binoculars.fill"
        case "oats", "beans", "dried_fruit", "bread", "coffee", "tea", "salt", "sugar", "hardtack", "cornmeal",
            "salt_pork":
            "carrot.fill"
        case "raw_venison", "smoked_meat": "takeoutbag.and.cup.and.straw.fill"
        case "cooked_venison", "cooked_meat", "cooked_hunted_meat": "flame.fill"
        case "axe", "hatchet", "hammer": "hammer.fill"
        case "shovel": "shovel.fill"
        case "saw": "saw"
        case "fishing_rod": "fish.fill"
        case "matches": "flame"
        case "dry_branch", "dry_leaves": "leaf.fill"
        case "wood_log", "chopped_firewood", "firewood", "kindling": "tree.fill"
        case "leather": "rectangle.lefthalf.filled"
        case "cloth": "square.grid.3x3.fill"
        case "iron_scrap": "gearshape.fill"
        case "nails": "pin.fill"
        case "medicinal_herbs": "cross.case.fill"
        case "bandage": "cross.fill"
        case "medicine": "pills.fill"
        case "tobacco": "smoke.fill"
        case "map": "map.fill"
        case "journal", "letter": "book.closed.fill"
        case "coin": "dollarsign.circle.fill"
        case "key": "key.fill"
        case "horse_brush": "wind"
        case "horseshoe": "shoe.fill"
        case "saddle": "figure.equestrian"
        case "bridle": "point.topleft.down.to.point.bottomright.curvepath"
        case "tent": "tent.fill"
        case "campfire": "flame.fill"
        case "wooden_crate": "shippingbox.fill"
        case "wooden_barrel": "cylinder.fill"
        default:
            switch category {
            case .clothing: "tshirt.fill"
            case .weapon: "scope"
            case .ammunition: "circle.grid.2x2.fill"
            case .container: "shippingbox.fill"
            case .tool: "wrench.and.screwdriver.fill"
            case .food: "carrot.fill"
            case .drink: "waterbottle.fill"
            case .accessory: "sparkles"
            case .furniture: "chair.fill"
            case .material: "leaf.fill"
            case .other: "shippingbox.fill"
            }
        }
    }
}

enum WorldObjectCatalog {
    static let all: [WorldObjectCatalogEntry] = [
        entry(.landDeed, "Atto di proprietà", .other, "landDeed"),
        entry(.woodenHorse, "Cavallino di legno", .other, "woodenHorse"),
        entry(.rice, "Riso", .food, "rice"),
        entry(.potatoes, "Patate", .food, "potatoes"),
        entry(.driedApples, "Mele secche", .food, "driedApples"),
        entry(.carrots, "Carote", .food, "carrots"),
        entry(.onions, "Cipolle", .food, "onions"),
        entry(.pumpkin, "Zucca", .food, "pumpkin"),
        entry(.lentils, "Lenticchie", .food, "lentils"),
        entry(.meal, "Pasto da campo", .food, "meal"),
        entry(.horse, "Cavallo", .other, "horse"),
        entry(.trout, "Trota", .food, "trout"),
        entry(.roastedTrout, "Trota arrostita", .food, "roasted_trout"),
        entry(.chest, "Baule della tenda", .container, "chest"),
        entry(.scarf, "Fazzoletto da collo", .accessory, "scarf"),
        entry(.shirt, "Camicia di lino", .clothing, "shirt"),
        entry(.coat, "Cappotto di lana", .clothing, "coat"),
        entry(.jeans, "Pantaloni da lavoro in tela", .clothing, "trousers"),
        entry(.boots, "Stivali di cuoio", .clothing, "boots"),
        entry(.belt, "Cinturone di cuoio", .clothing, "belt"),
        entry(.holster, "Fondina di cuoio", .container, "holster"),
        entry(.hat, "Cappello di feltro a tesa larga", .clothing, "hat"),
        entry(.gloves, "Guanti di cuoio", .clothing, "gloves"),
        entry(.underwear, "Camicia e mutande di lino", .clothing, "underwear"),
        entry(.rainCape, "Mantello cerato", .clothing, "rain_cape"),
        entry(.woolBlanket, "Coperta di lana", .other, "blanket"),
        entry(.waistcoat, "Gilet di lana", .clothing, "waistcoat"),
        entry(.suspenders, "Bretelle di tela", .accessory, "suspenders"),
        entry(.woolStockings, "Calze di lana", .clothing, "wool_stockings"),

        entry(.rifle, "Fucile lungo americano a pietra focaia", .weapon, "rifle"),
        entry(.musket, "Moschetto modello 1816 a pietra focaia", .weapon, "rifle"),
        entry(.revolver, "Pistola a tamburo a pietra focaia (pezzo raro)", .weapon, "revolver"),
        entry(.pistol, "Pistola a pietra focaia", .weapon, "pistol"),
        entry(.shotgun, "Fucile da caccia a canna liscia", .weapon, "shotgun"),
        entry(.rifleCartridge, "Cartuccia di carta con palla per fucile", .ammunition, "rifle_cartridge"),
        entry(.pistolCartridge, "Cartuccia di carta con palla per pistola", .ammunition, "pistol_cartridge"),
        entry(.shotgunShell, "Cartuccia di carta a pallini", .ammunition, "shotgun_shell"),
        entry(.revolverCartridge, "Palla e carica per pistola a tamburo", .ammunition, "revolver_cartridge"),
        entry(.gunpowder, "Polvere nera", .material, "gunpowder"),
        entry(.leadBall, "Palle di piombo", .ammunition, "lead_ball"),
        entry(.leadShot, "Pallini di piombo", .ammunition, "lead_shot"),
        entry(.percussionCaps, "Capsule a percussione (uso raro)", .ammunition, "percussion_caps"),
        entry(.powderHorn, "Corno portapolvere", .container, "powder_horn"),
        entry(.ramrod, "Bacchetta di caricamento", .tool, "ramrod"),
        entry(.replacementFlint, "Selce per acciarino", .material, "flint"),
        entry(.bulletMold, "Stampo per palle di piombo", .tool, "bullet_mold"),
        entry(.patchCloth, "Toppe di tela per fucile", .material, "patch_cloth"),
        entry(.leatherCartridgeBox, "Giberna di cuoio per cartucce", .container, "cartridge_box"),
        entry(.knife, "Coltello da cintura", .tool, "knife"),
        entry(.huntingKnife, "Coltello da caccia", .tool, "hunting_knife"),

        entry(.backpack, "Zaino da viaggio", .container, "backpack"),
        entry(.saddlebag, "Bisaccia da sella", .container, "saddlebag"),
        entry(.satchel, "Borsa da viaggio di cuoio", .container, "satchel"),
        entry(.bedroll, "Giaciglio arrotolato", .container, "bedroll"),
        entry(.ammunitionPouch, "Borsa porta palle", .container, "ammunition_pouch"),
        entry(.ammunitionBox, "Scatola porta cartucce", .container, "ammunition_box"),
        entry(.waterskin, "Otre di pelle", .container, "waterskin"),
        entry(.canteen, "Borraccia da campo", .container, "canteen"),
        entry(.cookingPot, "Pentola di ghisa da campo", .tool, "cooking_pot"),
        entry(.fryingPan, "Padella di ferro", .tool, "frying_pan"),
        entry(.rope, "Corda di canapa", .tool, "rope"),
        entry(.lantern, "Lanterna a olio", .tool, "lantern"),
        entry(.compass, "Bussola da tasca", .accessory, "compass"),
        entry(.spyglass, "Cannocchiale in ottone", .tool, "spyglass"),
        entry(.woodenCanteen, "Borraccia di legno cerchiata", .container, "wooden_canteen"),
        entry(.haversack, "Borsa militare a tracolla di tela", .container, "haversack"),
        entry(.tinderbox, "Acciarino con esca", .tool, "tinderbox"),
        entry(.tinCup, "Tazza di latta", .tool, "tin_cup"),
        entry(.candle, "Candela di sego", .tool, "candle"),
        entry(.pocketWatch, "Orologio da tasca a carica", .accessory, "pocket_watch"),
        entry(.sewingKit, "Astuccio da cucito", .tool, "sewing_kit"),
        entry(.soap, "Sapone duro", .other, "soap"),
        entry(.spoon, "Cucchiaio di peltro", .tool, "spoon"),

        entry(.oats, "Sacco d'avena", .food, "oats"),
        entry(.rawVenison, "Carne fresca", .food, "raw_venison"),
        entry(.cookedVenison, "Carne cotta", .food, "cooked_venison"),
        entry(.smokedMeat, "Carne affumicata", .food, "smoked_meat"),
        entry(.beans, "Fagioli", .food, "beans"),
        entry(.driedFruit, "Frutta secca", .food, "dried_fruit"),
        entry(.bread, "Pane", .food, "bread"),
        entry(.coffee, "Caffè", .food, "coffee"),
        entry(.tea, "Tè", .food, "tea"),
        entry(.salt, "Sale", .food, "salt"),
        entry(.sugar, "Zucchero", .food, "sugar"),
        entry(.cleanWater, "Acqua del torrente", .drink, "clean_water"),
        entry(.whiskey, "Whisky di segale", .drink, "whiskey"),
        entry(.hardtack, "Galletta secca da viaggio", .food, "hardtack"),
        entry(.cornmeal, "Farina di mais", .food, "cornmeal"),
        entry(.saltPork, "Carne di maiale sotto sale", .food, "salt_pork"),

        entry(.axe, "Ascia pesante", .tool, "axe"),
        entry(.hatchet, "Accetta da viaggio", .tool, "hatchet"),
        entry(.shovel, "Pala", .tool, "shovel"),
        entry(.hammer, "Martello", .tool, "hammer"),
        entry(.saw, "Sega", .tool, "saw"),
        entry(.fishingRod, "Canna da pesca", .tool, "fishing_rod"),
        entry(.matches, "Fiammiferi a frizione (novità del 1827)", .tool, "matches"),
        entry(.dryBranch, "Ramo secco", .material, "dry_branch"),
        entry(.woodLog, "Ciocco di legno", .material, "wood_log"),
        entry(.choppedFirewood, "Legna tagliata", .material, "chopped_firewood"),
        entry(.dryLeaves, "Foglie secche", .material, "dry_leaves"),
        entry(.firewood, "Legna da ardere", .material, "firewood"),
        entry(.kindling, "Fascina", .material, "kindling"),
        entry(.leather, "Pelle", .material, "leather"),
        entry(.cloth, "Tessuto", .material, "cloth"),
        entry(.twine, "Spago", .material, "twine"),
        entry(.ironScrap, "Rottame di ferro", .material, "iron_scrap"),
        entry(.nails, "Chiodi", .material, "nails"),
        entry(.medicinalHerbs, "Erbe medicinali", .material, "medicinal_herbs"),
        entry(.bandage, "Benda", .other, "bandage"),
        entry(.medicine, "Preparato medicinale in bottiglia", .other, "medicine"),
        entry(.tobacco, "Tabacco", .other, "tobacco"),

        entry(.map, "Mappa", .other, "map"),
        entry(.journal, "Diario", .other, "journal"),
        entry(.letter, "Lettera", .other, "letter"),
        entry(.coin, "Moneta", .other, "coin"),
        entry(.key, "Chiave", .other, "key"),
        entry(.horseBrush, "Striglia", .tool, "horse_brush"),
        entry(.horseshoe, "Ferro di cavallo", .tool, "horseshoe"),
        entry(.saddle, "Sella", .accessory, "saddle"),
        entry(.bridle, "Briglia", .accessory, "bridle"),
        entry(.tent, "Tenda", .furniture, "tent"),
        entry(.campfire, "Fuoco da campo", .furniture, "campfire"),
        entry(.woodenCrate, "Cassa di legno", .container, "wooden_crate"),
        entry(.woodenBarrel, "Barile di legno", .container, "wooden_barrel")
    ]

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func entry(for object: WorldObject) -> WorldObjectCatalogEntry? {
        let explicitID = object.customProperties["objectID"]
            .flatMap(WorldObjectCatalogID.init(rawValue:))

        if let explicitID {
            return byID[explicitID]
        }

        let key = object.customProperties["campObjectKey"] ?? ""
        if key.hasPrefix("meal_") { return byID[.meal] }
        let keyMap: [String: WorldObjectCatalogID] = [
            "lake_trout": .trout, "roasted_trout": .roastedTrout,
            "starter_backpack": .backpack, "starter_satchel": .satchel,
            "starter_hunting_knife": .huntingKnife, "starter_waterskin": .waterskin,
            "starter_pistol": .pistol, "starter_key": .key, "starter_horse_oats": .oats,
            "left_saddlebag": .saddlebag, "right_saddlebag": .saddlebag,
            "horse_saddle": .saddle, "camp_horse": .horse, "camp_tent": .tent,
            "tent_chest": .chest, "clean_water": .cleanWater, "dried_apples": .driedApples,
            "starter_scarf": .scarf,
            "starter_shirt": .shirt,
            "starter_coat": .coat,
            "starter_jeans": .jeans,
            "starter_boots": .boots,
            "starter_hat": .hat,
            "starter_belt": .belt,
            "starter_holster": .holster,
            "camp_rifle": .rifle,
            "camp_axe": .hatchet,
            "horse_oats": .oats,
            "water_flask": .canteen,
            "raw_meat": .rawVenison,
            "hunted_meat": .rawVenison,
            "cooked_meat": .cookedVenison,
            "cooked_hunted_meat": .cookedVenison,
            "smoked_meat": .smokedMeat,
            "dry_branch": .dryBranch,
            "dry_leaves": .dryLeaves,
            "wood_log": .woodLog,
            "chopped_firewood": .choppedFirewood,
            "firewood_log": .woodLog,
            "woodcutting_log": .woodLog
        ]

        if let mappedID = keyMap[key] ?? WorldObjectCatalogID(rawValue: key) {
            return byID[mappedID]
        }

        let normalizedName = object.name
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let legacyNameMap: [String: WorldObjectCatalogID] = [
            "jeans": .jeans,
            "pantaloni": .jeans,
            "fucile": .rifle,
            "moschetto": .musket,
            "pistola": .pistol,
            "revolver": .revolver,
            "otre": .waterskin,
            "borraccia": .canteen,
            "cartucce per fucile": .rifleCartridge,
            "cartucce per pistola": .pistolCartridge,
            "scatola di munizioni": .ammunitionBox
        ]
        if let legacyID = legacyNameMap[normalizedName] {
            return byID[legacyID]
        }

        return all.first {
            $0.displayName.folding(
                options: [.diacriticInsensitive, .caseInsensitive],
                locale: .current
            ) == normalizedName
        }
    }

    static func entry(
        _ id: WorldObjectCatalogID,
        _ displayName: String,
        _ category: WorldObjectCategory,
        _ iconKey: String
    ) -> WorldObjectCatalogEntry {
        WorldObjectCatalogEntry(
            id: id,
            displayName: displayName,
            category: category,
            iconKey: iconKey
        )
    }
}

extension WorldObjectCatalogID {
    // Peso a vuoto in grammi e ingombro in ml. Il contenuto ha un peso proprio.
    var profile: (grams: Double, volume: Double, hands: Int, tile: Int) {
        switch self {
        case .scarf: (90, 180, 1, 0)
        case .shirt: (280, 750, 1, 1)
        case .coat: (1800, 5000, 1, 2)
        case .jeans: (620, 1500, 1, 3)
        case .boots: (1450, 4500, 1, 4)
        case .belt: (420, 650, 1, 5)
        case .holster: (240, 450, 1, 6)
        case .hat: (210, 1800, 1, 7)
        case .gloves: (140, 350, 1, 8)
        case .underwear: (140, 400, 1, 9)
        case .rainCape: (1200, 3000, 1, 10)
        case .woolBlanket: (1700, 6000, 1, 11)
        case .waistcoat: (380, 950, 1, 12)
        case .suspenders: (130, 220, 1, 13)
        case .woolStockings: (120, 300, 1, 14)
        case .rifle: (3200, 6000, 2, 15)
        case .musket: (4400, 7000, 2, 16)
        case .revolver: (1100, 1000, 1, 17)
        case .pistol: (900, 800, 1, 18)
        case .shotgun: (3400, 6500, 2, 19)
        case .rifleCartridge: (24, 10, 1, 20)
        case .pistolCartridge: (12, 8, 1, 21)
        case .shotgunShell: (35, 16, 1, 22)
        case .revolverCartridge: (15, 9, 1, 23)
        case .gunpowder: (100, 140, 1, 24)
        case .leadBall: (12, 2, 1, 25)
        case .leadShot: (50, 10, 1, 26)
        case .percussionCaps: (1, 1, 1, 27)
        case .powderHorn: (280, 600, 1, 28)
        case .ramrod: (180, 250, 1, 29)
        case .replacementFlint: (18, 12, 1, 30)
        case .bulletMold: (320, 180, 1, 31)
        case .patchCloth: (4, 15, 1, 32)
        case .leatherCartridgeBox: (350, 950, 1, 33)
        case .knife: (150, 140, 1, 34)
        case .huntingKnife: (320, 350, 1, 35)
        case .backpack: (1200, 3500, 1, 36)
        case .saddlebag: (900, 25000, 1, 37)
        case .satchel: (650, 2000, 1, 38)
        case .bedroll: (2300, 9500, 1, 39)
        case .ammunitionPouch: (120, 400, 1, 40)
        case .ammunitionBox: (150, 1000, 1, 41)
        case .waterskin: (350, 1200, 1, 42)
        case .canteen: (280, 1200, 1, 43)
        case .cookingPot: (1150, 3500, 1, 44)
        case .fryingPan: (980, 2500, 1, 45)
        case .rope: (1200, 2300, 1, 46)
        case .lantern: (780, 1450, 1, 47)
        case .compass: (95, 85, 1, 48)
        case .spyglass: (420, 480, 1, 49)
        case .woodenCanteen: (450, 1400, 1, 50)
        case .haversack: (540, 1600, 1, 51)
        case .tinderbox: (150, 170, 1, 52)
        case .tinCup: (110, 350, 1, 53)
        case .candle: (80, 95, 1, 54)
        case .pocketWatch: (85, 50, 1, 55)
        case .sewingKit: (65, 95, 1, 56)
        case .soap: (100, 100, 1, 57)
        case .spoon: (28, 30, 1, 58)
        case .oats: (650, 900, 1, 59)
        case .rawVenison: (900, 900, 1, 60)
        case .cookedVenison: (450, 480, 1, 61)
        case .smokedMeat: (200, 250, 1, 62)
        case .beans: (105, 140, 1, 63)
        case .driedFruit: (80, 150, 1, 64)
        case .bread: (400, 1200, 1, 65)
        case .coffee: (100, 230, 1, 66)
        case .tea: (40, 190, 1, 67)
        case .salt: (60, 55, 1, 68)
        case .sugar: (80, 95, 1, 69)
        case .cleanWater: (1000, 1000, 0, 70)
        case .whiskey: (900, 850, 1, 71)
        case .hardtack: (100, 180, 1, 72)
        case .cornmeal: (120, 200, 1, 73)
        case .saltPork: (250, 260, 1, 74)
        case .axe: (1900, 3200, 2, 75)
        case .hatchet: (1100, 1600, 1, 76)
        case .shovel: (2100, 4500, 2, 77)
        case .hammer: (800, 650, 1, 78)
        case .saw: (950, 1700, 2, 79)
        case .fishingRod: (700, 2200, 2, 80)
        case .matches: (18, 40, 1, 81)
        case .dryBranch: (500, 1500, 1, 82)
        case .woodLog: (3000, 8000, 2, 83)
        case .choppedFirewood: (600, 3000, 1, 84)
        case .dryLeaves: (150, 900, 1, 85)
        case .firewood: (1800, 4800, 1, 86)
        case .kindling: (250, 850, 1, 87)
        case .leather: (400, 750, 1, 88)
        case .cloth: (180, 500, 1, 89)
        case .twine: (70, 180, 1, 90)
        case .ironScrap: (650, 200, 1, 91)
        case .nails: (60, 18, 1, 92)
        case .medicinalHerbs: (35, 170, 1, 93)
        case .bandage: (40, 120, 1, 94)
        case .medicine: (120, 90, 1, 95)
        case .tobacco: (40, 100, 1, 96)
        case .map: (45, 90, 1, 97)
        case .journal: (320, 510, 1, 98)
        case .letter: (8, 12, 1, 99)
        case .coin: (9, 2, 1, 100)
        case .key: (38, 20, 1, 101)
        case .horseBrush: (240, 470, 1, 102)
        case .horseshoe: (420, 160, 1, 103)
        case .saddle: (4000, 15000, 2, 104)
        case .bridle: (950, 1800, 1, 105)
        case .tent: (8000, 25000, 2, 106)
        case .campfire: (12000, 35000, 0, 107)
        case .woodenCrate: (4800, 25000, 2, 108)
        case .woodenBarrel: (14000, 65000, 2, 109)
        case .landDeed: (65, 130, 1, 110)
        case .woodenHorse: (55, 85, 1, 111)
        case .rice: (100, 130, 1, 112)
        case .potatoes: (240, 300, 1, 113)
        case .driedApples: (75, 160, 1, 114)
        case .carrots: (150, 180, 1, 115)
        case .onions: (130, 170, 1, 116)
        case .pumpkin: (350, 420, 1, 117)
        case .lentils: (110, 140, 1, 118)
        case .meal: (450, 450, 1, 127)
        case .trout: (550, 550, 1, 125)
        case .roastedTrout: (400, 420, 1, 126)
        case .horse: (450000, 480000, 0, 120)
        case .chest: (4500, 30000, 2, 121)
        }
    }

    var storage: (kind: String, grams: Int, volume: Int)? {
        switch self {
        case .waterskin, .canteen, .woodenCanteen: ("waterskin", 1000, 1000)
        case .backpack: ("backpack", 12000, 18000)
        case .satchel, .haversack: ("satchel", 5000, 7000)
        case .saddlebag: ("saddlebag", 20000, 25000)
        case .ammunitionBox, .leatherCartridgeBox: ("ammunitionBox", 2500, 1000)
        case .ammunitionPouch: ("ammunitionPouch", 750, 350)
        case .belt: ("belt", 5000, 5000)
        case .holster: ("holster", 2000, 1500)
        case .shirt: ("shirtPocket", 300, 250)
        case .coat: ("coatPocket", 1500, 1000)
        case .jeans: ("jeansPocket", 1000, 500)
        case .boots: ("bootStorage", 500, 350)
        case .chest: ("tentChest", 12000, 30000)
        case .woodenCrate: ("crate", 25000, 20000)
        case .woodenBarrel: ("barrel", 55000, 50000)
        default: nil
        }
    }
}

extension WorldObject {
    var isLooseWater: Bool {
        category == .drink && (customProperties["waterMilliliters"] != nil
            || customProperties["objectID"] == WorldObjectCatalogID.cleanWater.rawValue
            || customProperties["campObjectKey"] == "clean_water" || name == "Acqua del torrente")
    }

    var isWaterVessel: Bool {
        customProperties["storageClass"] == "waterskin"
            || customProperties["containerType"] == "waterskin"
            || WorldObjectCatalog.entry(for: self)?.id.storage?.kind == "waterskin"
    }
}
