import Foundation

enum WorldContainerServiceError: LocalizedError {
    case objectNotFound
    case containerNotFound
    case invalidContainer
    case objectAlreadyStored
    case objectNotStored
    case objectCannotBeStored
    case capacityExceeded
    case circularContainment
    case invalidDestination

    var errorDescription: String? {
        switch self {
        case .objectNotFound:
            return "L'oggetto non esiste nel mondo."
        case .containerNotFound:
            return "Il contenitore non è registrato."
        case .invalidContainer:
            return "L'oggetto indicato non è un contenitore valido."
        case .objectAlreadyStored:
            return "L'oggetto è già contenuto in un contenitore."
        case .objectNotStored:
            return "L'oggetto non si trova nel contenitore indicato."
        case .objectCannotBeStored:
            return "L'oggetto non può essere inserito in questa posizione."
        case .capacityExceeded:
            return "Il contenitore non ha capacità sufficiente."
        case .circularContainment:
            return "Questa operazione creerebbe un contenimento circolare."
        case .invalidDestination:
            return "La destinazione indicata non è valida."
        }
    }
}

/// Verifica i vincoli fisici e impedisce che un contenitore contenga sé stesso.
final class WorldContainerService {

    private let objectRegistry: WorldObjectRegistry
    private let containerRegistry: WorldContainerRegistry

    init(
        objectRegistry: WorldObjectRegistry,
        containerRegistry: WorldContainerRegistry
    ) {
        self.objectRegistry = objectRegistry
        self.containerRegistry = containerRegistry
    }

    // MARK: - Deposito

    func store(
        objectID: UUID,
        inside containerID: UUID
    ) throws {

        guard let object = objectRegistry.object(withID: objectID),
            !object.isDestroyed
        else {
            throw WorldContainerServiceError.objectNotFound
        }

        guard let container = objectRegistry.object(withID: containerID),
            container.category == .container,
            !container.isDestroyed
        else {
            throw WorldContainerServiceError.invalidContainer
        }

        guard let state = containerRegistry.container(withID: containerID) else {
            throw WorldContainerServiceError.containerNotFound
        }

        guard objectID != containerID else {
            throw WorldContainerServiceError.circularContainment
        }

        guard object.location.kind != .insideContainer else {
            throw WorldContainerServiceError.objectAlreadyStored
        }

        guard object.location.kind == .onGround else {
            throw WorldContainerServiceError.objectCannotBeStored
        }

        guard
            !wouldCreateCircularContainment(
                objectID: objectID,
                inside: containerID
            )
        else {
            throw WorldContainerServiceError.circularContainment
        }

        let contents = objectRegistry.objects(in: containerID)

        guard
            state.canContain(
                object,
                currentContents: contents
            )
        else {
            throw WorldContainerServiceError.capacityExceeded
        }

        try objectRegistry.updateLocation(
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

        guard let object = objectRegistry.object(withID: objectID),
            !object.isDestroyed
        else {
            throw WorldContainerServiceError.objectNotFound
        }

        guard let container = objectRegistry.object(withID: containerID),
            container.category == .container,
            !container.isDestroyed
        else {
            throw WorldContainerServiceError.invalidContainer
        }

        guard containerRegistry.contains(containerID) else {
            throw WorldContainerServiceError.containerNotFound
        }

        guard object.location.kind == .insideContainer,
            object.location.parentObjectID == containerID
        else {
            throw WorldContainerServiceError.objectNotStored
        }

        guard destination.kind != .insideContainer else {
            throw WorldContainerServiceError.invalidDestination
        }

        try objectRegistry.updateLocation(
            of: objectID,
            to: destination
        )
    }

    // MARK: - Consultazione

    func contents(of containerID: UUID) -> [WorldObject] {
        objectRegistry.objects(in: containerID)
    }

    func currentWeight(of containerID: UUID) -> Double? {
        guard let state = containerRegistry.container(withID: containerID) else {
            return nil
        }

        return state.currentWeight(
            of: contents(of: containerID)
        )
    }

    func remainingWeight(of containerID: UUID) -> Double? {
        guard let state = containerRegistry.container(withID: containerID) else {
            return nil
        }

        return state.remainingWeight(
            with: contents(of: containerID)
        )
    }

    func remainingVolume(of containerID: UUID) -> Double? {
        guard let state = containerRegistry.container(withID: containerID) else {
            return nil
        }

        return state.remainingVolume(
            with: contents(of: containerID)
        )
    }

    // MARK: - Contenimento circolare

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
                objectRegistry.object(withID: id)?
                .location.parentObjectID
        }

        return false
    }
}
