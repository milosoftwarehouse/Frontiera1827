import Foundation

enum WorldInspectionPointStoreError: LocalizedError {
    case saveFileNotFound
    case invalidSaveData

    var errorDescription: String? {
        switch self {
        case .saveFileNotFound:
            return "Il salvataggio dei punti di ispezione non esiste."
        case .invalidSaveData:
            return "I dati dei punti di ispezione non sono validi."
        }
    }
}

/// Salva e ripristina i punti di ispezione del mondo.
final class WorldInspectionPointStore {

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
                .appendingPathComponent("WorldInspectionPoints.json")
        }
    }

    // MARK: - Salvataggio

    func save(_ points: [WorldInspectionPoint]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(points)
        let directory = fileURL.deletingLastPathComponent()

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        try data.write(to: fileURL, options: .atomic)
    }

    // MARK: - Caricamento

    func load() throws -> [WorldInspectionPoint] {
        guard
            FileManager.default.fileExists(
                atPath: fileURL.path
            )
        else {
            throw WorldInspectionPointStoreError.saveFileNotFound
        }

        let data = try Data(contentsOf: fileURL)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let points = try decoder.decode(
            [WorldInspectionPoint].self,
            from: data
        )

        guard points.allSatisfy({ $0.isValid }) else {
            throw WorldInspectionPointStoreError.invalidSaveData
        }

        return points
    }

    // MARK: - Disponibilità

    var hasSave: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }

    // MARK: - Eliminazione

    func deleteSave() throws {
        guard hasSave else { return }
        try FileManager.default.removeItem(at: fileURL)
    }
}
