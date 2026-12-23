import Foundation

struct WorldInteractionContext {
    var availableHands: Set<WorldObjectHand>
    var distanceInMeters: Double
    var maximumReachInMeters: Double

    init(
        availableHands: Set<WorldObjectHand>,
        distanceInMeters: Double,
        maximumReachInMeters: Double = 1.5
    ) {
        self.availableHands = availableHands
        self.distanceInMeters = max(0, distanceInMeters)
        self.maximumReachInMeters = max(0, maximumReachInMeters)
    }
}

enum WorldInteractionError: LocalizedError {
    case objectNotFound
    case objectDestroyed
    case objectNotOnGround
    case objectNotHeld
    case outOfReach
    case noFreeHand
    case multipleHandsRequired
    case invalidPosition

    var errorDescription: String? {
        switch self {
        case .objectNotFound:
            return "L'oggetto non esiste."
        case .objectDestroyed:
            return "L'oggetto è distrutto."
        case .objectNotOnGround:
            return "L'oggetto non si trova a terra."
        case .objectNotHeld:
            return "L'oggetto non è in mano."
        case .outOfReach:
            return "L'oggetto è fuori dalla portata del personaggio."
        case .noFreeHand:
            return "Il personaggio non ha una mano libera."
        case .multipleHandsRequired:
            return "Libera entrambe le mani per raccogliere questo oggetto."
        case .invalidPosition:
            return "La posizione indicata non è valida."
        }
    }
}

/// Verifica distanza e disponibilità delle mani per le interazioni fisiche.
final class WorldInteractionEngine {

    private let registry: WorldObjectRegistry

    init(registry: WorldObjectRegistry) {
        self.registry = registry
    }

    // MARK: - Raccolta

    @discardableResult
    func pickUp(
        objectID: UUID,
        context: WorldInteractionContext
    ) throws -> WorldObjectHand {

        guard let object = registry.object(withID: objectID) else {
            throw WorldInteractionError.objectNotFound
        }

        guard !object.isDestroyed else {
            throw WorldInteractionError.objectDestroyed
        }

        guard object.location.kind == .onGround else {
            throw WorldInteractionError.objectNotOnGround
        }

        guard context.distanceInMeters <= context.maximumReachInMeters else {
            throw WorldInteractionError.outOfReach
        }

        let requiredHands = max(
            1,
            object.physicalProperties.requiredHands
        )

        let selectedHand: WorldObjectHand
        if requiredHands == 2 {
            guard context.availableHands.contains(.left),
                context.availableHands.contains(.right)
            else {
                throw WorldInteractionError.multipleHandsRequired
            }
            selectedHand = .right
        } else if context.availableHands.contains(.right) {
            selectedHand = .right
        } else if context.availableHands.contains(.left) {
            selectedHand = .left
        } else {
            throw WorldInteractionError.noFreeHand
        }

        try registry.updateLocation(
            of: objectID,
            to: .held(in: selectedHand)
        )

        return selectedHand
    }

    // MARK: - Rilascio

    func drop(
        objectID: UUID,
        at position: WorldPosition
    ) throws {

        guard let object = registry.object(withID: objectID) else {
            throw WorldInteractionError.objectNotFound
        }

        guard !object.isDestroyed else {
            throw WorldInteractionError.objectDestroyed
        }

        guard object.location.kind == .held else {
            throw WorldInteractionError.objectNotHeld
        }

        guard position.x.isFinite,
            position.y.isFinite,
            position.z.isFinite
        else {
            throw WorldInteractionError.invalidPosition
        }

        try registry.updateLocation(
            of: objectID,
            to: .onGround(at: position)
        )
    }

    // MARK: - Verifica dei dati

    func canReach(
        objectID: UUID,
        context: WorldInteractionContext
    ) -> Bool {

        guard let object = registry.object(withID: objectID),
            !object.isDestroyed
        else {
            return false
        }

        return context.distanceInMeters <= context.maximumReachInMeters
    }

    func hasFreeHand(
        context: WorldInteractionContext
    ) -> Bool {
        !context.availableHands.isEmpty
    }
}
