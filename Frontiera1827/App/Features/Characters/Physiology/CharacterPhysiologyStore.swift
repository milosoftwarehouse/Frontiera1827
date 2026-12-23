import Foundation

enum CharacterPhysiologyStoreError: LocalizedError {
    case saveNotFound
    case invalidSaveData

    var errorDescription: String? {
        switch self {
        case .saveNotFound:
            return "Nessun salvataggio fisiologico trovato."
        case .invalidSaveData:
            return "I dati fisiologici salvati non sono validi."
        }
    }
}

/// Conserva le condizioni fisiologiche da ripristinare alla ripresa della partita.
final class CharacterPhysiologyStore {

    private let directoryURL: URL

    init(directoryURL: URL? = nil) throws {
        if let directoryURL {
            self.directoryURL = directoryURL
        } else {
            let applicationSupport = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )

            self.directoryURL =
                applicationSupport
                .appendingPathComponent("FRONTIERA1827", isDirectory: true)
                .appendingPathComponent("Characters", isDirectory: true)
                .appendingPathComponent("Physiology", isDirectory: true)
        }

        try FileManager.default.createDirectory(
            at: self.directoryURL,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Salvataggio

    func save(
        _ state: CharacterPhysiologyState,
        characterID: UUID
    ) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data = try encoder.encode(state)

        try data.write(
            to: fileURL(for: characterID),
            options: .atomic
        )
    }

    // MARK: - Caricamento

    func load(
        characterID: UUID
    ) throws -> CharacterPhysiologyState {
        let url = fileURL(for: characterID)

        guard FileManager.default.fileExists(atPath: url.path) else {
            throw CharacterPhysiologyStoreError.saveNotFound
        }

        do {
            let data = try Data(contentsOf: url)

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            let state = try decoder.decode(
                CharacterPhysiologyState.self,
                from: data
            )

            guard state.hydration.isFinite,
                state.energy.isFinite,
                state.fatigue.isFinite,
                state.bodyTemperatureCelsius.isFinite,
                state.lastUpdate.timeIntervalSince1970.isFinite
            else {
                throw CharacterPhysiologyStoreError.invalidSaveData
            }

            return state
        } catch let error as CharacterPhysiologyStoreError {
            throw error
        } catch {
            throw CharacterPhysiologyStoreError.invalidSaveData
        }
    }

    // MARK: - Eliminazione

    func delete(characterID: UUID) throws {
        let url = fileURL(for: characterID)

        guard FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        try FileManager.default.removeItem(at: url)
    }

    // MARK: - Informazioni

    func hasSave(characterID: UUID) -> Bool {
        FileManager.default.fileExists(
            atPath: fileURL(for: characterID).path
        )
    }

    // MARK: - Funzioni interne

    private func fileURL(for characterID: UUID) -> URL {
        directoryURL
            .appendingPathComponent(characterID.uuidString)
            .appendingPathExtension("json")
    }
}
