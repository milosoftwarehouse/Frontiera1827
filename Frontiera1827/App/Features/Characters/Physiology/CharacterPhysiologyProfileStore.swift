import Foundation

enum CharacterPhysiologyProfileStoreError: LocalizedError {
    case profileNotFound
    case invalidProfileData

    var errorDescription: String? {
        switch self {
        case .profileNotFound:
            return "Nessun profilo fisiologico trovato."
        case .invalidProfileData:
            return "Il profilo fisiologico salvato non è valido."
        }
    }
}

/// Conserva i profili biologici separatamente dalle condizioni fisiologiche correnti.
final class CharacterPhysiologyProfileStore {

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
                .appendingPathComponent("Profiles", isDirectory: true)
        }

        try FileManager.default.createDirectory(
            at: self.directoryURL,
            withIntermediateDirectories: true
        )
    }

    // MARK: - Salvataggio

    func save(
        _ profile: CharacterPhysiologyProfile,
        characterID: UUID
    ) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        let data = try encoder.encode(profile)

        try data.write(
            to: fileURL(for: characterID),
            options: .atomic
        )
    }

    // MARK: - Caricamento

    func load(
        characterID: UUID
    ) throws -> CharacterPhysiologyProfile {
        let url = fileURL(for: characterID)

        guard FileManager.default.fileExists(atPath: url.path) else {
            throw CharacterPhysiologyProfileStoreError.profileNotFound
        }

        do {
            let data = try Data(contentsOf: url)

            let profile = try JSONDecoder().decode(
                CharacterPhysiologyProfile.self,
                from: data
            )

            guard profile.bodyMassKilograms.isFinite,
                profile.heightCentimeters.isFinite,
                profile.basalCaloriesPerDay.isFinite,
                profile.waterRequirementMillilitersPerDay.isFinite,
                profile.thermalResistance.isFinite,
                profile.heatTolerance.isFinite,
                profile.coldTolerance.isFinite
            else {
                throw CharacterPhysiologyProfileStoreError.invalidProfileData
            }

            return profile
        } catch let error as CharacterPhysiologyProfileStoreError {
            throw error
        } catch {
            throw CharacterPhysiologyProfileStoreError.invalidProfileData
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

    func hasProfile(characterID: UUID) -> Bool {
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
