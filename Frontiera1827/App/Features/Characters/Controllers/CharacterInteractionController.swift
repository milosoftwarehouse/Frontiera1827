import Foundation

enum CharacterInteractionControllerError: LocalizedError {
    case objectHasNoWorldPosition
    case objectCannotBeReached
    case handStateCouldNotBeUpdated
    case notEnoughFreeHands
    case objectIsNotHeldByCharacter

    var errorDescription: String? {
        switch self {
        case .objectHasNoWorldPosition:
            return "L'oggetto non possiede una posizione valida nel mondo."
        case .objectCannotBeReached:
            return "Il personaggio non può raggiungere l'oggetto."
        case .handStateCouldNotBeUpdated:
            return "Non è stato possibile aggiornare lo stato delle mani."
        case .notEnoughFreeHands:
            return "Libera entrambe le mani prima di equipaggiare o recuperare questo oggetto."
        case .objectIsNotHeldByCharacter:
            return "Il personaggio non sta tenendo questo oggetto."
        }
    }
}

/// Mantiene le mani del personaggio coerenti con la posizione degli oggetti nel registro.
final class CharacterInteractionController {

    private(set) var physicalState: CharacterPhysicalState

    private let registry: WorldObjectRegistry
    private let interactionEngine: WorldInteractionEngine
    private let physicalStateStore: CharacterPhysicalStateStore?

    init(
        physicalState: CharacterPhysicalState,
        registry: WorldObjectRegistry,
        store: CharacterPhysicalStateStore? = try? CharacterPhysicalStateStore()
    ) {
        self.registry = registry

        self.interactionEngine = WorldInteractionEngine(
            registry: registry
        )

        physicalStateStore = store

        // Ripristina la posizione salvata, se appartiene al personaggio.
        if let store,
            store.hasSave,
            let savedState = try? store.load(),
            savedState.characterID == physicalState.characterID
        {
            self.physicalState = savedState
        } else {
            self.physicalState = physicalState
        }

        // Il registro degli oggetti è la fonte autorevole per le mani.
        restoreHeldObjects()
        savePhysicalState()
    }

    // MARK: - Persistenza

    private func savePhysicalState() {
        guard let physicalStateStore else {
            return
        }

        do {
            try physicalStateStore.save(physicalState)
        } catch {
            print(
                "Errore salvataggio stato fisico: \(error.localizedDescription)"
            )
        }
    }

    // MARK: - Ripristino degli oggetti in mano

    private func restoreHeldObjects() {

        // Svuota le mani caricate dal file: saranno ricostruite
        // usando le posizioni effettive degli oggetti nel registro.

        _ = physicalState.releaseHand(.left)
        _ = physicalState.releaseHand(.right)

        let savedHeldObjects = registry.allObjects()
            .filter { !$0.isDestroyed && $0.location.kind == .held && $0.location.hand != nil }
            .sorted {
                let leftRequiresBothHands = $0.physicalProperties.requiredHands >= 2
                let rightRequiresBothHands = $1.physicalProperties.requiredHands >= 2
                if leftRequiresBothHands != rightRequiresBothHands {
                    return leftRequiresBothHands
                }
                return $0.id.uuidString < $1.id.uuidString
            }

        for object in savedHeldObjects {
            guard let hand = object.location.hand else { continue }
            let requiresBothHands = object.physicalProperties.requiredHands >= 2
            let restored =
                requiresBothHands
                ? physicalState.holdWithBothHands(objectID: object.id)
                : physicalState.hold(objectID: object.id, in: hand)

            if !restored {
                try? registry.updateLocation(
                    of: object.id,
                    to: .onGround(at: physicalState.position)
                )
            }
        }
    }

    // MARK: - Raccolta

    @discardableResult
    func pickUp(objectID: UUID) throws -> WorldObjectHand {

        guard let object = registry.object(withID: objectID) else {
            throw WorldInteractionError.objectNotFound
        }

        guard object.location.kind == .onGround,
            let objectPosition = object.location.worldPosition
        else {
            throw CharacterInteractionControllerError.objectHasNoWorldPosition
        }

        guard let distance = physicalState.distance(to: objectPosition) else {
            throw CharacterInteractionControllerError.objectCannotBeReached
        }

        let context = WorldInteractionContext(
            availableHands: physicalState.availableHands,
            distanceInMeters: distance,
            maximumReachInMeters: physicalState.armReachInMeters
        )

        let selectedHand = try interactionEngine.pickUp(
            objectID: objectID,
            context: context
        )

        var updatedState = physicalState
        let requiredHands = max(1, object.physicalProperties.requiredHands)
        let didHold =
            requiredHands == 2
            ? updatedState.holdWithBothHands(objectID: objectID)
            : updatedState.hold(objectID: objectID, in: selectedHand)

        guard didHold else {
            try? registry.updateLocation(
                of: objectID,
                to: .onGround(at: objectPosition)
            )
            throw CharacterInteractionControllerError.handStateCouldNotBeUpdated
        }

        physicalState = updatedState
        savePhysicalState()
        return selectedHand
    }

