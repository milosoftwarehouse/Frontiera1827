import Foundation

enum WorldInspectionPointRegistryError: LocalizedError {
    case duplicateID
    case pointNotFound
    case invalidPoint

    var errorDescription: String? {
        switch self {
        case .duplicateID:
            return "Esiste già un punto di ispezione con questo identificativo."
        case .pointNotFound:
            return "Il punto di ispezione richiesto non esiste."
        case .invalidPoint:
            return "I dati del punto di ispezione non sono validi."
        }
    }
}

/// Organizza i punti di ispezione e ne gestisce la disponibilità.
final class WorldInspectionPointRegistry {

    private var points: [UUID: WorldInspectionPoint] = [:]
    private let store: WorldInspectionPointStore?

    init(store: WorldInspectionPointStore? = nil) {
        self.store = store

        if let store,
            let savedPoints = try? store.load()
        {
            for point in savedPoints where point.isValid {
                points[point.id] = point
            }
        }
    }

    // MARK: - Registrazione

    func register(_ point: WorldInspectionPoint) throws {
        guard point.isValid else {
            throw WorldInspectionPointRegistryError.invalidPoint
        }

        guard points[point.id] == nil else {
            throw WorldInspectionPointRegistryError.duplicateID
        }

        points[point.id] = point
        persist()
    }

    // MARK: - Aggiornamento

    func update(_ point: WorldInspectionPoint) throws {
        guard point.isValid else {
            throw WorldInspectionPointRegistryError.invalidPoint
        }

        guard points[point.id] != nil else {
            throw WorldInspectionPointRegistryError.pointNotFound
        }

        points[point.id] = point
        persist()
    }

    // MARK: - Recupero

    func point(withID id: UUID) -> WorldInspectionPoint? {
        points[id]
    }

    func allPoints() -> [WorldInspectionPoint] {
        Array(points.values)
    }

    func points(in sceneID: String) -> [WorldInspectionPoint] {
        points.values
            .filter {
                $0.sceneID == sceneID && $0.isEnabled
            }
            .sorted {
                $0.createdAt < $1.createdAt
            }
    }

    func points(
        in sceneID: String,
        category: WorldInspectionPointCategory
    ) -> [WorldInspectionPoint] {
        points.values
            .filter {
                $0.sceneID == sceneID && $0.category == category && $0.isEnabled
            }
            .sorted {
                $0.createdAt < $1.createdAt
            }
    }

    // MARK: - Rimozione

    func remove(pointID: UUID) throws {
        guard points[pointID] != nil else {
            throw WorldInspectionPointRegistryError.pointNotFound
        }

        points.removeValue(forKey: pointID)
        persist()
    }

    // MARK: - Consultazione

    func contains(pointID: UUID) -> Bool {
        points[pointID] != nil
    }

    func contains(
        playerCreatedPointIn sceneID: String
    ) -> Bool {
        points.values.contains {
            $0.sceneID == sceneID && $0.isPlayerCreated && $0.isEnabled
        }
    }

    var count: Int {
        points.count
    }

    // MARK: - Persistenza

    private func persist() {
        guard let store else { return }

        do {
            try store.save(Array(points.values))
        } catch {
            print(
                "Errore salvataggio punti di ispezione: \(error.localizedDescription)"
            )
        }
    }
}
