import Foundation

struct CharacterPhysicalStateSaveData: Codable {
    let physicalState: CharacterPhysicalState
    let savedAt: Date

    init(
        physicalState: CharacterPhysicalState,
        savedAt: Date = Date()
    ) {
        self.physicalState = physicalState
        self.savedAt = savedAt
    }
}

enum CharacterPhysicalStateStoreError: LocalizedError {
    case saveFileNotFound
    case invalidSaveData

    var errorDescription: String? {
        switch self {
        case .saveFileNotFound:
            return "Il salvataggio dello stato fisico del personaggio non esiste."
        case .invalidSaveData:
            return "I dati dello stato fisico del personaggio non sono validi."
        }
    }
}

/// Salva la posizione e lo stato delle mani associati a ciascun personaggio.
final class CharacterPhysicalStateStore {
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
                .appendingPathComponent("CharacterPhysicalState.json")
        }
    }

    // MARK: - Salvataggio

    func save(_ physicalState: CharacterPhysicalState) throws {
        let saveData = CharacterPhysicalStateSaveData(
            physicalState: physicalState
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

    func load() throws -> CharacterPhysicalState {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            throw CharacterPhysicalStateStoreError.saveFileNotFound
        }

        let data = try Data(contentsOf: fileURL)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let saveData = try decoder.decode(
            CharacterPhysicalStateSaveData.self,
            from: data
        )

        let state = saveData.physicalState

        guard state.heightInMeters.isFinite,
            state.heightInMeters > 0,
            state.armReachInMeters.isFinite,
            state.armReachInMeters > 0,
            state.position.x.isFinite,
            state.position.y.isFinite,
            state.position.z.isFinite
        else {
            throw CharacterPhysicalStateStoreError.invalidSaveData
        }

        return state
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
