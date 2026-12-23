import Foundation

enum WorldInspectionPointServiceError: LocalizedError {
    case invalidSceneID
    case invalidName
    case invalidPosition
    case pointNotFound

    var errorDescription: String? {
        switch self {
        case .invalidSceneID:
            return "La scena indicata non è valida."
        case .invalidName:
            return "Il nome del punto di ispezione non è valido."
        case .invalidPosition:
            return "La posizione del punto di ispezione non è valida."
        case .pointNotFound:
            return "Il punto di ispezione richiesto non esiste."
        }
    }
}

/// Gestisce i punti della scena, compresi i depositi creati dal giocatore.
final class WorldInspectionPointService {

    private let registry: WorldInspectionPointRegistry

    init(registry: WorldInspectionPointRegistry) {
        self.registry = registry
    }

    // MARK: - Deposito del giocatore

    @discardableResult
    func createPlayerDeposit(
        in sceneID: String,
        at position: WorldScenePosition
    ) throws -> WorldInspectionPoint {

        guard
            !sceneID.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty
        else {
            throw WorldInspectionPointServiceError.invalidSceneID
        }

        guard position.isValid else {
            throw WorldInspectionPointServiceError.invalidPosition
        }

        let existingPoint = registry.points(in: sceneID)
            .first(where: { point in

                guard point.isPlayerCreated,
                    point.category == .deposit
                else {
                    return false
                }

                let distance = hypot(
                    point.position.x - position.x,
                    point.position.y - position.y
                )

                return distance <= point.hitRadius
            })

        if var existingPoint {

            // Il deposito è astratto: non deve avere
            // alcun collegamento a un contenitore fisico.
            existingPoint.containerID = nil

            try registry.update(existingPoint)

            return existingPoint
        }

        let point = WorldInspectionPoint(
            sceneID: sceneID,
            name: "I TUOI OGGETTI",
            category: .deposit,
            description: "Oggetti lasciati a terra dal giocatore.",
            position: position,
            hitRadius: 0.045,
            allowedInteractions: [
                .inspect,
                .take,
                .deposit
            ],
            containerID: nil,
            isPlayerCreated: true
        )

        try registry.register(point)

        return point
    }

    // MARK: - Punti personalizzati

    @discardableResult
    func createPoint(
        in sceneID: String,
        name: String,
        category: WorldInspectionPointCategory,
        description: String = "",
        at position: WorldScenePosition,
        hitRadius: Double = 0.045,
        interactions: Set<WorldInspectionInteraction> = [.inspect],
        containerID: UUID? = nil
    ) throws -> WorldInspectionPoint {

        guard
            !sceneID.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty
        else {
            throw WorldInspectionPointServiceError.invalidSceneID
        }

        guard
            !name.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty
        else {
            throw WorldInspectionPointServiceError.invalidName
        }

        guard position.isValid,
            hitRadius.isFinite,
            hitRadius > 0,
            hitRadius <= 1
        else {
            throw WorldInspectionPointServiceError.invalidPosition
        }

        let point = WorldInspectionPoint(
            sceneID: sceneID,
            name: name,
            category: category,
            description: description,
            position: position,
            hitRadius: hitRadius,
            allowedInteractions: interactions,
            containerID: containerID
        )

        try registry.register(point)

        return point
    }

    // MARK: - Recupero

    func points(in sceneID: String) -> [WorldInspectionPoint] {
        registry.points(in: sceneID)
    }

    func point(withID id: UUID) -> WorldInspectionPoint? {
        registry.point(withID: id)
    }

    // MARK: - Posizione

    func movePoint(
        pointID: UUID,
        to position: WorldScenePosition
    ) throws {

        guard position.isValid else {
            throw WorldInspectionPointServiceError.invalidPosition
        }

        guard var point = registry.point(withID: pointID) else {
            throw WorldInspectionPointServiceError.pointNotFound
        }

        point.position = position

        try registry.update(point)
    }

    // MARK: - Attivazione e disattivazione

    func setEnabled(
        pointID: UUID,
        enabled: Bool
    ) throws {

        guard var point = registry.point(withID: pointID) else {
            throw WorldInspectionPointServiceError.pointNotFound
        }

        point.isEnabled = enabled

        try registry.update(point)
    }

    // MARK: - Rimozione

    func removePoint(pointID: UUID) throws {
        try registry.remove(pointID: pointID)
    }
}
