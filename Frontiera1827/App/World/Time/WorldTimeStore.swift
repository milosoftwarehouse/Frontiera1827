import Foundation

struct WorldTimeSaveData: Codable {
    let clock: WorldClock
    let calendar: WorldCalendar
    let savedAt: Date

    init(
        clock: WorldClock,
        calendar: WorldCalendar,
        savedAt: Date = Date()
    ) {
        self.clock = clock
        self.calendar = calendar
        self.savedAt = savedAt
    }

    func restore() -> WorldTimeSimulation {
        WorldTimeSimulation(
            clock: clock,
            calendar: calendar
        )
    }
}

enum WorldTimeStoreError: LocalizedError {
    case saveFileNotFound
    case invalidSaveData

    var errorDescription: String? {
        switch self {
        case .saveFileNotFound:
            return "Il salvataggio del tempo del mondo non esiste."
        case .invalidSaveData:
            return "I dati temporali del mondo non sono validi."
        }
    }
}

/// Conserva i dati necessari per ripristinare l’orologio del mondo.
final class WorldTimeStore {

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
                .appendingPathComponent("WorldTime.json")
        }
    }

    // MARK: - Salvataggio

    func save(_ simulation: WorldTimeSimulation) throws {
        let saveData = WorldTimeSaveData(
            clock: simulation.clock,
            calendar: simulation.calendar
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

    func load() throws -> WorldTimeSimulation {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw WorldTimeStoreError.saveFileNotFound
        }

        let data = try Data(contentsOf: fileURL)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let saveData = try decoder.decode(
            WorldTimeSaveData.self,
            from: data
        )

        guard saveData.clock.currentDate.timeIntervalSince1970.isFinite else {
            throw WorldTimeStoreError.invalidSaveData
        }

        return saveData.restore()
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
