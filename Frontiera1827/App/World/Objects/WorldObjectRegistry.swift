import Foundation

enum WorldObjectRegistryError: LocalizedError {
    case objectAlreadyExists
    case objectNotFound
    case objectNotDestroyed
    case invalidContainer

    var errorDescription: String? {
        switch self {
        case .objectAlreadyExists:
            return "L'oggetto è già registrato nel mondo."
        case .objectNotFound:
            return "L'oggetto richiesto non esiste nel registro."
        case .objectNotDestroyed:
            return "Non è possibile rimuovere un oggetto non distrutto."
        case .invalidContainer:
            return "Il contenitore indicato non è valido."
        }
    }
}

/// Mantiene la posizione e lo stato di ciascun oggetto individuato dal suo identificativo.
final class WorldObjectRegistry {
    private(set) var objects: [UUID: WorldObject] = [:]
    private let fileURL: URL

    init(fileURL: URL? = nil) throws {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let directory = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )
            let worldDirectory =
                directory
                .appendingPathComponent("FRONTIERA1827", isDirectory: true)
                .appendingPathComponent("World", isDirectory: true)

            try FileManager.default.createDirectory(
                at: worldDirectory,
                withIntermediateDirectories: true
            )

            self.fileURL = worldDirectory.appendingPathComponent("WorldObjects.json")
        }

        try load()
    }

    // MARK: - Registrazione

    func register(_ object: WorldObject) throws {
        guard objects[object.id] == nil else {
            throw WorldObjectRegistryError.objectAlreadyExists
        }

        let units = individualUnits(from: object)
        var updatedObjects = objects
        for unit in units {
            guard updatedObjects[unit.id] == nil else {
                throw WorldObjectRegistryError.objectAlreadyExists
            }
            updatedObjects[unit.id] = unit
        }
        try persist(updatedObjects)
        objects = updatedObjects
    }

    // MARK: - Aggiornamento

    func update(_ object: WorldObject) throws {
        guard objects[object.id] != nil else {
            throw WorldObjectRegistryError.objectNotFound
        }

        let units = individualUnits(from: object)
        var updatedObjects = objects
        for unit in units {
            guard unit.id == object.id || updatedObjects[unit.id] == nil else {
                throw WorldObjectRegistryError.objectAlreadyExists
            }
            updatedObjects[unit.id] = unit
        }
        try persist(updatedObjects)
        objects = updatedObjects
    }

    // MARK: - Recupero

    func object(withID id: UUID) -> WorldObject? {
        objects[id]
    }

    func allObjects() -> [WorldObject] {
        objects.values
            .filter { !$0.isDestroyed }
            .sorted { $0.id.uuidString < $1.id.uuidString }
    }

    func objects(at location: WorldObjectLocation) -> [WorldObject] {
        allObjects().filter { $0.location == location }
    }

    func objects(in containerID: UUID) -> [WorldObject] {
        allObjects().filter {
            $0.location.parentObjectID == containerID
        }
    }

    func objects(onGroundIn regionID: String) -> [WorldObject] {
        allObjects().filter {
            $0.location.kind == .onGround && $0.location.worldPosition?.regionID == regionID
        }
    }

    // MARK: - Posizione

    func updateLocation(
        of objectID: UUID,
        to newLocation: WorldObjectLocation
    ) throws {
        guard var object = objects[objectID] else {
            throw WorldObjectRegistryError.objectNotFound
        }

        if newLocation.kind != .insideContainer || newLocation.parentObjectID != object.location.parentObjectID {
            object.customProperties.removeValue(forKey: "storageCompartment")
        }
        object.location = newLocation
        try update(object)
    }

    func transfer(
        objectID: UUID,
        toContainer containerID: UUID
    ) throws {
        guard let container = objects[containerID],
            container.category == .container,
            !container.isDestroyed
        else {
            throw WorldObjectRegistryError.invalidContainer
        }

        try updateLocation(
            of: objectID,
            to: .inside(containerID)
        )
    }

    // MARK: - Distruzione

    func markAsDestroyed(_ objectID: UUID) throws {
        guard var object = objects[objectID] else {
            throw WorldObjectRegistryError.objectNotFound
        }

        object.isDestroyed = true
        object.condition = 0
        try update(object)
    }

    func removeDestroyedObject(_ objectID: UUID) throws {
        guard let object = objects[objectID] else {
            throw WorldObjectRegistryError.objectNotFound
        }

        guard object.isDestroyed else {
            throw WorldObjectRegistryError.objectNotDestroyed
        }

        var updatedObjects = objects
        updatedObjects.removeValue(forKey: objectID)
        try persist(updatedObjects)
        objects = updatedObjects
    }

    // MARK: - Persistenza

    func save() throws {
        try persist(objects)
    }

    private func load() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            objects = [:]
            return
        }

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let decodedObjects = try decoder.decode(
            [WorldObject].self,
            from: data
        )

        let normalizedObjects = decodedObjects.flatMap(individualUnits(from:))
        objects = Dictionary(
            uniqueKeysWithValues: normalizedObjects.map {
                ($0.id, $0)
            }
        )

        if decodedObjects.contains(where: { $0.quantity > 1 }) {
            try persist(objects)
        }
    }

    private func individualUnits(from object: WorldObject) -> [WorldObject] {
        let count = max(1, object.quantity)
        return (0..<count).map { index in
            WorldObject(
                id: index == 0 ? object.id : UUID(),
                name: object.name,
                category: object.category,
                quantity: 1,
                physicalProperties: object.physicalProperties,
                location: object.location,
                condition: object.condition,
                isDestroyed: object.isDestroyed,
                createdAt: object.createdAt,
                customProperties: object.customProperties
            )
        }
    }

    private func persist(
        _ objects: [UUID: WorldObject]
    ) throws {
        let sortedObjects = objects.values.sorted {
            $0.id.uuidString < $1.id.uuidString
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(sortedObjects)
        let directory = fileURL.deletingLastPathComponent()

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        try data.write(to: fileURL, options: .atomic)
    }
}
