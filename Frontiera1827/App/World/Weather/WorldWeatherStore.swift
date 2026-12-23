import Foundation

struct WorldWeatherSaveData: Codable {
    let simulation: WorldWeatherSimulation
    let savedAt: Date

    init(
        simulation: WorldWeatherSimulation,
        savedAt: Date = Date()
    ) {
        self.simulation = simulation
        self.savedAt = savedAt
    }
}

enum WorldWeatherStoreError: LocalizedError {
    case saveFileNotFound
    case invalidSaveData

    var errorDescription: String? {
        switch self {
        case .saveFileNotFound:
            return "Il salvataggio meteorologico non esiste."
        case .invalidSaveData:
            return "I dati meteorologici salvati non sono validi."
        }
    }
}

/// Conserva le condizioni meteorologiche tra due sessioni di gioco.
final class WorldWeatherStore {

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
                .appendingPathComponent("WorldWeather.json")
        }
    }

    // MARK: - Salvataggio

    func save(_ simulation: WorldWeatherSimulation) throws {
        let saveData = WorldWeatherSaveData(
            simulation: simulation
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(saveData)

        let directory = fileURL.deletingLastPathComponent()

        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        try data.write(to: fileURL, options: .atomic)
    }

    // MARK: - Caricamento

    func load() throws -> WorldWeatherSimulation {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw WorldWeatherStoreError.saveFileNotFound
        }

        let data = try Data(contentsOf: fileURL)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let saveData = try decoder.decode(
            WorldWeatherSaveData.self,
            from: data
        )

        guard saveData.simulation.state.temperatureCelsius.isFinite,
            saveData.simulation.state.humidityPercentage.isFinite,
            saveData.simulation.state.windSpeedMetersPerSecond.isFinite,
            saveData.simulation.state.updatedAt.timeIntervalSince1970.isFinite
        else {
            throw WorldWeatherStoreError.invalidSaveData
        }

        return saveData.simulation
    }

    // MARK: - Disponibilità

    var hasSave: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }

    // MARK: - Eliminazione

    func deleteSave() throws {
        guard hasSave else {
            return
        }

        try FileManager.default.removeItem(at: fileURL)
    }
}
