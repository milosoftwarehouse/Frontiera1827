import Foundation

enum WorldInspectionInteractionServiceError: LocalizedError {
    case pointNotFound
    case interactionNotAllowed

    var errorDescription: String? {
        switch self {
        case .pointNotFound:
            return "Non è stato trovato alcun punto di ispezione."
        case .interactionNotAllowed:
            return "Questa interazione non è consentita per il punto selezionato."
        }
    }
}

/// Verifica quali azioni sono consentite nel punto della scena selezionato.
final class WorldInspectionInteractionService {

    private let registry: WorldInspectionPointRegistry

    init(registry: WorldInspectionPointRegistry) {
        self.registry = registry
    }

    // MARK: - Individuazione del punto toccato

    func point(
        at position: WorldScenePosition,
        in sceneID: String
    ) -> WorldInspectionPoint? {

        guard position.isValid else { return nil }

        let candidates = registry.points(in: sceneID)
            .compactMap { point -> (WorldInspectionPoint, Double)? in

                let dx = point.position.x - position.x
                let dy = point.position.y - position.y
                let distance = hypot(dx, dy)

                guard distance <= point.hitRadius else {
                    return nil
                }

                return (point, distance)
            }
            .sorted {
                if $0.1 == $1.1 {
                    return $0.0.createdAt > $1.0.createdAt
                }
                return $0.1 < $1.1
            }

        return candidates.first?.0
    }

    // MARK: - Opzioni di interazione

    func availableInteractions(
        for pointID: UUID
    ) -> Set<WorldInspectionInteraction> {

        guard let point = registry.point(withID: pointID),
            point.isEnabled
        else {
            return []
        }

        return point.allowedInteractions
    }

    // MARK: - Verifica dei dati

    func canInteract(
        with pointID: UUID,
        using interaction: WorldInspectionInteraction
    ) -> Bool {

        guard let point = registry.point(withID: pointID) else {
            return false
        }

        return point.allows(interaction)
    }

    func validateInteraction(
        with pointID: UUID,
        using interaction: WorldInspectionInteraction
    ) throws {

        guard let point = registry.point(withID: pointID),
            point.isEnabled
        else {
            throw WorldInspectionInteractionServiceError.pointNotFound
        }

        guard point.allows(interaction) else {
            throw WorldInspectionInteractionServiceError.interactionNotAllowed
        }
    }

    // MARK: - Ricerca dei punti

    func point(withID id: UUID) -> WorldInspectionPoint? {
        registry.point(withID: id)
    }

    func points(in sceneID: String) -> [WorldInspectionPoint] {
        registry.points(in: sceneID)
    }
}