    func drawFromBody(objectID: UUID, in preferredHand: WorldObjectHand? = nil) throws -> WorldObjectHand {
        guard let object = registry.object(withID: objectID),
            object.location.kind == .onBody
        else {
            throw CharacterInteractionControllerError.objectHasNoWorldPosition
        }

        let requiredHands = max(1, object.physicalProperties.requiredHands)
        guard physicalState.availableHands.count >= requiredHands else {
            throw CharacterInteractionControllerError.notEnoughFreeHands
        }

        if let preferredHand, !physicalState.availableHands.contains(preferredHand) {
            throw CharacterInteractionControllerError.notEnoughFreeHands
        }
        let hand = preferredHand ?? (physicalState.availableHands.contains(.right) ? .right : .left)
        var updatedState = physicalState
        let didHold =
            requiredHands == 2
            ? updatedState.holdWithBothHands(objectID: objectID)
            : updatedState.hold(objectID: objectID, in: hand)
        guard didHold else {
            throw CharacterInteractionControllerError.handStateCouldNotBeUpdated
        }

        try registry.updateLocation(of: objectID, to: .held(in: hand))
        physicalState = updatedState
        savePhysicalState()
        return hand
    }

    // MARK: - Deposito ai piedi del personaggio

    func drop(objectID: UUID) throws {
        try drop(
            objectID: objectID,
            at: physicalState.position
        )
    }

    // MARK: - Deposito nel punto scelto

    func drop(
        objectID: UUID,
        at position: WorldPosition
    ) throws {

        var updatedState = physicalState
        guard updatedState.release(objectID: objectID) else {
            throw CharacterInteractionControllerError.objectIsNotHeldByCharacter
        }

        try interactionEngine.drop(objectID: objectID, at: position)
        physicalState = updatedState
        savePhysicalState()
    }

    func stow(objectID: UUID, at location: WorldObjectLocation, compartment: String? = nil) throws {
        var updatedState = physicalState
        guard updatedState.release(objectID: objectID) else {
            throw CharacterInteractionControllerError.objectIsNotHeldByCharacter
        }

        guard var object = registry.object(withID: objectID) else {
            throw CharacterInteractionControllerError.objectIsNotHeldByCharacter
        }
        object.location = location
        object.customProperties["storageCompartment"] = compartment
        try registry.update(object)
        physicalState = updatedState
        savePhysicalState()
    }

    // Aggiorna le mani solo dopo la conferma del consumo nel registro.
    func releaseConsumedObject(_ id: UUID) {
        guard registry.object(withID: id)?.isDestroyed == true,
            physicalState.release(objectID: id) else { return }
        savePhysicalState()
    }

    func changeHand(objectID: UUID, to hand: WorldObjectHand) throws {
        guard let object = registry.object(withID: objectID), object.location.kind == .held else {
            throw CharacterInteractionControllerError.objectIsNotHeldByCharacter
        }
        guard object.location.hand != hand, object.physicalProperties.requiredHands < 2 else { return }
        var state = physicalState
        guard state.release(objectID: objectID), state.hold(objectID: objectID, in: hand) else {
            throw CharacterInteractionControllerError.notEnoughFreeHands
        }
        try registry.updateLocation(of: objectID, to: .held(in: hand))
        physicalState = state
        savePhysicalState()
    }

    @discardableResult
    func retrieve(objectID: UUID, in preferredHand: WorldObjectHand? = nil) throws -> WorldObjectHand {
        guard let object = registry.object(withID: objectID),
            object.location.kind == .insideContainer
        else {
            throw CharacterInteractionControllerError.handStateCouldNotBeUpdated
        }

        let requiredHands = max(1, object.physicalProperties.requiredHands)
        guard physicalState.availableHands.count >= requiredHands else {
            throw CharacterInteractionControllerError.notEnoughFreeHands
        }

        if let preferredHand, !physicalState.availableHands.contains(preferredHand) {
            throw CharacterInteractionControllerError.notEnoughFreeHands
        }
        let hand = preferredHand ?? (physicalState.availableHands.contains(.right) ? .right : .left)
        var updatedState = physicalState
        let didHold =
            requiredHands == 2
            ? updatedState.holdWithBothHands(objectID: objectID)
            : updatedState.hold(objectID: objectID, in: hand)
        guard didHold else {
            throw CharacterInteractionControllerError.handStateCouldNotBeUpdated
        }

        try registry.updateLocation(of: objectID, to: .held(in: hand))
        physicalState = updatedState
        savePhysicalState()
        return hand
    }

    // MARK: - Movimento

    func move(to position: WorldPosition) {
        physicalState.move(to: position)
        savePhysicalState()
    }

    // MARK: - Informazioni

    var availableHands: Set<WorldObjectHand> {
        physicalState.availableHands
    }

    var heldObjectIDs: Set<UUID> {
        physicalState.heldObjectIDs
    }

    var hasFreeHand: Bool {
        physicalState.hasFreeHand
    }

    var areBothHandsFree: Bool {
        physicalState.areBothHandsFree
    }
}
