import Foundation

enum WorldContainerRegistryError: LocalizedError {
    case containerAlreadyExists
    case containerNotFound
    case invalidContainerDimensions
    case invalidWeightCapacity

    var errorDescription: String? {
        switch self {
        case .containerAlreadyExists:
            return "Il contenitore è già registrato."
        case .containerNotFound:
            return "Il contenitore non è registrato."
        case .invalidContainerDimensions:
            return "Le dimensioni del contenitore non sono valide."
        case .invalidWeightCapacity:
            return "La capacità di peso non è valida."
        }
    }
}

/// Indicizza i contenitori e conserva il loro stato tra le sessioni.
final class WorldContainerRegistry {

    private(set) var containers: [UUID: WorldContainerState] = [:]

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

            self.fileURL =
                worldDirectory
                .appendingPathComponent("WorldContainers.json")
        }

        try load()
    }

    // MARK: - Registrazione

    func register(_ state: WorldContainerState) throws {
        guard containers[state.containerID] == nil else {
            throw WorldContainerRegistryError.containerAlreadyExists
        }

        try validate(state)

        var updated = containers
        updated[state.containerID] = state

        try persist(updated)
        containers = updated
    }

    // MARK: - Aggiornamento

    func update(_ state: WorldContainerState) throws {
        guard containers[state.containerID] != nil else {
            throw WorldContainerRegistryError.containerNotFound
        }

        try validate(state)

        var updated = containers
        updated[state.containerID] = state

        try persist(updated)
        containers = updated
    }

    // MARK: - Recupero

    func container(withID id: UUID) -> WorldContainerState? {
        containers[id]
    }

    func allContainers() -> [WorldContainerState] {
        containers.values.sorted {
            $0.containerID.uuidString < $1.containerID.uuidString
        }
    }

    func contains(_ id: UUID) -> Bool {
        containers[id] != nil
    }

    // MARK: - Rimozione

    func remove(_ id: UUID) throws {
        guard containers[id] != nil else {
            throw WorldContainerRegistryError.containerNotFound
        }

        var updated = containers
        updated.removeValue(forKey: id)

        try persist(updated)
        containers = updated
    }

    // MARK: - Verifica dei dati

    private func validate(_ state: WorldContainerState) throws {
        let internalDimensions = state.internalDimensions
        let openingDimensions = state.openingDimensions

        let dimensions = [
            internalDimensions.width,
            internalDimensions.height,
            internalDimensions.depth,
            openingDimensions.width,
            openingDimensions.height,
            openingDimensions.depth
        ]

        guard
            dimensions.allSatisfy({
                $0.isFinite && $0 > 0
            })
        else {
            throw WorldContainerRegistryError.invalidContainerDimensions
        }

        guard state.maximumWeightInGrams.isFinite,
            state.maximumWeightInGrams > 0
        else {
            throw WorldContainerRegistryError.invalidWeightCapacity
        }
    }

    // MARK: - Persistenza

    func save() throws {
        try persist(containers)
    }

    private func load() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            containers = [:]
            return
        }

        let data = try Data(contentsOf: fileURL)

        let decoded = try JSONDecoder().decode(
            [WorldContainerState].self,
            from: data
        )

        var result: [UUID: WorldContainerState] = [:]

        for state in decoded {
            try validate(state)

            guard result[state.containerID] == nil else {
                throw WorldContainerRegistryError.containerAlreadyExists
            }

            result[state.containerID] = state
        }

        containers = result
    }

    private func persist(
        _ values: [UUID: WorldContainerState]
    ) throws {
        let sorted = values.values.sorted {
            $0.containerID.uuidString < $1.containerID.uuidString
        }

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(sorted)

        let directory = fileURL.deletingLastPathComponent()

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        try data.write(to: fileURL, options: .atomic)
    }
}
