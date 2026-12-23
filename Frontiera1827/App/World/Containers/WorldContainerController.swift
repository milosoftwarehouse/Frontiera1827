import Foundation

enum WorldContainerControllerError: LocalizedError {
    case containerNotFound
    case invalidContainer
    case objectNotFound
    case objectAlreadyStored
    case objectNotStored
    case objectCannotBeStored
    case containerCapacityExceeded
    case circularContainment
    case invalidDestination

    var errorDescription: String? {
        switch self {
        case .containerNotFound:
            return "Le caratteristiche fisiche del contenitore non sono registrate."
        case .invalidContainer:
            return "L'oggetto indicato non è un contenitore valido."
        case .objectNotFound:
            return "L'oggetto non esiste nel mondo."
        case .objectAlreadyStored:
            return "L'oggetto si trova già in un contenitore."
        case .objectNotStored:
            return "L'oggetto non si trova nel contenitore indicato."
        case .objectCannotBeStored:
            return "L'oggetto non può essere inserito in questo contenitore."
        case .containerCapacityExceeded:
            return "Il contenitore non dispone di spazio o portata sufficienti."
        case .circularContainment:
            return "Non è possibile creare un contenimento circolare."
        case .invalidDestination:
            return "La destinazione scelta non è valida."
        }
    }
}

/// Coordina deposito e prelievo mantenendo aggiornato il contenuto dei recipienti.
final class WorldContainerController {

    private let registry: WorldObjectRegistry
    private var containerStates: [UUID: WorldContainerState] = [:]

    init(registry: WorldObjectRegistry) {
        self.registry = registry
    }

    // MARK: - Registrazione

    func registerContainer(_ state: WorldContainerState) throws {
        guard let object = registry.object(withID: state.containerID) else {
            throw WorldContainerControllerError.objectNotFound
        }

        guard object.category == .container,
            !object.isDestroyed
        else {
            throw WorldContainerControllerError.invalidContainer
        }

        containerStates[state.containerID] = state
    }

    // MARK: - Deposito

    func store(
        objectID: UUID,
        inside containerID: UUID
    ) throws {

        guard let object = registry.object(withID: objectID),
            !object.isDestroyed
        else {
            throw WorldContainerControllerError.objectNotFound
        }

        guard let container = registry.object(withID: containerID),
            container.category == .container,
            !container.isDestroyed
        else {
            throw WorldContainerControllerError.invalidContainer
        }

        guard let state = containerStates[containerID] else {
            throw WorldContainerControllerError.containerNotFound
        }

        guard objectID != containerID else {
            throw WorldContainerControllerError.circularContainment
        }

        guard object.location.kind != .insideContainer else {
            throw WorldContainerControllerError.objectAlreadyStored
        }

        guard object.location.kind == .onGround else {
            throw WorldContainerControllerError.objectCannotBeStored
        }

        guard
            !wouldCreateCircularContainment(
                objectID: objectID,
                inside: containerID
            )
        else {
            throw WorldContainerControllerError.circularContainment
        }

        let currentContents = registry.objects(in: containerID)

        guard
            state.canContain(
                object,
                currentContents: currentContents
            )
        else {
            throw WorldContainerControllerError.containerCapacityExceeded
        }

        try registry.updateLocation(
            of: objectID,
            to: .inside(containerID)
        )
    }

    // MARK: - Prelievo

    func take(
        objectID: UUID,
        from containerID: UUID,
        to destination: WorldObjectLocation
    ) throws {

        guard let object = registry.object(withID: objectID),
            !object.isDestroyed
        else {
            throw WorldContainerControllerError.objectNotFound
        }

        guard let container = registry.object(withID: containerID),
            container.category == .container,
            !container.isDestroyed
        else {
            throw WorldContainerControllerError.invalidContainer
        }

        guard object.location.kind == .insideContainer,
            object.location.parentObjectID == containerID
        else {
            throw WorldContainerControllerError.objectNotStored
        }

        guard destination.kind != .insideContainer else {
            throw WorldContainerControllerError.invalidDestination
        }

        try registry.updateLocation(
            of: objectID,
            to: destination
        )
    }

    // MARK: - Contenuto

    func contents(of containerID: UUID) -> [WorldObject] {
        registry.objects(in: containerID)
    }

    func containerState(
        for containerID: UUID
    ) -> WorldContainerState? {
        containerStates[containerID]
    }

    // MARK: - Peso

    func currentWeight(of containerID: UUID) -> Double {
        guard let state = containerStates[containerID] else {
            return 0
        }

        return state.currentWeight(
            of: registry.objects(in: containerID)
        )
    }

    func remainingWeight(of containerID: UUID) -> Double {
        guard let state = containerStates[containerID] else {
            return 0
        }

        return state.remainingWeight(
            with: registry.objects(in: containerID)
        )
    }

    // MARK: - Volume

    func remainingVolume(of containerID: UUID) -> Double {
        guard let state = containerStates[containerID] else {
            return 0
        }

        return state.remainingVolume(
            with: registry.objects(in: containerID)
        )
    }

    // MARK: - Verifica della capacità

    private func wouldCreateCircularContainment(
        objectID: UUID,
        inside containerID: UUID
    ) -> Bool {

        var currentID: UUID? = containerID
        var visited = Set<UUID>()

        while let id = currentID {
            if id == objectID {
                return true
            }

            guard visited.insert(id).inserted else {
                return true
            }

            currentID =
                registry.object(withID: id)?
                .location.parentObjectID
        }

        return false
    }
}
