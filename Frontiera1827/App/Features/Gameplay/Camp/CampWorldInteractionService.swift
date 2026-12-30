import Foundation

enum CampObjectArea: String, CaseIterable {
    case wood
    case weapons
    case tools
    case supplies
    case horse
}

struct CampProvisionNutrition {
    let calories: Double
    let waterMilliliters: Double
    let horseFeedUnits: Double
}

struct HorseCareStatus {
    let feed: Double
    let water: Double
    let condition: Double
    let coat: Double
    let hooves: Double
    let tack: Double
    let trust: Double
}

enum HorseCareImprovement {
    case coat
    case mane
    case hoof
    case tack
    case calm
    case rest
}

enum CampProvisionUse: Equatable {
    case food
    case water
}

enum CampIngredient: String, CaseIterable {
    case game = "hunted_meat"
    case oats = "oats"
    case beans = "beans"
    case cornmeal = "cornmeal"
    case rice = "rice"
    case potatoes = "potatoes"
    case apples = "dried_apples"
    case carrots = "carrots"
    case onions = "onions"
    case pumpkin = "pumpkin"
    case lentils = "lentils"

    var name: String {
        switch self {
        case .game: "Selvaggina"
        case .oats: "Avena"
        case .beans: "Fagioli secchi"
        case .cornmeal: "Farina di mais"
        case .rice: "Riso"
        case .potatoes: "Patate"
        case .apples: "Mele secche"
        case .carrots: "Carote"
        case .onions: "Cipolle"
        case .pumpkin: "Zucca"
        case .lentils: "Lenticchie"
        }
    }

    var extraSupplyCalories: Int? {
        switch self {
        case .game, .beans, .oats: nil
        case .cornmeal: 360
        case .rice: 330
        case .potatoes: 240
        case .apples: 190
        case .carrots: 120
        case .onions: 100
        case .pumpkin: 150
        case .lentils: 340
        }
    }
}

struct CampCookingRecipe: Identifiable {
    static let levels = 0...5

    let id: String
    let name: String
    let requiredLevel: Int
    let ingredients: [CampIngredient]
    let waterMilliliters: Double
    let calories: Double

    var ingredientKeys: [String] { ingredients.map(\.rawValue) }
    var description: String { ingredients.map(\.name).joined(separator: ", ") }

    private init(
        _ id: String, _ name: String, level: Int, ingredients: [CampIngredient], water: Double, calories: Double
    ) {
        self.id = id
        self.name = name
        requiredLevel = level
        self.ingredients = ingredients
        waterMilliliters = water
        self.calories = calories
    }

    static let all: [CampCookingRecipe] = [
        .init("venison_broth", "Brodo di selvaggina", level: 0, ingredients: [.game], water: 400, calories: 500),
        .init("oatmeal", "Porridge di avena", level: 0, ingredients: [.oats], water: 350, calories: 300),
        .init("beans", "Fagioli in umido", level: 0, ingredients: [.beans], water: 400, calories: 450),
        .init("corn_mush", "Polenta morbida", level: 0, ingredients: [.cornmeal], water: 500, calories: 360),
        .init("rice_soup", "Minestra di riso", level: 0, ingredients: [.rice], water: 550, calories: 330),
        .init("boiled_potatoes", "Patate lesse", level: 0, ingredients: [.potatoes], water: 450, calories: 240),
        .init("apple_compote", "Composta di mele secche", level: 0, ingredients: [.apples], water: 200, calories: 190),
        .init("carrot_soup", "Zuppa di carote", level: 0, ingredients: [.carrots], water: 350, calories: 120),
        .init("onion_soup", "Brodo di cipolle", level: 0, ingredients: [.onions], water: 400, calories: 100),
        .init("pumpkin_mash", "Purea di zucca", level: 0, ingredients: [.pumpkin], water: 200, calories: 150),
        .init("lentil_soup", "Lenticchie al fuoco", level: 0, ingredients: [.lentils], water: 450, calories: 340),
        .init(
            "corn_cake", "Focaccia di mais in pentola", level: 0, ingredients: [.cornmeal], water: 150, calories: 360),
        .init(
            "venison_and_beans", "Stufato di selvaggina e fagioli", level: 1, ingredients: [.game, .beans], water: 500,
            calories: 1050),
        .init("apple_oats", "Avena alle mele", level: 1, ingredients: [.oats, .apples], water: 320, calories: 490),
        .init("hunter_rice", "Riso del cacciatore", level: 1, ingredients: [.game, .rice], water: 430, calories: 830),
        .init("pumpkin_rice", "Riso e zucca", level: 1, ingredients: [.rice, .pumpkin], water: 400, calories: 480),
        .init(
            "onion_potatoes", "Patate alla cipolla", level: 1, ingredients: [.potatoes, .onions], water: 250,
            calories: 340),
        .init(
            "lentil_carrot", "Lenticchie con carote", level: 1, ingredients: [.lentils, .carrots], water: 480,
            calories: 460),
        .init("corn_beans", "Polenta e fagioli", level: 1, ingredients: [.cornmeal, .beans], water: 600, calories: 810),
        .init(
            "apple_pumpkin", "Zucca dolce alle mele", level: 1, ingredients: [.pumpkin, .apples], water: 220,
            calories: 340),
        .init(
            "meat_onion", "Selvaggina stufata alle cipolle", level: 1, ingredients: [.game, .onions], water: 280,
            calories: 600),
        .init(
            "oat_carrot", "Zuppa rustica di avena e carote", level: 1, ingredients: [.oats, .carrots], water: 500,
            calories: 420),
        .init("rice_apple", "Riso dolce alle mele", level: 1, ingredients: [.rice, .apples], water: 380, calories: 520),
        .init(
            "potato_beans", "Minestra di patate e fagioli", level: 1, ingredients: [.potatoes, .beans], water: 600,
            calories: 690),
        .init(
            "trail_stew", "Spezzatino del sentiero", level: 2, ingredients: [.game, .potatoes, .carrots], water: 450,
            calories: 860),
        .init(
            "woods_polenta", "Polenta al ragù di bosco", level: 2, ingredients: [.cornmeal, .game, .onions], water: 550,
            calories: 960),
        .init(
            "autumn_cream", "Vellutata d’autunno", level: 2, ingredients: [.pumpkin, .carrots, .potatoes], water: 400,
            calories: 510),
        .init(
            "camp_rice", "Riso del bivacco", level: 2, ingredients: [.rice, .beans, .onions], water: 540, calories: 880),
        .init(
            "apple_venison", "Selvaggina glassata alle mele", level: 2, ingredients: [.game, .apples, .onions],
            water: 180, calories: 790),
        .init(
            "red_lentils", "Lenticchie alla zucca e cipolla", level: 2, ingredients: [.lentils, .pumpkin, .onions],
            water: 420, calories: 590),
        .init(
            "corn_pudding", "Budino di mais, zucca e mele", level: 2, ingredients: [.cornmeal, .pumpkin, .apples],
            water: 350, calories: 700),
        .init(
            "thick_oats", "Potaggio di avena e lenticchie", level: 2, ingredients: [.oats, .lentils, .onions],
            water: 580, calories: 740),
        .init(
            "trapper_soup", "Zuppa del trappolatore", level: 2, ingredients: [.game, .lentils, .carrots], water: 650,
            calories: 960),
        .init(
            "rice_roots", "Riso alle radici", level: 2, ingredients: [.rice, .carrots, .potatoes], water: 420,
            calories: 690),
        .init(
            "hearth_beans", "Fagioli alla brace con zucca", level: 2, ingredients: [.beans, .pumpkin, .onions],
            water: 360, calories: 700),
        .init(
            "oat_dumplings", "Gnocchi di avena e patate in brodo", level: 2, ingredients: [.oats, .potatoes, .onions],
            water: 700, calories: 640),
        .init(
            "frontier_stew", "Stufato della frontiera", level: 3, ingredients: [.game, .beans, .potatoes, .onions],
            water: 650, calories: 1290),
        .init(
            "golden_rice", "Riso dorato del forte", level: 3, ingredients: [.rice, .pumpkin, .carrots, .onions],
            water: 480, calories: 700),
        .init(
            "hunter_pie", "Pasticcio di caccia in pentola", level: 3,
            ingredients: [.game, .potatoes, .cornmeal, .onions], water: 320, calories: 1200),
        .init(
            "orchard_pudding", "Budino del frutteto", level: 3, ingredients: [.oats, .apples, .pumpkin, .cornmeal],
            water: 460, calories: 1000),
        .init(
            "winter_soup", "Zuppa d’inverno ai due legumi", level: 3,
            ingredients: [.beans, .lentils, .carrots, .onions], water: 780, calories: 1010),
        .init(
            "harvest_polenta", "Polenta del raccolto", level: 3, ingredients: [.cornmeal, .pumpkin, .beans, .onions],
            water: 600, calories: 1060),
        .init(
            "venison_pilaf", "Pilaf di selvaggina alle mele", level: 3, ingredients: [.rice, .game, .apples, .onions],
            water: 400, calories: 1120),
        .init(
            "valley_dumplings", "Gnocchi di zucca al sugo di carne", level: 3,
            ingredients: [.potatoes, .pumpkin, .oats, .game], water: 550, calories: 1190),
        .init(
            "lentil_pie", "Tortino di lenticchie in crosta di mais", level: 3,
            ingredients: [.lentils, .cornmeal, .carrots, .onions], water: 350, calories: 920),
        .init(
            "roots_glaze", "Radici glassate al succo di mela", level: 3,
            ingredients: [.potatoes, .carrots, .apples, .onions], water: 160, calories: 650),
        .init(
            "long_trail", "Minestrone della lunga marcia", level: 3,
            ingredients: [.rice, .lentils, .potatoes, .pumpkin, .carrots], water: 900, calories: 1180),
        .init(
            "captain_stew", "Gran brasato del capitano", level: 3,
            ingredients: [.game, .onions, .carrots, .potatoes, .apples], water: 520, calories: 1150),
        .init(
            "woods_ragout", "Ragù di selvaggina su crema di zucca", level: 4,
            ingredients: [.game, .pumpkin, .carrots, .onions], water: 420, calories: 870),
        .init(
            "apple_pilaf", "Pilaf alle mele con lenticchie e cipolle", level: 4,
            ingredients: [.rice, .apples, .lentils, .onions], water: 480, calories: 960),
        .init(
            "corn_gnocchi", "Gnocchi di mais al sugo di fagioli", level: 4,
            ingredients: [.cornmeal, .potatoes, .beans, .onions], water: 650, calories: 1150),
        .init(
            "hunter_rolls", "Involtini di selvaggina con avena e mele", level: 4,
            ingredients: [.game, .oats, .apples, .onions], water: 260, calories: 1090),
        .init(
            "pumpkin_fritters", "Frittelle di zucca e patate alle mele", level: 4,
            ingredients: [.pumpkin, .potatoes, .cornmeal, .apples], water: 180, calories: 940),
        .init(
            "bean_cream", "Crema di fagioli con crostini di mais", level: 4,
            ingredients: [.beans, .cornmeal, .carrots, .onions], water: 590, calories: 1030),
        .init(
            "braised_roots", "Selvaggina brasata con radici e lenticchie", level: 4,
            ingredients: [.game, .potatoes, .carrots, .lentils], water: 530, calories: 1200),
        .init(
            "stuffed_onions", "Cipolle ripiene di riso e selvaggina", level: 4,
            ingredients: [.onions, .rice, .game, .carrots], water: 320, calories: 1050),
        .init(
            "apple_dumplings", "Canederli di avena e mele in crema di zucca", level: 4,
            ingredients: [.oats, .apples, .pumpkin, .potatoes], water: 410, calories: 880),
        .init(
            "lentil_timbale", "Timballo di riso e lenticchie alla zucca", level: 4,
            ingredients: [.rice, .lentils, .pumpkin, .onions], water: 460, calories: 920),
        .init(
            "trail_croquettes", "Crocchette di patate e fagioli in crosta d’avena", level: 4,
            ingredients: [.potatoes, .beans, .oats, .carrots], water: 210, calories: 1110),
        .init(
            "golden_crust", "Selvaggina in crosta di mais alla mela", level: 4,
            ingredients: [.game, .cornmeal, .apples, .carrots], water: 240, calories: 1170),
        .init(
            "fort_terrine", "Terrina del forte con cuore di selvaggina", level: 5,
            ingredients: [.game, .oats, .lentils, .potatoes, .carrots], water: 370, calories: 1500),
        .init(
            "river_pie", "Pasticcio di riso e zucca al ragù di caccia", level: 5,
            ingredients: [.rice, .game, .pumpkin, .onions, .carrots], water: 510, calories: 1200),
        .init(
            "harvest_stuffed", "Zucca ripiena ai due legumi e mais", level: 5,
            ingredients: [.pumpkin, .beans, .lentils, .cornmeal, .onions], water: 540, calories: 1400),
        .init(
            "feast_polenta", "Polenta a strati con brasato e patate dorate", level: 5,
            ingredients: [.cornmeal, .game, .potatoes, .carrots, .onions], water: 600, calories: 1320),
        .init(
            "orchard_roast", "Arrosto alle mele su crema di zucca e cipolle", level: 5,
            ingredients: [.game, .apples, .pumpkin, .onions, .potatoes], water: 350, calories: 1180),
        .init(
            "prairie_timbale", "Timballo della prateria ai due cereali", level: 5,
            ingredients: [.rice, .oats, .cornmeal, .pumpkin, .carrots], water: 480, calories: 1260),
        .init(
            "winter_ravioli", "Ravioli di patata ripieni di selvaggina in brodo", level: 5,
            ingredients: [.potatoes, .game, .oats, .onions, .carrots], water: 850, calories: 1260),
        .init(
            "mountain_gate", "Sformato di lenticchie e patate con cuore di zucca", level: 5,
            ingredients: [.lentils, .potatoes, .pumpkin, .carrots, .onions], water: 390, calories: 950),
        .init(
            "sweet_hearth", "Torta di mais e avena con composta di mele e carote", level: 5,
            ingredients: [.cornmeal, .oats, .apples, .carrots, .pumpkin], water: 270, calories: 1120),
        .init(
            "stuffed_potatoes", "Patate farcite di selvaggina e fagioli alla zucca", level: 5,
            ingredients: [.potatoes, .game, .beans, .pumpkin, .onions], water: 440, calories: 1440),
        .init(
            "pilgrim_rice", "Corona di riso con stufato di legumi e radici", level: 5,
            ingredients: [.rice, .beans, .lentils, .carrots, .potatoes], water: 670, calories: 1480),
        .init(
            "frontier_banquet", "Banchetto di frontiera in crosta di mais", level: 5,
            ingredients: [.game, .cornmeal, .beans, .lentils, .onions, .carrots], water: 710, calories: 1870),
    ]
}

