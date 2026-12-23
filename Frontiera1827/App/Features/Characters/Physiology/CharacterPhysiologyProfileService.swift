import Foundation

enum CharacterPhysiologyProfileServiceError: LocalizedError {
    case characterNotRegistered
    case characterAlreadyRegistered

    var errorDescription: String? {
        switch self {
        case .characterNotRegistered:
            return "Il profilo del personaggio non è registrato."
        case .characterAlreadyRegistered:
            return "Il personaggio possiede già un profilo registrato."
        }
    }
}

/// Associa i profili fisiologici ai personaggi registrati e ne coordina il salvataggio.
final class CharacterPhysiologyProfileService {

    private var profiles: [UUID: CharacterPhysiologyProfile]
    private let store: CharacterPhysiologyProfileStore

    init(store: CharacterPhysiologyProfileStore) {
        self.store = store
        self.profiles = [:]
    }

    // MARK: - Registrazione

    @discardableResult
    func register(
        characterID: UUID,
        initialProfile: CharacterPhysiologyProfile = CharacterPhysiologyProfile()
    ) throws -> CharacterPhysiologyProfile {

        guard profiles[characterID] == nil else {
            throw CharacterPhysiologyProfileServiceError.characterAlreadyRegistered
        }

        let profile: CharacterPhysiologyProfile

        if store.hasProfile(characterID: characterID) {
            profile = try store.load(characterID: characterID)
        } else {
            profile = initialProfile
            try store.save(profile, characterID: characterID)
        }

        profiles[characterID] = profile
        return profile
    }

    // MARK: - Accesso

    func profile(
        for characterID: UUID
    ) throws -> CharacterPhysiologyProfile {

        guard let profile = profiles[characterID] else {
            throw CharacterPhysiologyProfileServiceError.characterNotRegistered
        }

        return profile
    }

    var registeredCharacterIDs: [UUID] {
        Array(profiles.keys)
    }

    var registeredCharacterCount: Int {
        profiles.count
    }

    // MARK: - Aggiornamento

    func update(
        _ profile: CharacterPhysiologyProfile,
        for characterID: UUID
    ) throws {

        guard profiles[characterID] != nil else {
            throw CharacterPhysiologyProfileServiceError.characterNotRegistered
        }

        try store.save(profile, characterID: characterID)
        profiles[characterID] = profile
    }

    // MARK: - Persistenza

    func saveAll() throws {
        for (characterID, profile) in profiles {
            try store.save(profile, characterID: characterID)
        }
    }

    // MARK: - Rimozione

    func unregister(
        characterID: UUID,
        deleteSave: Bool = false
    ) throws {

        guard profiles[characterID] != nil else {
            throw CharacterPhysiologyProfileServiceError.characterNotRegistered
        }

        if deleteSave {
            try store.delete(characterID: characterID)
        }

        profiles.removeValue(forKey: characterID)
    }
}
