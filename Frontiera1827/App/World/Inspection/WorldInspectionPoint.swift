import Foundation

// MARK: - Posizione nella scena

struct WorldScenePosition: Codable, Equatable {
    var x: Double
    var y: Double

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    var isValid: Bool {
        x.isFinite && y.isFinite && (0.0...1.0).contains(x) && (0.0...1.0).contains(y)
    }
}

// MARK: - Categoria del punto di ispezione

enum WorldInspectionPointCategory: String, Codable, CaseIterable {
    case deposit
    case structure
    case resource
    case fire
    case character
    case animal
    case passage
    case environment
    case custom
}

// MARK: - Interazioni disponibili

enum WorldInspectionInteraction: String, Codable, CaseIterable {
    case inspect
    case take
    case deposit
    case enter
    case exit
    case open
    case close
    case ignite
    case extinguish
    case addFuel
    case cook
    case warm
    case dry
    case rest
    case sleep
    case feed
    case mount
    case dismount
    case talk
    case trade
    case search
    case harvest
    case travel
    case use
}

// MARK: - Punto di ispezione

/// Descrive posizione, categoria e interazioni di un punto ispezionabile.
struct WorldInspectionPoint: Codable, Identifiable, Equatable {

    // MARK: - Identità

    let id: UUID
    let sceneID: String

    // MARK: - Descrizione

    var name: String
    var category: WorldInspectionPointCategory
    var description: String

    // MARK: - Posizione nella scena

    var position: WorldScenePosition
    var hitRadius: Double

    // MARK: - Interazioni

    var allowedInteractions: Set<WorldInspectionInteraction>

    // MARK: - Collegamento al contenitore

    var containerID: UUID?

    // MARK: - Persistenza

    var isPlayerCreated: Bool
    var createdAt: Date
    var isEnabled: Bool

    // MARK: - Dati personalizzati

    var customProperties: [String: String]

    init(
        id: UUID = UUID(),
        sceneID: String,
        name: String,
        category: WorldInspectionPointCategory,
        description: String = "",
        position: WorldScenePosition,
        hitRadius: Double = 0.045,
        allowedInteractions: Set<WorldInspectionInteraction> = [.inspect],
        containerID: UUID? = nil,
        isPlayerCreated: Bool = false,
        createdAt: Date = Date(),
        isEnabled: Bool = true,
        customProperties: [String: String] = [:]
    ) {
        self.id = id
        self.sceneID = sceneID
        self.name = name
        self.category = category
        self.description = description
        self.position = position
        self.hitRadius = hitRadius
        self.allowedInteractions = allowedInteractions
        self.containerID = containerID
        self.isPlayerCreated = isPlayerCreated
        self.createdAt = createdAt
        self.isEnabled = isEnabled
        self.customProperties = customProperties
    }

    // MARK: - Verifica dei dati

    var isValid: Bool {
        !sceneID.isEmpty && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && position.isValid
            && hitRadius.isFinite && hitRadius > 0 && hitRadius <= 1
    }

    // MARK: - Funzioni di interazione

    func allows(_ interaction: WorldInspectionInteraction) -> Bool {
        isEnabled && allowedInteractions.contains(interaction)
    }

    var isDeposit: Bool {
        category == .deposit
    }

    var isConnectedToContainer: Bool {
        containerID != nil
    }
}