enum CampWorldInteractionError: LocalizedError {
    case objectNotAvailable
    case noRifleAmmunition
    case objectNotSupply
    case invalidDropPosition
    case depositCreationFailed
    case storageCapacityExceeded
    case storageSlotUnavailable

    var errorDescription: String? {
        switch self {
        case .objectNotAvailable:
            return "Questo oggetto non è disponibile nell'accampamento."
        case .noRifleAmmunition:
            return "Servono colpi per fucile nell’inventario."
        case .objectNotSupply:
            return "Nelle provviste puoi depositare soltanto cibo e bevande."
        case .invalidDropPosition:
            return "La posizione indicata per lasciare l'oggetto non è valida."
        case .depositCreationFailed:
            return "Non è stato possibile creare il punto degli oggetti lasciati a terra."
        case .storageCapacityExceeded:
            return "Questo contenitore non ha abbastanza spazio o capacità di carico."
        case .storageSlotUnavailable:
            return "Non esiste uno spazio compatibile per riporre questo oggetto."
        }
    }
}

/// Coordina i trasferimenti di oggetti e le azioni sugli hotspot dell’accampamento.
final class CampWorldInteractionService {

    let characterController: CharacterInteractionController

    private let registry: WorldObjectRegistry
    private let inspectionPointService: WorldInspectionPointService

    private let regionID = "forest_camp"
    private let sceneID = "forest_camp"

    private let inspectionPointKey = "inspectionPointID"

    // Dati persistenti della posizione originaria dell'oggetto.
    private let originXKey = "originalWoodX"
    private let originYKey = "originalWoodY"
    private let originZKey = "originalWoodZ"

    // MARK: - Inizializzazione

    init(
        world: WorldSimulationCoordinator,
        characterID: UUID,
        physicalStateStore: CharacterPhysicalStateStore? = try? CharacterPhysicalStateStore()
    ) throws {

        registry = world.objectRegistry
        inspectionPointService = world.inspectionPointService

        let initialPosition = WorldPosition(
            x: 0,
            y: 0,
            z: 0,
            regionID: regionID
        )

        let physicalState = CharacterPhysicalState(
            characterID: characterID,
            position: initialPosition,
            heightInMeters: 1.75,
            armReachInMeters: 0.75
        )

        characterController = CharacterInteractionController(
            physicalState: physicalState,
            registry: registry,
            store: physicalStateStore
        )

        try registerInitialObjects()
        try registerInitialSupplies()
        let horseID = try registerHorse()
        try registerInitialEquipment()
        try registerSaddlebags(for: horseID)
        try registerHorseSaddle(for: horseID)
        try registerStarterHorseFeed()
        try registerCampTent()
        try registerTentChest()
        try reconcileTravelGear()
    }

    private func reconcileTravelGear() throws {
        guard let bag = object(withCampObjectKey: "starter_satchel") else { return }
        let keepsakes: [(WorldObjectCatalogID, String)] = [
            (.landDeed, "L’atto che tuo padre ti ha affidato. La tela ha protetto il sigillo dalla pioggia."),
            (.letter, "Una lettera arrivata da Pine Ridge, scritta da una vecchia amica. La carta conserva il profumo della sua casa."),
            (.woodenHorse, "Un piccolo ricordo di casa. Il legno è liscio dove passavi il pollice.")
        ]
        let additions = keepsakes.compactMap { id, description -> WorldObject? in
            guard !registry.objects.values.contains(where: { $0.customProperties["objectID"] == id.rawValue }),
                let entry = WorldObjectCatalog.all.first(where: { $0.id == id }) else { return nil }
            return WorldObject(name: entry.displayName, category: entry.category, location: .inside(bag.id),
                customProperties: ["objectID": id.rawValue, "campObjectKey": id.rawValue,
                                   "storageCompartment": id == .woodenHorse ? "unico" : "documents",
                                   "description": description])
        }
        var freeVessel = object(withCampObjectKey: "starter_waterskin").flatMap {
            registry.objects(in: $0.id).isEmpty ? $0.id : nil
        }
        let changes = registry.allObjects().compactMap { original -> WorldObject? in
            if original.location.parentObjectID == bag.id,
                let id = WorldObjectCatalog.entry(for: original)?.id,
                [.letter, .landDeed, .map].contains(id),
                original.customProperties["storageCompartment"] != "documents"
            {
                var item = original
                item.customProperties["storageCompartment"] = "documents"
                return item
            }
            // Recupera l’acqua sfusa dei vecchi salvataggi senza cancellare quella già raccolta.
            if original.isLooseWater {
                if original.customProperties[potHotspotFlag] == "true" && original.isOnGround { return nil }
                if let parent = original.location.parentObjectID,
                    registry.object(withID: parent)?.isWaterVessel == true { return nil }
                var water = original
                if let vessel = freeVessel {
                    water.location = .inside(vessel)
                    water.customProperties["storageCompartment"] = "unico"
                    freeVessel = nil
                } else {
                    water.location = .onGround(at: WorldPosition(x: 0.60, y: 0, z: 0.76, regionID: regionID))
                    water.customProperties[potHotspotFlag] = "true"
                    water.customProperties["campArea"] = "pot"
                }
                return water
            }
            guard let key = original.customProperties["campObjectKey"],
                key.hasPrefix("starter_") || key == "camp_rifle" || key == "camp_axe"
                    || CampIngredient.allCases.contains(where: { $0.rawValue == key && $0 != .game }),
                let entry = WorldObjectCatalog.entry(for: original) else { return nil }
            var item = original
            item.customProperties["objectID"] = entry.id.rawValue
            let profile = entry.id.profile
            item.physicalProperties.massInGrams = profile.grams
            item.physicalProperties.volumeInMilliliters = profile.volume
            item.physicalProperties.requiredHands = profile.hands
            if let storage = entry.id.storage {
                item.customProperties["capacityMassGrams"] = String(storage.grams)
                item.customProperties["capacityVolumeMilliliters"] = String(storage.volume)
            }
            return item == original ? nil : item
        }
        if !changes.isEmpty || !additions.isEmpty {
            try registry.commit(adding: additions, updating: changes)
        }
    }

    // MARK: - Oggetti iniziali dell'accampamento

    private func registerInitialObjects() throws {

        let initialObjects: [(String, String, Double)] = []

        for item in initialObjects {

            let key = item.0

            if let existingObject = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == key
            }) {
                guard !existingObject.isDestroyed else {
                    continue
                }

                var updatedObject = existingObject
                var needsUpdate = false

                if updatedObject.customProperties["campArea"] != CampObjectArea.wood.rawValue {
                    updatedObject.customProperties["campArea"] =
                        CampObjectArea.wood.rawValue
                    needsUpdate = true
                }

                if updatedObject.customProperties["description"] == nil {
                    updatedObject.customProperties["description"] =
                        "Un pezzo di legna raccolto nell'accampamento."
                    needsUpdate = true
                }

                if needsUpdate {
                    try registry.update(updatedObject)
                }

                continue
            }

