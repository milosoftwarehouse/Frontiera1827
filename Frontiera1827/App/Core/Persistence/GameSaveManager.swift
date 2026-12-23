import Foundation

enum GameSessionLocation: String, Codable {
    case camp
    case idle
    case dismantling
    case settingUp
}

struct GameSessionCheckpoint: Codable {
    var location: GameSessionLocation
    var phaseIndex: Int
    var actionProgress: Int
    var bodyCleanliness: Double
    var selectedActivity: CharacterActivityLevel
    var tutorialStep: Int?
    var travel: TravelState? = nil

    static let initial = GameSessionCheckpoint(
        location: .camp,
        phaseIndex: 0,
        actionProgress: 0,
        bodyCleanliness: 100,
        selectedActivity: .resting,
        tutorialStep: nil
    )
}

/// Conserva la fase della sessione e i progressi necessari per riprenderla.
enum GameSaveManager {
    private static let checkpointFileName = "GameSessionCheckpoint.json"

    private static func gameDataDirectory() throws -> URL {
        let applicationSupport = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )

        return applicationSupport.appendingPathComponent(
            "FRONTIERA1827",
            isDirectory: true
        )
    }

    private static func checkpointURL() throws -> URL {
        try gameDataDirectory().appendingPathComponent(checkpointFileName)
    }

    static func saveSessionCheckpoint(_ checkpoint: GameSessionCheckpoint) throws {
        let directory = try gameDataDirectory()
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(checkpoint)
        try data.write(to: directory.appendingPathComponent(checkpointFileName), options: .atomic)
    }

    static func loadSessionCheckpoint() throws -> GameSessionCheckpoint? {
        let url = try checkpointURL()
        guard FileManager.default.fileExists(atPath: url.path) else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(GameSessionCheckpoint.self, from: Data(contentsOf: url))
    }

    static func deleteAllGameData() throws {
        let fileManager = FileManager.default
        let directory = try gameDataDirectory()

        if fileManager.fileExists(atPath: directory.path) {
            try fileManager.removeItem(at: directory)
        }

        PlayerCharacterStore.delete()
        print("GAME SAVE MANAGER: tutti i dati della partita sono stati eliminati.")
    }
}