            let object = WorldObject(
                name: item.1,
                category: .material,
                quantity: 1,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: 500,
                    requiredHands: 1
                ),
                location: .onGround(
                    at: WorldPosition(
                        x: item.2,
                        y: 0,
                        z: 0,
                        regionID: regionID
                    )
                ),
                customProperties: [
                    "campObjectKey": key,
                    "campArea": CampObjectArea.wood.rawValue,
                    "description": "Un pezzo di legna raccolto nell'accampamento."
                ]
            )

            try registry.register(object)
        }

        try registerInitialLeisureObjects()
    }

    private func equipmentHome(for key: String) -> WorldPosition? {
        switch key {
        case "camp_rifle": return WorldPosition(x: 0.84, y: 0, z: 0.60, regionID: regionID)
        case "camp_axe": return WorldPosition(x: 0.18, y: 0, z: 0.66, regionID: regionID)
        default: return nil
        }
    }

    private func registerInitialLeisureObjects() throws {
        let leisureObjects: [(String, String, WorldObjectCategory, Int, String)] = [
            (
                "camp_rifle",
                "Fucile",
                .weapon,
                2,
                "Il fucile dell'accampamento, appoggiato vicino alla cassa."
            ),
            (
                "camp_axe",
                "Accetta",
                .tool,
                1,
                "L'accetta dell'accampamento, pronta sul ceppo."
            )
        ]

        for item in leisureObjects {
            guard let home = equipmentHome(for: item.0) else { continue }
            let campArea: String =
                switch item.0 {
                case "camp_rifle": CampObjectArea.weapons.rawValue
                case "camp_axe": CampObjectArea.tools.rawValue
                default: CampObjectArea.wood.rawValue
                }

            if var existing = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == item.0
            }) {
                let expectedArea: CampObjectArea? =
                    switch item.0 {
                    case "camp_rifle": .weapons
                    case "camp_axe": .tools
                    default: nil
                    }
                if let expectedArea,
                    existing.customProperties["campArea"] != expectedArea.rawValue
                {
                    existing.customProperties["campArea"] = expectedArea.rawValue
                    try registry.update(existing)
                }
                continue
            }

            let object = WorldObject(
                name: item.1,
                category: item.2,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: item.2 == .weapon ? 3_200 : 1_100,
                    requiredHands: item.3
                ),
                location: .onGround(at: home),
                customProperties: [
                    "campObjectKey": item.0,
                    "campArea": campArea,
                    "storageClass": item.2 == .weapon ? "shoulderSling" : "toolLoop",
                    "description": item.4
                ]
            )

            try registry.register(object)
        }
    }

    private func registerInitialEquipment() throws {
        let isNewLoadout = !registry.objects.values.contains { $0.customProperties["campObjectKey"] == "starter_backpack" }
        let equipment: [(String, String, WorldObjectCategory, String, Int, String)] = [
            (
                "starter_scarf",
                "Foulard",
                .accessory,
                "neck",
                1,
                "Un foulard di cotone indossato attorno al collo."
            ),
            (
                "starter_shirt",
                "Camicia",
                .clothing,
                "torso",
                1,
                "Una camicia da viaggio resistente."
            ),
            (
                "starter_coat",
                "Cappotto",
                .clothing,
                "torso",
                2,
                "Un cappotto pesante da viaggio."
            ),
            (
                "starter_jeans",
                "Jeans",
                .clothing,
                "waist",
                1,
                "Pantaloni da lavoro robusti."
            ),
            (
                "starter_boots",
                "Stivali",
                .clothing,
                "leftFoot",
                1,
                "Stivali da viaggio in cuoio."
            ),
            (
                "starter_hat",
                "Cappello",
                .clothing,
                "head",
                1,
                "Un cappello da viaggio per proteggersi dal sole e dalle intemperie."
            ),
            (
                "starter_belt",
                "Cinturone",
                .accessory,
                "waist",
                2,
                "Un cinturone di cuoio con punti di aggancio."
            ),
            (
                "starter_holster",
                "Fondina",
                .container,
                "waist",
                3,
                "Fondina laterale con uno spazio per una pistola."
            ),
            (
                "starter_hunting_knife",
                "Coltello da caccia",
                .tool,
                "belt",
                5,
                "Un coltello robusto da caccia, utile per preparare la selvaggina."
            ),
            (
                "starter_waterskin",
                "Otre",
                .container,
                "belt",
                6,
                "Un otre di cuoio da un litro, fissato al cinturone."
            ),
            (
                "starter_backpack",
                "Zaino",
                .container,
                "torso",
                4,
                "Zaino da viaggio con un unico spazio interno e capienza limitata."
            ),
            (
                "starter_satchel",
                "Bisaccia personale",
                .container,
                "torso",
                7,
                "Una bisaccia personale da viaggio, distinta dalle bisacce del cavallo."
            )
        ]

        for item in equipment {
            if var existing = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == item.0
            }) {
                let original = existing
                // Recupera le proprietà nascoste dai salvataggi precedenti.
                for key in [
                    "storageClass", "compartmentCount", "capacityMassGrams", "capacityVolumeMilliliters",
                    "storageCapacity"
                ] {
                    if let value = existing.customProperties.removeValue(forKey: "removed_\(key)") {
                        existing.customProperties[key] = value
                    }
                }
                existing.customProperties["equipmentLayer"] = String(item.4)
                if item.0 == "starter_belt" {
                    existing.customProperties["storageClass"] = "belt"
                    existing.customProperties["compartmentCount"] = "4"
                    existing.customProperties["storageCapacity"] = "4"
                    existing.customProperties["capacityMassGrams"] = "5000"
                    existing.customProperties["capacityVolumeMilliliters"] = "5000"
                } else if item.0 == "starter_backpack" || item.0 == "starter_satchel" {
                    let isSatchel = item.0 == "starter_satchel"
                    existing.category = .container
                    existing.customProperties["storageClass"] = isSatchel ? "satchel" : "backpack"
                    existing.customProperties["containerType"] = isSatchel ? "satchel" : "backpack"
                    existing.customProperties["storageCapacity"] = "1"
                    existing.customProperties["compartmentCount"] = "1"
                    existing.customProperties["capacityMassGrams"] = isSatchel ? "5000" : "12000"
                    existing.customProperties["capacityVolumeMilliliters"] = isSatchel ? "7000" : "18000"
                    existing.customProperties["description"] = item.5
                } else if item.0 == "starter_holster" {
                    existing.category = .container
                    existing.customProperties["objectID"] = WorldObjectCatalogID.holster.rawValue
                    existing.customProperties["storageClass"] = "holster"
                    existing.customProperties["storageCapacity"] = "1"
                    existing.customProperties["compartmentCount"] = "1"
                    existing.customProperties["capacityMassGrams"] = "2000"
                    existing.customProperties["capacityVolumeMilliliters"] = "1500"
                    existing.customProperties["description"] = item.5
                } else if item.0 == "starter_waterskin" {
                    existing.category = .container
                    existing.customProperties["objectID"] = WorldObjectCatalogID.waterskin.rawValue
                    existing.customProperties["storageClass"] = "waterskin"
                    existing.customProperties["storageCapacity"] = "1"
                    existing.customProperties["compartmentCount"] = "1"
                    existing.customProperties["capacityMassGrams"] = "1000"
                    existing.customProperties["capacityVolumeMilliliters"] = "1000"
                    existing.customProperties["description"] = item.5
                }
                let count = InventoryStorageSlots.slots(for: existing).count
                existing.customProperties["compartmentCount"] = String(count)
                existing.customProperties["storageCapacity"] = String(count)
                if existing != original { try registry.update(existing) }
                continue
            }

            let storageClass: String
            let compartmentCount: String
            let capacityMassGrams: String
            let capacityVolumeMilliliters: String

            switch item.0 {
            case "starter_shirt":
                storageClass = "shirtPocket"
                compartmentCount = "1"
                capacityMassGrams = "300"
                capacityVolumeMilliliters = "250"
            case "starter_coat":
                storageClass = "coatPocket"
                compartmentCount = "3"
                capacityMassGrams = "1500"
                capacityVolumeMilliliters = "1000"
            case "starter_jeans":
                storageClass = "jeansPocket"
                compartmentCount = "4"
                capacityMassGrams = "1000"
                capacityVolumeMilliliters = "500"
            case "starter_boots":
                storageClass = "bootStorage"
                compartmentCount = "1"
                capacityMassGrams = "500"
                capacityVolumeMilliliters = "350"
            case "starter_belt":
                storageClass = "belt"
                compartmentCount = "4"
                capacityMassGrams = "5000"
                capacityVolumeMilliliters = "5000"
            case "starter_holster":
                storageClass = "holster"
                compartmentCount = "1"
                capacityMassGrams = "2000"
                capacityVolumeMilliliters = "1500"
            case "starter_hunting_knife":
                storageClass = "toolLoop"
                compartmentCount = "0"
                capacityMassGrams = "0"
                capacityVolumeMilliliters = "0"
            case "starter_waterskin":
                storageClass = "waterskin"
                compartmentCount = "1"
                capacityMassGrams = "1000"
                capacityVolumeMilliliters = "1000"
            case "starter_backpack":
                storageClass = "backpack"
                compartmentCount = "1"
                capacityMassGrams = "12000"
                capacityVolumeMilliliters = "18000"
            case "starter_satchel":
                storageClass = "satchel"
                compartmentCount = "1"
                capacityMassGrams = "5000"
                capacityVolumeMilliliters = "7000"
            default:
                storageClass = "clothing"
                compartmentCount = "0"
                capacityMassGrams = "0"
                capacityVolumeMilliliters = "0"
            }

            let object = WorldObject(
                name: item.1,
                category: item.2,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: item.0 == "starter_backpack" ? 1_200 : item.0 == "starter_waterskin" ? 350 : 250,
                    volumeInMilliliters: item.0 == "starter_backpack"
                        ? 18_000 : item.0 == "starter_waterskin" ? 1_200 : 500,
                    requiredHands: 0
                ),
                location: .onBody(item.3),
                customProperties: [
                    "campObjectKey": item.0,
                    "objectID": item.0 == "starter_hunting_knife"
                        ? WorldObjectCatalogID.huntingKnife.rawValue
                        : item.0 == "starter_waterskin"
                            ? WorldObjectCatalogID.waterskin.rawValue
                            : item.0,
                    "storageClass": storageClass,
                    "storageCapacity": storageClass == "holster" ? "1" : compartmentCount,
                    "compartmentCount": compartmentCount,
                    "capacityMassGrams": capacityMassGrams,
                    "capacityVolumeMilliliters": capacityVolumeMilliliters,
                    "equipmentLayer": String(item.4),
                    "description": item.5
                ]
            )

            try registry.register(object)
        }

        try attachInitialBeltItems()
        if isNewLoadout {
            try registerInitialFirearmSupplies()
        }
    }

    private func registerInitialFirearmSupplies() throws {
        guard let holster = object(withCampObjectKey: "starter_holster"),
            let backpack = object(withCampObjectKey: "starter_backpack")
        else { throw CampWorldInteractionError.objectNotAvailable }

        var loadout = [WorldObject(
            name: "Pistola", category: .weapon,
            physicalProperties: .init(massInGrams: 900, volumeInMilliliters: 800, requiredHands: 1),
            location: .inside(holster.id),
            customProperties: [
                "campObjectKey": "starter_pistol", "objectID": WorldObjectCatalogID.pistol.rawValue,
                "storageCompartment": "pistola"
            ]
        )]

        let supplies: [(WorldObjectCatalogID, String, Double)] = [
            (.pistolCartridge, "pistola", 12), (.rifleCartridge, "fucile", 24)
        ]
        for (cartridge, weapon, mass) in supplies {
            let box = WorldObject(
                name: "Scatola di proiettili per \(weapon)", category: .container,
                physicalProperties: .init(massInGrams: 150, volumeInMilliliters: 1000, requiredHands: 1),
                location: .inside(backpack.id),
                customProperties: [
                    "objectID": WorldObjectCatalogID.ammunitionBox.rawValue,
                    "storageClass": "ammunitionBox", "storageCompartment": "unico",
                    "cartridgeType": cartridge.rawValue, "capacityVolumeMilliliters": "1000"
                ]
            )
            loadout.append(box)
            // Il registro separa la quantità in unità trascinabili singolarmente.
            loadout.append(WorldObject(
                name: "Colpo per \(weapon)", category: .ammunition, quantity: 100,
                physicalProperties: .init(massInGrams: mass, volumeInMilliliters: 10, requiredHands: 1),
                location: .inside(box.id),
                customProperties: ["objectID": cartridge.rawValue, "storageCompartment": "munizioni"]
            ))
        }
        try registry.commit(adding: loadout)
    }

    private func attachInitialBeltItems() throws {
        guard
            let belt = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == "starter_belt" && !$0.isDestroyed
            })
        else {
            return
        }

        let beltItems: [(String, String)] = [
            ("starter_holster", "fondina_sx"),
            ("starter_hunting_knife", "fodero_coltello"),
            ("starter_waterskin", "gancio")
        ]
        for (key, compartment) in beltItems {
            guard
                var item = registry.objects.values.first(where: {
                    $0.customProperties["campObjectKey"] == key && !$0.isDestroyed
                }), item.location.kind == .onBody
            else {
                continue
            }
            item.location = .inside(belt.id)
            item.customProperties["storageCompartment"] = compartment
            try registry.update(item)
        }
    }

    // MARK: - Provviste iniziali e cavallo

    private func registerInitialSupplies() throws {
        var supplies: [(String, String, WorldObjectCategory, Double, [String: String])] = [
            (
                "beans",
                "Fagioli secchi",
                .food,
                0.72,
                [
                    "objectID": WorldObjectCatalogID.beans.rawValue,
                    "campObjectKey": "beans",
                    "calories": "350",
                    "description": "Fagioli secchi da ammollare e cuocere lentamente."
                ]
            ),
            (
                "oats",
                "Avena",
                .food,
                0.82,
                [
                    "objectID": WorldObjectCatalogID.oats.rawValue,
                    "campObjectKey": "oats",
                    "horseFeedUnits": "24",
                    "calories": "300",
                    "description": "Avena secca, adatta a una semplice zuppa o porridge."
                ]
            )
        ]

        for ingredient in CampIngredient.allCases {
            guard let calories = ingredient.extraSupplyCalories else { continue }
            supplies.append(
                (
                    ingredient.rawValue, ingredient.name, .food, 0.82,
                    [
                        "campObjectKey": ingredient.rawValue,
                        "calories": String(calories),
                        "description": "Una porzione di \(ingredient.name.lowercased()) per la cucina da campo."
                    ]
                ))
        }

        for supply in supplies {
            if var existing = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == supply.0 && !$0.isDestroyed
            }) {
                if let feedUnits = supply.4["horseFeedUnits"], existing.customProperties["horseFeedUnits"] == nil {
                    existing.customProperties["horseFeedUnits"] = feedUnits
                    try registry.update(existing)
                }
                continue
            }

            let object = WorldObject(
                name: supply.1,
                category: supply.2,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: 500,
                    requiredHands: 1
                ),
                location: .onGround(
                    at: WorldPosition(
                        x: supply.3,
                        y: 0,
                        z: 0.77,
                        regionID: regionID
                    )
                ),
                customProperties: [
                    "campObjectKey": supply.0,
                    "campArea": CampObjectArea.supplies.rawValue,
                    "description": supply.4["description"] ?? ""
                ].merging(supply.4) { _, value in value }
            )

            try registry.register(object)
        }
    }

    private func registerHorse() throws -> UUID {
        if let existingHorse = registry.objects.values.first(where: {
            $0.customProperties["campObjectKey"] == "camp_horse"
        }) {
            return existingHorse.id
        }

        let horse = WorldObject(
            name: "Cavallo dell'accampamento",
            category: .other,
            location: .onGround(
                at: WorldPosition(
                    x: 0.22,
                    y: 0,
                    z: 0.49,
                    regionID: regionID
                )
            ),
            customProperties: [
                "campObjectKey": "camp_horse",
                "campArea": CampObjectArea.horse.rawValue,
                "horseFeed": "70",
                "horseWater": "70",
                "horseCondition": "100",
                "horseCoat": "68",
                "horseHooves": "72",
                "horseTack": "90",
                "horseTrust": "60"
            ]
        )

        try registry.register(horse)
        return horse.id
    }

    private func registerSaddlebags(for horseID: UUID) throws {
        let saddlebags: [(String, String)] = [
            ("left_saddlebag", "Bisaccia sinistra"),
            ("right_saddlebag", "Bisaccia destra")
        ]

        for saddlebag in saddlebags {
            if var existing = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == saddlebag.0
            }) {
                existing.customProperties["containerType"] = "saddlebag"
                existing.customProperties["storageClass"] = "saddlebag"
                existing.customProperties["compartmentCount"] = "1"
                existing.customProperties["capacityMassGrams"] = "20000"
                existing.customProperties["capacityVolumeMilliliters"] = "25000"
                existing.customProperties["description"] =
                    "Una bisaccia fissata alla sella del cavallo, con spazio unico e capienza limitata."
                try registry.update(existing)
                continue
            }

            let object = WorldObject(
                name: saddlebag.1,
                category: .container,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: 900,
                    volumeInMilliliters: 25_000,
                    requiredHands: 0
                ),
                location: .attached(to: horseID, at: saddlebag.0),
                customProperties: [
                    "campObjectKey": saddlebag.0,
                    "containerType": "saddlebag",
                    "storageClass": "saddlebag",
                    "compartmentCount": "1",
                    "capacityMassGrams": "20000",
                    "capacityVolumeMilliliters": "25000",
                    "description": "Una bisaccia fissata alla sella del cavallo, con spazio unico e capienza limitata."
                ]
            )

            try registry.register(object)
        }
    }

    private func registerStarterHorseFeed() throws {
        guard !registry.objects.values.contains(where: {
            $0.customProperties["campObjectKey"] == "starter_horse_oats"
        }), let saddlebag = object(withCampObjectKey: "left_saddlebag") else { return }
        try registry.register(WorldObject(
            name: "Avena per il cavallo", category: .food,
            physicalProperties: .init(massInGrams: 650, volumeInMilliliters: 900, requiredHands: 1),
            location: .inside(saddlebag.id),
            customProperties: [
                "campObjectKey": "starter_horse_oats", "storageCompartment": "unico",
                "horseFeedUnits": "32", "calories": "300",
                "description": "Una razione d’avena asciutta custodita nella bisaccia del cavallo."
            ]
        ))
    }

    private func registerHorseSaddle(for horseID: UUID) throws {
        let properties = [
            "campObjectKey": "horse_saddle",
            "objectID": WorldObjectCatalogID.saddle.rawValue,
            "containerType": "horseSaddle",
            "storageClass": "horseSaddle",
            "compartmentCount": "1",
            "capacityMassGrams": "20000",
            "capacityVolumeMilliliters": "30000",
            "description": "La sella del cavallo comprende uno spazio per trasportare la tenda."
        ]

        if var saddle = registry.objects.values.first(where: {
            $0.customProperties["campObjectKey"] == "horse_saddle" && !$0.isDestroyed
        }) {
            saddle.category = .container
            saddle.customProperties.merge(properties) { _, value in value }
            try registry.update(saddle)
            return
        }

        try registry.register(
            WorldObject(
                name: "Sella",
                category: .container,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: 4_000,
                    volumeInMilliliters: 30_000
                ),
                location: .attached(to: horseID, at: "saddle"),
                customProperties: properties
            )
        )
    }

    // MARK: - Tenda e cassa

    private func registerCampTent() throws {
        if registry.objects.values.contains(where: {
            $0.customProperties["campObjectKey"] == "camp_tent" && !$0.isDestroyed
        }) {
            return
        }

        guard let saddle = object(withCampObjectKey: "horse_saddle") else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        try registry.register(
            WorldObject(
                name: "Tenda",
                category: .furniture,
                physicalProperties: WorldObjectPhysicalProperties(
                    massInGrams: 8_000,
                    volumeInMilliliters: 25_000,
                    requiredHands: 2
                ),
                location: .inside(saddle.id),
                customProperties: [
                    "campObjectKey": "camp_tent",
                    "objectID": WorldObjectCatalogID.tent.rawValue,
                    "description": "La tenda dell'accampamento, ripiegabile e trasportabile a cavallo."
                ]
            )
        )
    }

    private func registerTentChest() throws {
        let chestProperties = [
            "campObjectKey": "tent_chest",
            "containerType": "tentChest",
            "storageClass": "tentChest",
            "storageCapacity": "1",
            "compartmentCount": "1",
            "capacityMassGrams": "12000",
            "capacityVolumeMilliliters": "30000",
            "description":
                "Un baule da viaggio per abiti, armi, munizioni e altri oggetti personali. Non contiene cibo o bevande."
        ]

        if var existing = registry.objects.values.first(where: {
            $0.customProperties["campObjectKey"] == "tent_chest"
        }) {
            existing.category = .container
            existing.customProperties.merge(chestProperties) { _, value in value }
            try registry.update(existing)
            return
        }

        let chest = WorldObject(
            name: "Baule della tenda",
            category: .container,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 4_500,
                volumeInMilliliters: 30_000,
                requiredHands: 0
            ),
            location: .onGround(
                at: WorldPosition(
                    x: 0.70,
                    y: 0,
                    z: 0.72,
                    regionID: regionID
                )),
            customProperties: chestProperties
        )

        try registry.register(chest)
    }

    var horseObjectID: UUID? {
        registry.allObjects().first {
            $0.customProperties["campObjectKey"] == "camp_horse"
        }?.id
    }

    var horseStatus: (feed: Double, water: Double, condition: Double) {
        guard
            let horse = registry.allObjects().first(where: {
                $0.customProperties["campObjectKey"] == "camp_horse"
            })
        else {
            return (0, 0, 0)
        }

        return (
            Double(horse.customProperties["horseFeed"] ?? "") ?? 0,
            Double(horse.customProperties["horseWater"] ?? "") ?? 0,
            Double(horse.customProperties["horseCondition"] ?? "") ?? 0
        )
    }

    var horseCareStatus: HorseCareStatus {
        let values = horseStatus
        let horse = object(withCampObjectKey: "camp_horse")
        return HorseCareStatus(
            feed: values.feed, water: values.water, condition: values.condition,
            coat: Double(horse?.customProperties["horseCoat"] ?? "") ?? 68,
            hooves: Double(horse?.customProperties["horseHooves"] ?? "") ?? 72,
            tack: Double(horse?.customProperties["horseTack"] ?? "") ?? 90,
            trust: Double(horse?.customProperties["horseTrust"] ?? "") ?? 60
        )
    }

    var horseFeedSupplies: [WorldObject] {
        registry.allObjects().filter { item in
            guard !item.isDestroyed,
                (Double(item.customProperties["horseFeedUnits"] ?? "") ?? 0) > 0 else { return false }
            return isCarried(item)
                || (item.location.kind == .onGround && item.customProperties["campArea"] == CampObjectArea.supplies.rawValue)
        }
    }

    var horseWaterSupplies: [WorldObject] {
        inventoryObjects().filter {
            (Double($0.customProperties["waterMilliliters"] ?? "") ?? 0) > 0
        }
    }

    var horseSaddlebags: [WorldObject] {
        ["left_saddlebag", "right_saddlebag"].compactMap(object(withCampObjectKey:))
    }

    func improveHorseCare(_ improvement: HorseCareImprovement) throws {
        guard var horse = object(withCampObjectKey: "camp_horse") else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        func value(_ key: String, fallback: Double) -> Double {
            Double(horse.customProperties[key] ?? "") ?? fallback
        }
        switch improvement {
        case .coat:
            horse.customProperties["horseCoat"] = String(min(100, value("horseCoat", fallback: 68) + 10))
            horse.customProperties["horseCondition"] = String(min(100, value("horseCondition", fallback: 100) + 0.5))
        case .mane:
            horse.customProperties["horseCoat"] = String(min(100, value("horseCoat", fallback: 68) + 7))
        case .hoof:
            horse.customProperties["horseHooves"] = String(min(100, value("horseHooves", fallback: 72) + 12))
            horse.customProperties["horseCondition"] = String(min(100, value("horseCondition", fallback: 100) + 1))
        case .tack:
            horse.customProperties["horseTack"] = String(min(100, value("horseTack", fallback: 90) + 12))
        case .calm:
            horse.customProperties["horseTrust"] = String(min(100, value("horseTrust", fallback: 60) + 8))
        case .rest:
            horse.customProperties["horseTrust"] = String(min(100, value("horseTrust", fallback: 60) + 6))
            horse.customProperties["horseCondition"] = String(min(100, value("horseCondition", fallback: 100) + 5))
        }
        try registry.update(horse)
    }

    // MARK: - Consumo delle provviste

    func consumeProvision(
        objectID: UUID,
        for use: CampProvisionUse
    ) throws -> CampProvisionNutrition {
        guard var object = registry.object(withID: objectID),
            !object.isDestroyed,
            isInventoryLocation(object.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let nutrition = CampProvisionNutrition(
            calories: Double(object.customProperties["calories"] ?? "") ?? 0,
            waterMilliliters: Double(object.customProperties["waterMilliliters"] ?? "") ?? 0,
            horseFeedUnits: Double(object.customProperties["horseFeedUnits"] ?? "") ?? 0
        )

        let isValidUse: Bool
        switch use {
        case .food:
            isValidUse = object.category == .food && nutrition.calories > 0
        case .water:
            isValidUse =
                nutrition.waterMilliliters > 0 && object.location.kind == .insideContainer
                && object.location.parentObjectID == equippedWaterskin?.id
        }

        guard isValidUse else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if use == .water {
            let consumedWater = min(250, nutrition.waterMilliliters)
            let remainingWater = nutrition.waterMilliliters - consumedWater
            if remainingWater > 0 {
                setWaterAmount(remainingWater, in: &object)
                try registry.update(object)
            } else {
                try registry.markAsDestroyed(object.id)
            }
            return CampProvisionNutrition(
                calories: 0,
                waterMilliliters: consumedWater,
                horseFeedUnits: 0
            )
        }

        try registry.markAsDestroyed(object.id)
        characterController.releaseConsumedObject(object.id)
        return nutrition
    }

    // MARK: - Cura del cavallo

    func careForHorse(using objectID: UUID, targeting targetID: UUID) throws {
        guard var supply = registry.object(withID: objectID),
            !supply.isDestroyed,
            (isInventoryLocation(supply.location.kind)
                || (supply.location.kind == .onGround && supply.customProperties["campArea"] == CampObjectArea.supplies.rawValue)),
            supply.customProperties["horseFeedUnits"] != nil,
            let horse = registry.object(withID: targetID),
            horse.customProperties["campObjectKey"] == "camp_horse",
            !horse.isDestroyed
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let feedAmount = Double(supply.customProperties["horseFeedUnits"] ?? "") ?? 0
        guard feedAmount > 0 else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        var updatedHorse = horse
        let currentFeed = Double(horse.customProperties["horseFeed"] ?? "") ?? 0
        updatedHorse.customProperties["horseFeed"] = String(min(100, currentFeed + feedAmount))
        updatedHorse.customProperties["horseCondition"] = String(
            min(100, (Double(horse.customProperties["horseCondition"] ?? "") ?? 100) + 2)
        )

        supply.isDestroyed = true
        supply.condition = 0
        try registry.commit(adding: [], updating: [updatedHorse, supply])
        characterController.releaseConsumedObject(supply.id)
    }

    func waterHorse(using objectID: UUID, targeting targetID: UUID) throws {
        guard var supply = registry.object(withID: objectID),
            !supply.isDestroyed,
            isInventoryLocation(supply.location.kind),
            supply.customProperties["waterMilliliters"] != nil,
            let horse = registry.object(withID: targetID),
            horse.customProperties["campObjectKey"] == "camp_horse",
            !horse.isDestroyed
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let waterAmount = Double(supply.customProperties["waterMilliliters"] ?? "") ?? 0
        guard waterAmount > 0 else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        var updatedHorse = horse
        let currentWater = Double(horse.customProperties["horseWater"] ?? "") ?? 0
        let neededWater = max(0, (100 - currentWater) * 10)
        let transferredWater = min(waterAmount, neededWater)
        guard transferredWater > 0 else { throw CampWorldInteractionError.objectNotAvailable }
        updatedHorse.customProperties["horseWater"] = String(min(100, currentWater + transferredWater / 10))
        updatedHorse.customProperties["horseCondition"] = String(
            min(100, (Double(horse.customProperties["horseCondition"] ?? "") ?? 100) + 1)
        )

        let remainingWater = waterAmount - transferredWater
        if remainingWater > 0 {
            setWaterAmount(remainingWater, in: &supply)
        } else {
            supply.isDestroyed = true
            supply.condition = 0
        }
        try registry.commit(adding: [], updating: [updatedHorse, supply])
        characterController.releaseConsumedObject(supply.id)
    }

    func advanceHorse(hours: Double) throws {
        guard hours.isFinite, hours > 0,
            var horse = registry.objects.values.first(where: {
                $0.customProperties["campObjectKey"] == "camp_horse" && !$0.isDestroyed
            })
        else {
            return
        }

        let initialFeed = Double(horse.customProperties["horseFeed"] ?? "") ?? 0
        let initialWater = Double(horse.customProperties["horseWater"] ?? "") ?? 0
        let feed = max(0, initialFeed - hours * 2)
        let water = max(0, initialWater - hours * 4)
        let hoofCare = Double(horse.customProperties["horseHooves"] ?? "") ?? 72
        let tackCare = Double(horse.customProperties["horseTack"] ?? "") ?? 90

        // Una sosta lunga deve avere lo stesso effetto di più soste consecutive.
        func hoursBelow(_ threshold: Double, initial: Double, rate: Double) -> Double {
            max(0, hours - max(0, initial - threshold) / rate)
        }
        let shortage = max(hoursBelow(20, initial: initialFeed, rate: 2),
                           hoursBelow(20, initial: initialWater, rate: 4))
        let conditionLoss = 2 * shortage
            + hoursBelow(20, initial: hoofCare, rate: 0.06)
            + hoursBelow(15, initial: tackCare, rate: 0.03)
        let condition = max(
            0,
            (Double(horse.customProperties["horseCondition"] ?? "") ?? 100) - conditionLoss
        )

        horse.customProperties["horseFeed"] = String(feed)
        horse.customProperties["horseWater"] = String(water)
        horse.customProperties["horseCondition"] = String(condition)
        horse.customProperties["horseCoat"] = String(max(0, (Double(horse.customProperties["horseCoat"] ?? "") ?? 68) - hours * 0.12))
        horse.customProperties["horseHooves"] = String(max(0, (Double(horse.customProperties["horseHooves"] ?? "") ?? 72) - hours * 0.06))
        horse.customProperties["horseTack"] = String(max(0, (Double(horse.customProperties["horseTack"] ?? "") ?? 90) - hours * 0.03))
        horse.customProperties["horseTrust"] = String(max(0, (Double(horse.customProperties["horseTrust"] ?? "") ?? 60) - hours * 0.02))
        try registry.update(horse)
    }

    func tendHorse() throws {
        guard
            var horse = registry.allObjects().first(where: {
                $0.customProperties["campObjectKey"] == "camp_horse"
            })
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let condition = Double(horse.customProperties["horseCondition"] ?? "") ?? 100
        horse.customProperties["horseCondition"] = String(min(100, condition + 3))
        try registry.update(horse)
    }

    // MARK: - Pentola e otre

    private let potHotspotFlag = "depositedAtPotHotspot"

    func potHotspotObjects() -> [WorldObject] {
        registry.allObjects()
            .filter {
                !$0.isDestroyed && $0.location.kind == .onGround && $0.customProperties[potHotspotFlag] == "true"
            }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    func inventoryObjectsForPot() -> [WorldObject] {
        inventoryObjects().filter { object in
            object.category == .food || object.customProperties["campObjectKey"] == "hunted_meat"
                || (Double(object.customProperties["waterMilliliters"] ?? "") ?? 0) > 0
        }
    }

    var equippedWaterskin: WorldObject? {
        registry.allObjects().first { waterskin in
            guard !waterskin.isDestroyed,
                waterskin.isWaterVessel
            else {
                return false
            }

            if waterskin.location.kind == .onBody {
                return true
            }

            guard waterskin.location.kind == .insideContainer,
                waterskin.customProperties["storageCompartment"] == "gancio",
                let beltID = waterskin.location.parentObjectID,
                let belt = registry.object(withID: beltID),
                !belt.isDestroyed,
                belt.location.kind == .onBody,
                belt.customProperties["storageClass"] == "belt"
            else {
                return false
            }

            return InventoryStorageSlots.canStore(waterskin, in: belt, compartment: "gancio")
        }
    }

    var waterskinWaterObject: WorldObject? {
        guard let waterskin = equippedWaterskin else { return nil }
        return registry.allObjects().first {
            !$0.isDestroyed && $0.location.kind == .insideContainer && $0.location.parentObjectID == waterskin.id
                && (Double($0.customProperties["waterMilliliters"] ?? "") ?? 0) > 0
        }
    }

    var waterskinWaterMilliliters: Double {
        guard let water = waterskinWaterObject else { return 0 }
        return Double(water.customProperties["waterMilliliters"] ?? "") ?? 0
    }

    var canCollectWaterInWaterskin: Bool {
        equippedWaterskin != nil && waterskinWaterMilliliters < 1_000
    }

    func fillWaterskinFromCreek() throws {
        guard let waterskin = equippedWaterskin,
            waterskinWaterMilliliters < 1_000
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if var water = waterskinWaterObject {
            setWaterAmount(1_000, in: &water)
            try registry.update(water)
            return
        }

        let water = WorldObject(
            name: "Acqua del torrente",
            category: .drink,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 1_000,
                volumeInMilliliters: 1_000,
                requiredHands: 0
            ),
            location: .inside(waterskin.id),
            customProperties: [
                "objectID": WorldObjectCatalogID.cleanWater.rawValue,
                "campObjectKey": "clean_water",
                "campArea": CampObjectArea.supplies.rawValue,
                "waterMilliliters": "1000",
                "description": "Acqua raccolta dal torrente nell'otre. Bollila prima di berla."
            ]
        )
        try registry.register(water)
    }

    func depositInPot(objectID: UUID) throws {
        guard var object = registry.object(withID: objectID),
            !object.isDestroyed,
            isInventoryLocation(object.location.kind),
            object.category == .food || object.customProperties["campObjectKey"] == "hunted_meat"
                || (Double(object.customProperties["waterMilliliters"] ?? "") ?? 0) > 0
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if object.location.kind == .held {
            try characterController.drop(objectID: objectID)
            guard let droppedObject = registry.object(withID: objectID) else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            object = droppedObject
        }

        object.location = .onGround(
            at: WorldPosition(x: 0.60, y: 0, z: 0.76, regionID: regionID)
        )
        object.customProperties[potHotspotFlag] = "true"
        object.customProperties["campArea"] = "pot"
        object.customProperties.removeValue(forKey: "storageCompartment")
        object.customProperties.removeValue(forKey: inspectionPointKey)
        try registry.update(object)
    }

    private func setWaterAmount(_ amount: Double, in water: inout WorldObject) {
        water.customProperties["waterMilliliters"] = String(amount)
        water.physicalProperties.massInGrams = amount
        water.physicalProperties.volumeInMilliliters = amount
    }

    // Restituisce i millilitri travasati, oppure nil per gli ingredienti solidi.
    func retrieveFromPot(objectID: UUID) throws -> Double? {
        guard var source = potHotspotObjects().first(where: { $0.id == objectID }) else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if let value = source.customProperties["waterMilliliters"] {
            guard let amount = Double(value), amount > 0, amount.isFinite,
                let waterskin = equippedWaterskin, canCollectWaterInWaterskin
            else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            let current = waterskinWaterMilliliters
            // L’acqua che supera la capacità dell’otre resta nella pentola.
            let transfer = min(amount, 1_000 - current)
            if var water = waterskinWaterObject {
                setWaterAmount(current + transfer, in: &water)
                if amount > transfer {
                    setWaterAmount(amount - transfer, in: &source)
                } else {
                    source.isDestroyed = true
                    source.condition = 0
                }
                try registry.commit(adding: [], updating: [water, source])
            } else {
                // Ogni deposito proviene da un otre da un litro.
                guard amount <= transfer else { throw CampWorldInteractionError.objectNotAvailable }
                source.location = .inside(waterskin.id)
                source.customProperties.removeValue(forKey: potHotspotFlag)
                source.customProperties["campArea"] = CampObjectArea.supplies.rawValue
                setWaterAmount(amount, in: &source)
                try registry.update(source)
            }
            return transfer
        }

        if try !storeRetrievedObjectInPersonContainerIfPossible(objectID: objectID) {
            _ = try characterController.pickUp(objectID: objectID)
        }
        guard var recovered = registry.object(withID: objectID) else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        recovered.customProperties.removeValue(forKey: potHotspotFlag)
        recovered.customProperties.removeValue(forKey: "campArea")
        try registry.update(recovered)
        return nil
    }

    // MARK: - Requisiti e preparazione delle ricette

    func canCook(_ recipe: CampCookingRecipe, from objects: [WorldObject], cookingLevel: Int) -> Bool {
        guard cookingLevel >= recipe.requiredLevel else { return false }
        let waterAmount = objects.reduce(0.0) {
            $0 + (Double($1.customProperties["waterMilliliters"] ?? "") ?? 0)
        }
        guard waterAmount >= recipe.waterMilliliters else { return false }

        return ingredients(for: recipe, in: objects) != nil
    }

    private func ingredients(for recipe: CampCookingRecipe, in objects: [WorldObject]) -> [WorldObject]? {
        var selected: [WorldObject] = []
        var used = Set<UUID>()
        for key in recipe.ingredientKeys {
            guard let item = objects.first(where: {
                !$0.isDestroyed && !used.contains($0.id) && $0.customProperties["campObjectKey"] == key
            }) else { return nil }
            used.insert(item.id)
            selected.append(item)
        }
        return selected
    }

    // Ricontrolla i requisiti al momento della cottura perché il contenuto della pentola può essere cambiato.
    func cookInPot(recipeID: String, campfire: CampfireSimulation, cookingLevel: Int) throws {
        guard campfire.state.isBurning,
            let recipe = CampCookingRecipe.all.first(where: { $0.id == recipeID })
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let objects = potHotspotObjects()
        guard cookingLevel >= recipe.requiredLevel,
            let selectedIngredients = ingredients(for: recipe, in: objects)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let waterSources = objects.filter {
            (Double($0.customProperties["waterMilliliters"] ?? "") ?? 0) > 0
        }
        guard selectedIngredients.count == recipe.ingredientKeys.count,
            waterSources.reduce(
                0.0,
                {
                    $0 + (Double($1.customProperties["waterMilliliters"] ?? "") ?? 0)
                }) >= recipe.waterMilliliters
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        // Prenota lo spazio prima di consumare gli ingredienti.
        let destination = ["starter_backpack", "starter_satchel"].lazy.compactMap { key -> WorldObjectLocation? in
            guard let container = self.object(withCampObjectKey: key),
                container.location.kind == .onBody || container.location.kind == .held else { return nil }
            return try? self.rewardLocation(inContainer: key, massInGrams: 450, volumeInMilliliters: 450)
        }.first
        guard let destination else { throw CampWorldInteractionError.storageCapacityExceeded }

        let meal = WorldObject(
            name: recipe.name,
            category: .food,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 450,
                volumeInMilliliters: 450,
                requiredHands: 1
            ),
            location: destination,
            customProperties: [
                "campObjectKey": "meal_\(recipe.id)",
                "calories": String(recipe.calories),
                "description": recipe.description
            ]
        )
        var changes = selectedIngredients
        for index in changes.indices {
            changes[index].isDestroyed = true
            changes[index].condition = 0
        }

        var waterToUse = recipe.waterMilliliters
        for source in waterSources where waterToUse > 0 {
            var remainingWater = source
            let currentWater = Double(remainingWater.customProperties["waterMilliliters"] ?? "") ?? 0
            let usedWater = min(currentWater, waterToUse)
            let waterLeft = currentWater - usedWater
            waterToUse -= usedWater

            if waterLeft > 0 {
                setWaterAmount(waterLeft, in: &remainingWater)
            } else {
                remainingWater.isDestroyed = true
                remainingWater.condition = 0
            }
            changes.append(remainingWater)
        }
        try registry.commit(adding: [meal], updating: changes)
    }

    func cookProvision(objectID: UUID) throws {
        guard var object = registry.object(withID: objectID),
            !object.isDestroyed,
            object.customProperties["campObjectKey"] == "raw_meat"
                || object.customProperties["campObjectKey"] == "lake_trout"
                || object.customProperties["campObjectKey"] == "hunted_meat",
            isInventoryLocation(object.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if object.customProperties["campObjectKey"] == "lake_trout" {
            object.name = "Trota arrostita"
            object.customProperties["campObjectKey"] = "roasted_trout"
            object.customProperties["calories"] = "400"
            object.customProperties["description"] = "Trota di Widow’s Lake arrostita sulle braci."
            try registry.update(object)
            return
        }

        let isHuntedMeat = object.customProperties["campObjectKey"] == "hunted_meat"
        object.name = isHuntedMeat ? "Carne di selvaggina cotta" : "Carne cotta"
        object.customProperties["campObjectKey"] =
            isHuntedMeat
            ? "cooked_hunted_meat"
            : "cooked_meat"
        object.customProperties["calories"] = isHuntedMeat ? "1000" : "650"
        object.customProperties["description"] =
            isHuntedMeat
            ? "Carne di selvaggina cotta sul fuoco: nutriente e saporita."
            : "Carne cotta sul fuoco dell'accampamento."
        // La porzione cotta conserva il posto della porzione cruda.
        try registry.update(object)
    }

    // MARK: - Oggetti della scena

    func objects(in area: CampObjectArea) -> [WorldObject] {

        registry.allObjects()
            .filter {
                $0.customProperties["campArea"] == area.rawValue && $0.location.kind == .onGround
                    && $0.location.worldPosition?.regionID == regionID && $0.customProperties[inspectionPointKey] == nil
            }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    // MARK: - Oggetti del deposito

    func objects(in depositID: UUID) -> [WorldObject] {

        let depositIDString = depositID.uuidString

        return registry.allObjects()
            .filter {
                $0.customProperties[inspectionPointKey] == depositIDString && $0.location.kind == .onGround
            }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    // MARK: - Raccolta

    @discardableResult
    func storeGroundObjectInPersonContainerIfPossible(objectID: UUID) throws -> Bool {
        do {
            _ = try storeGroundObjectInFirstEquippedContainer(objectID: objectID)
            return true
        } catch CampWorldInteractionError.storageCapacityExceeded {
            return false
        }
    }

    @discardableResult
    func pickUp(objectID: UUID) throws -> WorldObjectHand {

        guard let object = registry.object(withID: objectID),
            !object.isDestroyed,
            object.location.kind == .onGround,
            let originalPosition = object.location.worldPosition,
            originalPosition.regionID == regionID
        else {

            throw CampWorldInteractionError.objectNotAvailable
        }

        let associatedDepositID = object.customProperties[inspectionPointKey]
            .flatMap(UUID.init(uuidString:))

        let isOriginalCampObject =
            object.customProperties["campArea"] != nil && associatedDepositID == nil

        let hand = try characterController.pickUp(objectID: objectID)

        if object.customProperties["campObjectKey"] == "camp_rifle" {
            try stowOnShoulder(objectID: objectID)
        }

        // Memorizziamo la posizione originaria quando la legna
        // viene raccolta direttamente dalla catasta.
        if isOriginalCampObject,
            var updatedObject = registry.object(withID: objectID)
        {

            updatedObject.customProperties[originXKey] =
                String(originalPosition.x)

            updatedObject.customProperties[originYKey] =
                String(originalPosition.y)

            updatedObject.customProperties[originZKey] =
                String(originalPosition.z)

            try registry.update(updatedObject)
        }

        // Se l'oggetto apparteneva a un deposito, controlliamo
        // se in quel punto rimangono altri oggetti a terra.
        if let depositID = associatedDepositID {
            try removeDepositIfEmpty(depositID)
        }

        return hand
    }

    // MARK: - Ritorno all'hotspot originario

    @discardableResult
    func dropAtOriginalWoodPosition(objectID: UUID) throws -> Bool {

        guard let object = registry.object(withID: objectID),
            object.location.kind == .held || object.location.kind == .onBody || object.location.kind == .insideContainer
        else {
            return false
        }

        let originalPosition: WorldPosition
        if let key = object.customProperties["campObjectKey"],
            let home = equipmentHome(for: key)
        {
            originalPosition = home
        } else {
            guard let x = object.customProperties[originXKey].flatMap(Double.init),
                let y = object.customProperties[originYKey].flatMap(Double.init),
                let z = object.customProperties[originZKey].flatMap(Double.init)
            else {
                return false
            }
            originalPosition = WorldPosition(x: x, y: y, z: z, regionID: regionID)
        }
        guard originalPosition.x.isFinite, originalPosition.y.isFinite, originalPosition.z.isFinite else {
            throw CampWorldInteractionError.invalidDropPosition
        }
        if object.location.kind == .held {
            try characterController.drop(objectID: objectID, at: originalPosition)
        } else {
            try registry.updateLocation(of: objectID, to: .onGround(at: originalPosition))
        }

        // Le coordinate vengono eliminate soltanto quando
        // l'oggetto è effettivamente tornato alla catasta.
        if var updatedObject = registry.object(withID: objectID) {

            updatedObject.customProperties.removeValue(forKey: originXKey)
            updatedObject.customProperties.removeValue(forKey: originYKey)
            updatedObject.customProperties.removeValue(forKey: originZKey)
            updatedObject.customProperties.removeValue(forKey: inspectionPointKey)

            try registry.update(updatedObject)
        }

        return true
    }

    // MARK: - Deposito

    func drop(objectID: UUID) throws {
        try characterController.drop(objectID: objectID)
    }

    func drawWeaponFromShoulder(objectID: UUID) throws -> WorldObjectHand {
        guard let object = registry.object(withID: objectID),
            object.category == .weapon,
            object.location.kind == .onBody,
            object.location.bodyPosition == "shoulderSling"
        else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }
        return try characterController.drawFromBody(objectID: objectID)
    }

    func stowOnShoulder(objectID: UUID) throws {
        guard registry.object(withID: objectID)?.location.kind == .held else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }
        try moveToBodySlot(objectID: objectID, slot: "shoulderSling")
    }

    // MARK: - Alloggiamenti e capacità dei contenitori

    func storeGroundObjectInFirstEquippedContainer(objectID: UUID) throws -> WorldObject {
        guard let object = registry.object(withID: objectID),
            object.location.kind == .onGround
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if object.customProperties["campObjectKey"] == "camp_rifle" {
            guard !registry.allObjects().contains(where: { $0.location.bodyPosition == "shoulderSling" })
            else { throw CampWorldInteractionError.storageCapacityExceeded }
            try registry.updateLocation(of: objectID, to: .onBody("shoulderSling"))
            if let deposit = object.customProperties[inspectionPointKey].flatMap(UUID.init(uuidString:)) {
                try removeDepositIfEmpty(deposit)
            }
            guard let carried = registry.object(withID: objectID) else {
                throw CampWorldInteractionError.objectNotAvailable
            }
            return carried
        }

        let eligibleContainers = registry.allObjects()
            .filter { container in
                guard container.category == .container,
                    !container.isDestroyed,
                    canContainObjects(container)
                else { return false }
                return
                    (container.customProperties["containerType"] == "backpack"
                    || container.customProperties["storageClass"] == "backpack"
                    || container.customProperties["containerType"] == "satchel"
                    || container.customProperties["storageClass"] == "satchel") && container.location.kind == .onBody
            }
            .sorted { lhs, rhs in
                let lhsRank = lhs.customProperties["containerType"] == "backpack" ? 0 : 1
                let rhsRank = rhs.customProperties["containerType"] == "backpack" ? 0 : 1
                return lhsRank < rhsRank
            }

        let depositID = object.customProperties[inspectionPointKey]
            .flatMap(UUID.init(uuidString:))
        let compartments = ["unico"]

        for container in eligibleContainers where InventoryStorageSlots.canStore(object, in: container) {
            for compartment in compartments where isValidCompartment(compartment, for: container) {
                do {
                    try storeInContainer(
                        objectID: objectID,
                        containerID: container.id,
                        compartment: compartment
                    )
                    if let depositID { try removeDepositIfEmpty(depositID) }
                    guard let storedObject = registry.object(withID: objectID) else {
                        throw CampWorldInteractionError.objectNotAvailable
                    }
                    return storedObject
                } catch CampWorldInteractionError.storageCapacityExceeded {
                    continue
                }
            }
        }

        throw CampWorldInteractionError.storageCapacityExceeded
    }

    func requiresEmptySlot(_ container: WorldObject) -> Bool {
        let storageClass = container.customProperties["storageClass"] ?? ""
        return container.isWaterVessel || ["shirtPocket", "coatPocket", "jeansPocket", "bootStorage", "holster", "belt"].contains(storageClass)
            || InventoryStorageSlots.magazine(for: container) != nil
    }

    func availableInventorySlots(for item: WorldObject, in container: WorldObject) -> [InventoryStorageSlot] {
        guard !item.isDestroyed, !container.isDestroyed, isCarried(container),
            canContainObjects(container), !isDescendant(container.id, of: item.id),
            item.id != container.id else { return [] }
        let occupied = requiresEmptySlot(container) ? registry.objects(in: container.id).filter {
            !$0.isDestroyed && $0.id != item.id
        } : []
        return InventoryStorageSlots.slots(for: container).filter { slot in
            InventoryStorageSlots.canStore(item, in: container, compartment: slot.id)
                && !(item.location.parentObjectID == container.id
                    && InventoryStorageSlots.compartment(of: item, in: container) == slot.id)
                && !occupied.contains { InventoryStorageSlots.compartment(of: $0, in: container) == slot.id }
        }
    }

    // Le unità restano distinte nel registro. Il gruppo viene salvato in una sola scrittura.
    func transferUnits(_ units: [WorldObject], to destination: WorldObject, slot: String) throws {
        guard let first = units.first, first.location.kind == .insideContainer,
            let sourceID = first.location.parentObjectID, sourceID != destination.id,
            let container = registry.object(withID: destination.id), !container.isDestroyed,
            canContainObjects(container), isCarried(container) || container.customProperties["campObjectKey"] == "tent_chest",
            isCarried(first) || registry.object(withID: sourceID)?.customProperties["campObjectKey"] == "tent_chest",
            units.allSatisfy({ unit in
                registry.object(withID: unit.id) == unit && !unit.isDestroyed && unit.quantity == 1
                    && unit.location == first.location && unit.category == first.category
                    && unit.name == first.name && unit.physicalProperties == first.physicalProperties
                    && !isDescendant(container.id, of: unit.id) && container.id != unit.id
                    && InventoryStorageSlots.slots(for: unit).isEmpty
            })
        else { throw CampWorldInteractionError.objectNotAvailable }

        let contents = registry.objects(in: container.id)
        let magazine = InventoryStorageSlots.magazine(for: container) != nil
        let available = InventoryStorageSlots.slots(for: container).filter { candidate in
            (magazine || candidate.id == slot) && (!requiresEmptySlot(container) || !contents.contains {
                InventoryStorageSlots.compartment(of: $0, in: container) == candidate.id
            })
        }
        guard !available.isEmpty, !requiresEmptySlot(container) || units.count <= available.count else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }
        var changes: [WorldObject] = []
        for (index, unit) in units.enumerated() {
            let target = available[magazine ? index : 0].id
            guard InventoryStorageSlots.canStore(unit, in: container, compartment: target) else {
                throw CampWorldInteractionError.storageSlotUnavailable
            }
            var changed = unit
            changed.location = .inside(container.id)
            changed.customProperties["storageCompartment"] = target
            changes.append(changed)
        }
        try checkStorageCapacity(moving: units, into: container, contents: contents)
        try registry.commit(adding: [], updating: changes)
    }

    func storeInContainer(
        objectID: UUID,
        containerID: UUID,
        compartment: String
    ) throws {
        guard var object = registry.object(withID: objectID),
            !object.isDestroyed,
            isInventoryLocation(object.location.kind) || object.location.kind == .onGround,
            let container = registry.object(withID: containerID),
            !container.isDestroyed,
            canContainObjects(container)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        guard objectID != containerID,
            !isDescendant(containerID, of: objectID),
            isValidCompartment(compartment, for: container)
        else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }

        guard InventoryStorageSlots.canStore(object, in: container, compartment: compartment) else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }

        let contents = registry.objects(in: containerID)
            .filter { !$0.isDestroyed && $0.id != objectID }

        let targetSlotIsOccupied = contents.contains {
            InventoryStorageSlots.compartment(of: $0, in: container) == compartment
        }
        if targetSlotIsOccupied, requiresEmptySlot(container) {
            throw CampWorldInteractionError.storageSlotUnavailable
        }
        try checkStorageCapacity(moving: [object], into: container, contents: contents)

        let wasHeld = object.location.kind == .held
        object.location = .inside(containerID)
        object.customProperties["storageCompartment"] = compartment
        if wasHeld {
            try characterController.stow(objectID: objectID, at: object.location, compartment: compartment)
        } else {
            try registry.update(object)
        }
    }

    private func checkStorageCapacity(
        moving units: [WorldObject], into container: WorldObject, contents: [WorldObject]
    ) throws {
        guard let objectID = units.first?.id else { return }
        // Un gruppo proviene sempre dallo stesso contenitore. Solo gli oggetti singoli
        // possono avere a loro volta un contenuto da includere nella massa.
        // Verifica anche il peso degli oggetti annidati, senza contare due volte
        // il ramo spostato se la destinazione è già un suo antenato.
        let objects = registry.allObjects().filter { !$0.isDestroyed }
        let moving = units.count > 1 ? units : objects.filter { isDescendant($0.id, of: objectID) || $0.id == objectID }
        let movedMass = moving
            .reduce(0.0) { $0 + ($1.physicalProperties.massInGrams ?? 0) * Double($1.quantity) }
        var ancestor: WorldObject? = container
        var visited = Set<UUID>()
        while let current = ancestor, visited.insert(current.id).inserted {
            if let limit = Double(current.customProperties["capacityMassGrams"] ?? ""),
                !isDescendant(objectID, of: current.id)
            {
                let mass = objects.filter { isDescendant($0.id, of: current.id) }
                    .reduce(0.0) { $0 + ($1.physicalProperties.massInGrams ?? 0) * Double($1.quantity) }
                guard mass + movedMass <= limit else { throw CampWorldInteractionError.storageCapacityExceeded }
            }
            ancestor = current.location.parentObjectID.flatMap { registry.object(withID: $0) }
        }
        let volume = (contents + units).reduce(0.0) {
            $0 + ($1.physicalProperties.volumeInMilliliters ?? 0) * Double($1.quantity)
        }
        guard volume <= (Double(container.customProperties["capacityVolumeMilliliters"] ?? "") ?? .infinity) else {
            throw CampWorldInteractionError.storageCapacityExceeded
        }

    }

    func removeClothingFromBody(objectID: UUID, into containerID: UUID) throws {
        guard let item = registry.object(withID: objectID),
            item.location.kind == .onBody,
            InventoryStorageSlots.bodySlot(for: item) != nil,
            let container = registry.object(withID: containerID),
            let slot = InventoryStorageSlots.slots(for: container).first
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        // Le tasche e gli agganci seguono il proprietario, anche quando viene riposto.
        try storeInContainer(objectID: objectID, containerID: containerID, compartment: slot.id)
    }

    func moveToBodySlot(objectID: UUID, slot: String) throws {
        guard let object = registry.object(withID: objectID),
            !object.isDestroyed, isInventoryLocation(object.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if ["holster", "shirtPocket", "coatPocket", "jeansPocket", "bootStorage", "belt"].contains(slot) {
            for container in registry.allObjects()
            where !container.isDestroyed && container.customProperties["storageClass"] == slot {
                let parent = container.location.parentObjectID.flatMap { registry.object(withID: $0) }
                guard
                    container.location.kind == .onBody
                        || (slot == "holster" && parent?.location.kind == .onBody
                            && parent?.customProperties["storageClass"] == "belt")
                else { continue }
                let contents = registry.objects(in: container.id)
                for target in InventoryStorageSlots.slots(for: container) {
                    guard InventoryStorageSlots.canStore(object, in: container, compartment: target.id),
                        !contents.contains(where: {
                            !$0.isDestroyed && $0.id != objectID
                                && InventoryStorageSlots.compartment(of: $0, in: container) == target.id
                        })
                    else { continue }
                    try storeInContainer(objectID: objectID, containerID: container.id, compartment: target.id)
                    return
                }
            }
            throw CampWorldInteractionError.storageSlotUnavailable
        }

        let shoulder = slot == "shoulderSling"
        guard shoulder ? InventoryStorageSlots.equipmentDestination(for: object) == slot : InventoryStorageSlots.bodySlot(for: object) == slot else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }
        let occupied = registry.allObjects().contains {
            !$0.isDestroyed && $0.id != objectID && $0.location.kind == .onBody && $0.location.bodyPosition == slot
                && (shoulder || $0.customProperties["equipmentLayer"] == object.customProperties["equipmentLayer"])
        }
        guard !occupied else { throw CampWorldInteractionError.storageSlotUnavailable }

        if object.location.kind == .held {
            try characterController.stow(objectID: objectID, at: .onBody(slot))
        } else {
            try registry.updateLocation(of: objectID, to: .onBody(slot))
        }
    }

    @discardableResult
    func storeRetrievedObjectInPersonContainerIfPossible(objectID: UUID) throws -> Bool {
        guard let object = registry.object(withID: objectID),
            object.location.kind == .insideContainer
                || (object.location.kind == .onGround && object.customProperties[potHotspotFlag] == "true")
        else {
            return false
        }

        let containers = registry.allObjects().filter {
            !$0.isDestroyed && $0.category == .container && $0.location.kind == .onBody
                && ["backpack", "satchel"].contains(
                    $0.customProperties["storageClass"] ?? $0.customProperties["containerType"] ?? ""
                )
        }
        for container in containers {
            for compartment in InventoryStorageSlots.slots(for: container).map(\.id) {
                do {
                    try storeInContainer(objectID: objectID, containerID: container.id, compartment: compartment)
                    return true
                } catch {
                    continue
                }
            }
        }
        return false
    }

    func retrieveFromContainer(objectID: UUID, in hand: WorldObjectHand? = nil) throws -> WorldObjectHand? {
        guard let object = registry.object(withID: objectID),
            !object.isDestroyed,
            object.location.kind == .insideContainer,
            let parentID = object.location.parentObjectID,
            let parent = registry.object(withID: parentID),
            !parent.isDestroyed
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        // Il recupero deve trasferire davvero l'oggetto nelle mani. In precedenza
        // veniva reinserito nello zaino equipaggiato, rendendo impossibile usarlo.
        return try characterController.retrieve(objectID: objectID, in: hand)
    }

    func moveObjectToHand(objectID: UUID, hand: WorldObjectHand) throws {
        guard let object = registry.object(withID: objectID), !object.isDestroyed else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        switch object.location.kind {
        case .insideContainer:
            _ = try retrieveFromContainer(objectID: objectID, in: hand)
        case .onBody:
            _ = try characterController.drawFromBody(objectID: objectID, in: hand)
        case .held:
            try characterController.changeHand(objectID: objectID, to: hand)
        default:
            throw CampWorldInteractionError.objectNotAvailable
        }
    }

    private func isValidCompartment(
        _ compartment: String,
        for container: WorldObject
    ) -> Bool {
        InventoryStorageSlots.slots(for: container).contains { $0.id == compartment }
    }

    private func isDescendant(_ possibleDescendantID: UUID, of ancestorID: UUID) -> Bool {
        var currentID: UUID? = possibleDescendantID
        var visited = Set<UUID>()

        while let id = currentID, visited.insert(id).inserted {
            guard let object = registry.object(withID: id) else {
                return false
            }

            if object.location.parentObjectID == ancestorID {
                return true
            }

            currentID = object.location.parentObjectID
        }

        return false
    }

    private func canContainObjects(_ object: WorldObject) -> Bool {
        let storageClass = object.customProperties["storageClass"]
        return object.category == .container || InventoryStorageSlots.magazine(for: object) != nil
            || ["holster", "shirtPocket", "coatPocket", "jeansPocket", "bootStorage", "belt"].contains(storageClass)
    }

    private func isCompatible(object: WorldObject, with container: WorldObject) -> Bool {
        InventoryStorageSlots.canStore(object, in: container)
    }

    // MARK: - Deposito nelle provviste

    func depositInSupplies(objectID: UUID) throws {
        guard let object = registry.object(withID: objectID),
            !object.isDestroyed,
            isInventoryLocation(object.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        guard !object.isLooseWater, object.category == .food || object.category == .drink else {
            throw CampWorldInteractionError.objectNotSupply
        }

        let suppliesPosition = WorldPosition(
            x: 0.82,
            y: 0,
            z: 0.77,
            regionID: regionID
        )

        if object.location.kind == .held {
            try characterController.drop(objectID: objectID, at: suppliesPosition)
        } else {
            try registry.updateLocation(
                of: objectID,
                to: .onGround(at: suppliesPosition)
            )
        }

        guard var updatedObject = registry.object(withID: objectID) else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        updatedObject.customProperties["campArea"] = CampObjectArea.supplies.rawValue
        updatedObject.customProperties.removeValue(forKey: inspectionPointKey)
        updatedObject.customProperties.removeValue(forKey: originXKey)
        updatedObject.customProperties.removeValue(forKey: originYKey)
        updatedObject.customProperties.removeValue(forKey: originZKey)
        try registry.update(updatedObject)
    }

    // MARK: - Deposito nel punto scelto

    func drop(
        objectID: UUID,
        at worldPosition: WorldPosition,
        scenePosition: WorldScenePosition
    ) throws {

        guard worldPosition.regionID == regionID,
            worldPosition.x.isFinite,
            worldPosition.y.isFinite,
            worldPosition.z.isFinite,
            scenePosition.isValid
        else {

            throw CampWorldInteractionError.invalidDropPosition
        }

        guard registry.object(withID: objectID) != nil else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let depositPoint = try inspectionPointService.createPlayerDeposit(
            in: sceneID,
            at: scenePosition
        )

        try characterController.drop(
            objectID: objectID,
            at: worldPosition
        )

        guard var updatedObject = registry.object(withID: objectID) else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        updatedObject.customProperties[inspectionPointKey] =
            depositPoint.id.uuidString

        // IMPORTANTE:
        // Non cancelliamo le coordinate originarie.
        // L'oggetto conserva la memoria della catasta anche
        // quando viene depositato manualmente sulla scena.
        //
        // In questo modo, quando verrà raccolto nuovamente,
        // potrà ancora essere riportato alla posizione originale.

        try registry.update(updatedObject)
    }

    // MARK: - Ricompense dei punti di svago

    @discardableResult
    func grantHuntingReward(quantity: Int) throws -> WorldObject {
        guard quantity > 0 else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let totalMass = Double(quantity) * 900
        let totalVolume = Double(quantity) * 900
        let reward = WorldObject(
            name: "Carne di selvaggina",
            category: .food,
            quantity: quantity,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 900,
                volumeInMilliliters: 900,
                requiredHands: 1
            ),
            location: try rewardLocation(
                inContainer: "starter_satchel",
                massInGrams: totalMass,
                volumeInMilliliters: totalVolume
            ),
            customProperties: [
                "storageCompartment": "unico",
                "campObjectKey": "hunted_meat",
                "campArea": CampObjectArea.supplies.rawValue,
                "calories": "900",
                "description": "Carne ottenuta durante una battuta di caccia.",
                originXKey: "0.78",
                originYKey: "0",
                originZKey: "0.77"
            ]
        )

        try registry.register(reward)
        return registry.object(withID: reward.id) ?? reward
    }

    @discardableResult
    func grantWoodcuttingReward() throws -> [WorldObject] {
        let log = WorldObject(
            name: "Ciocco di legno",
            category: .material,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 3_000,
                volumeInMilliliters: 8_000,
                requiredHands: 2
            ),
            location: .onGround(
                at: WorldPosition(
                    x: 0.18,
                    y: 0,
                    z: 0.77,
                    regionID: regionID
                )),
            customProperties: [
                "objectID": WorldObjectCatalogID.woodLog.rawValue,
                "storageCompartment": "unico",
                "campObjectKey": "wood_log",
                "campArea": CampObjectArea.wood.rawValue,
                "description":
                    "Un ciocco raccolto nel bosco. Taglialo con l'accetta per ottenere due unità di legna tagliata."
            ]
        )
        let dryLeaves = WorldObject(
            name: "Foglie secche",
            category: .material,
            physicalProperties: WorldObjectPhysicalProperties(
                massInGrams: 150,
                volumeInMilliliters: 900,
                requiredHands: 1
            ),
            location: .onGround(
                at: WorldPosition(
                    x: 0.18,
                    y: 0,
                    z: 0.77,
                    regionID: regionID
                )),
            customProperties: [
                "objectID": WorldObjectCatalogID.dryLeaves.rawValue,
                "storageCompartment": "unico",
                "campObjectKey": "dry_leaves",
                "campArea": CampObjectArea.wood.rawValue,
                "description": "Foglie asciutte usate come esca per accendere il fuoco."
            ]
        )
        try registry.commit(adding: [log, dryLeaves])
        return [log, dryLeaves]
    }

    // MARK: - Catasta e taglio della legna

    func woodLogsInWoodHotspot() -> [WorldObject] {
        objects(in: .wood).filter {
            $0.customProperties["campObjectKey"] == "wood_log"
        }
    }

    func depositWoodLogInWoodHotspot(objectID: UUID) throws {
        guard let log = registry.object(withID: objectID),
            !log.isDestroyed,
            log.customProperties["campObjectKey"] == "wood_log",
            isInventoryLocation(log.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if log.location.kind == .held {
            try characterController.drop(objectID: objectID)
        }

        try registry.updateLocation(
            of: objectID,
            to: .onGround(at: WorldPosition(x: 0.18, y: 0, z: 0.77, regionID: regionID))
        )

        guard var depositedLog = registry.object(withID: objectID) else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        depositedLog.customProperties["campArea"] = CampObjectArea.wood.rawValue
        depositedLog.customProperties.removeValue(forKey: inspectionPointKey)
        depositedLog.customProperties.removeValue(forKey: "storageCompartment")
        depositedLog.customProperties[originXKey] = "0.18"
        depositedLog.customProperties[originYKey] = "0"
        depositedLog.customProperties[originZKey] = "0.77"
        try registry.update(depositedLog)
    }

    func completeWoodcuttingMinigame(logID: UUID, using axeID: UUID) throws -> WorldObject {
        guard var log = registry.object(withID: logID),
            !log.isDestroyed,
            log.customProperties["campObjectKey"] == "wood_log",
            log.location.kind == .onGround,
            log.customProperties["campArea"] == CampObjectArea.wood.rawValue,
            log.customProperties[inspectionPointKey] == nil,
            let axe = registry.object(withID: axeID),
            !axe.isDestroyed,
            axe.customProperties["campObjectKey"] == "camp_axe",
            isInventoryLocation(axe.location.kind)
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        log.name = "Legna tagliata"
        log.category = .material
        log.quantity = 2
        log.physicalProperties = WorldObjectPhysicalProperties(
            massInGrams: 600,
            volumeInMilliliters: 3_000,
            requiredHands: 1
        )
        log.customProperties["objectID"] = WorldObjectCatalogID.choppedFirewood.rawValue
        log.customProperties["campObjectKey"] = "chopped_firewood"
        log.customProperties["description"] =
            "Un pezzo di legna tagliata con l'accetta, pronto da usare come combustibile."
        try registry.update(log)
        return registry.object(withID: log.id) ?? log
    }

    private func rewardLocation(
        inContainer campObjectKey: String,
        massInGrams: Double,
        volumeInMilliliters: Double
    ) throws -> WorldObjectLocation {
        guard
            let container = registry.allObjects().first(where: {
                $0.customProperties["campObjectKey"] == campObjectKey && $0.category == .container && !$0.isDestroyed
            })
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let contents = registry.objects(in: container.id).filter { !$0.isDestroyed }
        let currentMass = registry.allObjects().filter { isDescendant($0.id, of: container.id) }.reduce(0.0) {
            $0 + (($1.physicalProperties.massInGrams ?? 0) * Double($1.quantity))
        }
        let currentVolume = contents.reduce(0) {
            $0 + (($1.physicalProperties.volumeInMilliliters ?? 0) * Double($1.quantity))
        }
        let maximumMass = Double(container.customProperties["capacityMassGrams"] ?? "") ?? .infinity
        let maximumVolume = Double(container.customProperties["capacityVolumeMilliliters"] ?? "") ?? .infinity

        guard currentMass + massInGrams <= maximumMass,
            currentVolume + volumeInMilliliters <= maximumVolume
        else {
            throw CampWorldInteractionError.storageCapacityExceeded
        }

        return .inside(container.id)
    }

    // MARK: - Pulizia dei depositi

    private func removeDepositIfEmpty(_ depositID: UUID) throws {

        let remainingObjects = objects(in: depositID)

        guard remainingObjects.isEmpty else {
            return
        }

        try inspectionPointService.removePoint(
            pointID: depositID
        )
    }

    // MARK: - Punti di ispezione

    func inspectionPoints() -> [WorldInspectionPoint] {
        inspectionPointService.points(in: sceneID)
    }

    func inspectionPoint(at position: WorldScenePosition) -> WorldInspectionPoint? {

        inspectionPointService.points(in: sceneID)
            .first { point in

                let distance = hypot(
                    point.position.x - position.x,
                    point.position.y - position.y
                )

                return distance <= point.hitRadius
            }
    }

    // MARK: - Mani del personaggio

    var availableHands: Set<WorldObjectHand> {
        characterController.availableHands
    }

    var heldObjectIDs: Set<UUID> {
        characterController.heldObjectIDs
    }

    var hasFreeHand: Bool {
        characterController.hasFreeHand
    }

    var areBothHandsFree: Bool {
        characterController.areBothHandsFree
    }

    private func isInventoryLocation(_ kind: WorldObjectLocationKind) -> Bool {
        switch kind {
        case .onBody, .held, .insideContainer, .attachedToSupport:
            return true
        case .onGround, .installed:
            return false
        }
    }

    // MARK: - Oggetti tenuti in mano

    func heldObjects() -> [WorldObject] {

        heldObjectIDs.compactMap {
            registry.object(withID: $0)
        }
        .filter { !$0.isDestroyed }
        .sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
    }

    // MARK: - Oggetti dell'inventario

    /// Restituisce solo gli oggetti nell’inventario del personaggio.
    /// Esclude gli oggetti lasciati a terra, quelli installati
    /// e gli elementi dello scenario.
    // Risali fino al proprietario effettivo, escludendo baule, sella e oggetti a terra.
    func isCarried(_ item: WorldObject) -> Bool {
        var current = item
        var visited = Set<UUID>()
        while current.location.kind == .insideContainer {
            guard visited.insert(current.id).inserted,
                let parentID = current.location.parentObjectID,
                let parent = registry.object(withID: parentID), !parent.isDestroyed
            else { return false }
            current = parent
        }
        return current.location.kind == .onBody || current.location.kind == .held
    }

    var carriedRifle: WorldObject? {
        guard let rifle = object(withCampObjectKey: "camp_rifle"), isCarried(rifle) else { return nil }
        return rifle
    }

    private var rifleRounds: [WorldObject] {
        registry.allObjects().filter {
            $0.category == .ammunition
                && WorldObjectCatalog.entry(for: $0)?.id == .rifleCartridge && isCarried($0)
        }
    }

    var rifleRoundCount: Int { rifleRounds.count }

    func huntingWait(at date: Date) -> TimeInterval {
        guard let raw = carriedRifle?.customProperties["lastHunt"],
            let start = Double(raw) else { return 0 }
        return max(0, start + 12 * 3600 - date.timeIntervalSince1970)
    }

    func recordHunt(at date: Date) throws {
        guard var rifle = carriedRifle, huntingWait(at: date) == 0 else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        rifle.customProperties["lastHunt"] = String(date.timeIntervalSince1970)
        try registry.update(rifle)
    }

    func loadRifle() throws -> Int {
        guard let rifle = carriedRifle else { throw CampWorldInteractionError.objectNotAvailable }
        let rounds = rifleRounds
        guard !rounds.isEmpty else { throw CampWorldInteractionError.noRifleAmmunition }
        let loaded = rounds.filter { $0.location.parentObjectID == rifle.id }
        let occupied = Set(loaded.compactMap { $0.customProperties["storageCompartment"] })
        let empty = InventoryStorageSlots.slots(for: rifle).filter { !occupied.contains($0.id) }
        let reserve = rounds.filter { $0.location.parentObjectID != rifle.id }
        for (slot, round) in zip(empty, reserve) {
            try storeInContainer(objectID: round.id, containerID: rifle.id, compartment: slot.id)
        }
        return loaded.count + min(empty.count, reserve.count)
    }

    func fireRifle() throws -> Int {
        guard let rifle = carriedRifle else { throw CampWorldInteractionError.objectNotAvailable }
        let loaded = containerContents(of: rifle.id).filter {
            WorldObjectCatalog.entry(for: $0)?.id == .rifleCartridge
        }.sorted { ($0.customProperties["storageCompartment"] ?? "") < ($1.customProperties["storageCompartment"] ?? "") }
        guard let round = loaded.first else { throw CampWorldInteractionError.noRifleAmmunition }
        try registry.markAsDestroyed(round.id)
        return loaded.count - 1
    }

    func inventoryObjects() -> [WorldObject] {
        registry.allObjects().filter(isCarried).sorted {
            let comparison = $0.name.localizedCaseInsensitiveCompare($1.name)
            return comparison == .orderedSame ? $0.id.uuidString < $1.id.uuidString : comparison == .orderedAscending
        }
    }

    func ranchMaterialCounts() -> [WorldObjectCatalogID: Int] {
        Dictionary(grouping: inventoryObjects().compactMap { object -> WorldObjectCatalogID? in
            WorldObjectCatalog.entry(for: object)?.id
        }, by: { $0 }).mapValues(\.count)
    }

    @discardableResult
    func deliverRanchMaterials(_ requirements: [RanchMaterialRequirement]) throws -> Bool {
        let materials = inventoryObjects()
        guard requirements.allSatisfy({ requirement in
            materials.filter { WorldObjectCatalog.entry(for: $0)?.id == requirement.material }.count >= requirement.amount
        }) else { return false }
        let selected = requirements.flatMap { requirement in
            Array(materials.filter { WorldObjectCatalog.entry(for: $0)?.id == requirement.material }.prefix(requirement.amount))
        }

        let consumed = selected.map { object -> WorldObject in
            var item = object
            item.isDestroyed = true
            item.condition = 0
            return item
        }
        try registry.commit(adding: [], updating: consumed)
        return true
    }

    // MARK: - Accensione e alimentazione del fuoco

    func dryLeavesAvailableForIgnition() -> [WorldObject] {
        inventoryObjects().filter { object in
            guard object.customProperties["campObjectKey"] == "dry_leaves" else {
                return false
            }
            if object.location.kind == .held {
                return true
            }

            var parentID = object.location.parentObjectID
            while let currentID = parentID,
                let parent = registry.object(withID: currentID)
            {
                if parent.customProperties["storageClass"] == "backpack",
                    (parent.location.kind == .onBody || parent.location.kind == .held)
                {
                    return true
                }
                parentID = parent.location.parentObjectID
            }
            return false
        }
    }

    private let fireHotspotFlag = "depositedAtFireHotspot"

    func fireHotspotObjects() -> [WorldObject] {
        registry.allObjects()
            .filter {
                !$0.isDestroyed && $0.location.kind == .onGround && $0.customProperties[fireHotspotFlag] == "true"
            }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    func inventoryObjectsForFireHotspot() -> [WorldObject] {
        inventoryObjects().filter {
            let key = $0.customProperties["campObjectKey"]
            return key == "chopped_firewood" || key == "dry_leaves"
        }
    }

    func choppedFirewoodInWoodHotspot() -> [WorldObject] {
        registry.allObjects()
            .filter {
                !$0.isDestroyed && $0.location.kind == .onGround
                    && $0.customProperties["campArea"] == CampObjectArea.wood.rawValue
                    && $0.customProperties["campObjectKey"] == "chopped_firewood"
            }
            .sorted {
                $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
    }

    func depositAtFireHotspot(objectID: UUID) throws {
        guard var object = registry.object(withID: objectID),
            !object.isDestroyed,
            isInventoryLocation(object.location.kind),
            let key = object.customProperties["campObjectKey"],
            key == "chopped_firewood" || key == "dry_leaves"
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        if object.location.kind == .held {
            try characterController.drop(objectID: objectID)
        }

        try registry.updateLocation(
            of: objectID,
            to: .onGround(at: WorldPosition(x: 0.51, y: 0, z: 0.76, regionID: regionID))
        )

        object.location = .onGround(
            at: WorldPosition(x: 0.51, y: 0, z: 0.76, regionID: regionID)
        )
        object.customProperties[fireHotspotFlag] = "true"
        object.customProperties["campArea"] = "fire"
        object.customProperties.removeValue(forKey: "storageCompartment")
        object.customProperties.removeValue(forKey: inspectionPointKey)
        try registry.update(object)
    }

    func addFuelToCampfire(objectID: UUID, campfire: CampfireSimulation) throws {
        try campfire.addFuel(objectID: objectID, registry: registry)
        characterController.releaseConsumedObject(objectID)
    }

    func igniteCampfire(using tinderID: UUID, fuelIDs: [UUID], campfire: CampfireSimulation) throws {
        try campfire.ignite(using: tinderID, fuelIDs: fuelIDs, registry: registry)
    }

    var hasTentInHorseSaddle: Bool {
        guard let saddle = object(withCampObjectKey: "horse_saddle") else { return false }
        return registry.objects(in: saddle.id).contains {
            !$0.isDestroyed && $0.customProperties["campObjectKey"] == "camp_tent"
        }
    }

    // MARK: - Trasporto della tenda

    func packCampTentForTravel() throws {
        guard let tent = object(withCampObjectKey: "camp_tent"),
            tent.location.kind == .onGround,
            let saddle = object(withCampObjectKey: "horse_saddle"),
            containerContents(of: saddle.id).isEmpty
        else {
            throw CampWorldInteractionError.storageSlotUnavailable
        }

        var packedTent = tent
        packedTent.location = .inside(saddle.id)
        packedTent.customProperties["storageCompartment"] = "tenda"
        try registry.update(packedTent)
    }

    func unpackCampTentFromHorseSaddle() throws {
        guard let saddle = object(withCampObjectKey: "horse_saddle"),
            let tent = registry.objects(in: saddle.id).first(where: {
                !$0.isDestroyed && $0.customProperties["campObjectKey"] == "camp_tent"
            })
        else {
            throw CampWorldInteractionError.objectNotAvailable
        }

        let campsitePosition = WorldPosition(
            x: 0.73,
            y: 0,
            z: 0.52,
            regionID: regionID
        )
        var unpackedTent = tent
        unpackedTent.location = .onGround(at: campsitePosition)
        unpackedTent.customProperties.removeValue(forKey: "storageCompartment")
        try registry.update(unpackedTent)
    }

    func containerContents(of containerID: UUID) -> [WorldObject] {
        registry.objects(in: containerID).filter { !$0.isDestroyed }
    }

    func object(withID id: UUID) -> WorldObject? {
        registry.object(withID: id)
    }

    func object(withCampObjectKey key: String) -> WorldObject? {
        registry.allObjects().first {
            !$0.isDestroyed && $0.customProperties["campObjectKey"] == key
        }
    }
}
