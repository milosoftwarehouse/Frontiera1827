import Foundation

enum CharacterPhysiologyServiceError: LocalizedError {
    case characterNotRegistered
    case characterAlreadyRegistered

    var errorDescription: String? {
        switch self {
        case .characterNotRegistered:
            return "Il personaggio non è registrato nel sistema fisiologico."
        case .characterAlreadyRegistered:
            return "Il personaggio è già registrato nel sistema fisiologico."
        }
    }
}

/// Coordina gli aggiornamenti fisiologici dei personaggi registrati.
final class CharacterPhysiologyService {

    private var controllers: [UUID: CharacterPhysiologyController]
    private let store: CharacterPhysiologyStore

    init(store: CharacterPhysiologyStore) {
        self.store = store
        self.controllers = [:]
    }

    // MARK: - Registrazione

    @discardableResult
    func register(
        characterID: UUID,
        initialState: CharacterPhysiologyState = CharacterPhysiologyState()
    ) throws -> CharacterPhysiologyController {

        guard controllers[characterID] == nil else {
            throw CharacterPhysiologyServiceError.characterAlreadyRegistered
        }

        let controller: CharacterPhysiologyController

        if store.hasSave(characterID: characterID) {
            let savedState = try store.load(characterID: characterID)
            controller = CharacterPhysiologyController(state: savedState)
        } else {
            controller = CharacterPhysiologyController(state: initialState)
            try store.save(controller.state, characterID: characterID)
        }

        controllers[characterID] = controller
        return controller
    }

    // MARK: - Accesso

    func controller(
        for characterID: UUID
    ) throws -> CharacterPhysiologyController {

        guard let controller = controllers[characterID] else {
            throw CharacterPhysiologyServiceError.characterNotRegistered
        }

        return controller
    }

    var registeredCharacterIDs: [UUID] {
        Array(controllers.keys)
    }

    var registeredCharacterCount: Int {
        controllers.count
    }

    // MARK: - Simulazione

    func updateCharacter(
        characterID: UUID,
        to date: Date,
        weather: WorldWeatherState,
        activity: CharacterActivityLevel
    ) throws {

        let controller = try self.controller(for: characterID)

        controller.update(
            to: date,
            weather: weather,
            activity: activity
        )
    }

    func updateAllCharacters(
        to date: Date,
        weather: WorldWeatherState,
        activities: [UUID: CharacterActivityLevel]
    ) {

        for (characterID, controller) in controllers {
            let activity = activities[characterID] ?? .resting

            controller.update(
                to: date,
                weather: weather,
                activity: activity
            )
        }
    }

    // MARK: - Persistenza

    func saveCharacter(characterID: UUID) throws {
        let controller = try self.controller(for: characterID)

        try store.save(
            controller.state,
            characterID: characterID
        )
    }

    func saveAll() throws {
        for (characterID, controller) in controllers {
            try store.save(
                controller.state,
                characterID: characterID
            )
        }
    }

    // MARK: - Rimozione

    func unregister(
        characterID: UUID,
        deleteSave: Bool = false
    ) throws {

        guard controllers[characterID] != nil else {
            throw CharacterPhysiologyServiceError.characterNotRegistered
        }

        if deleteSave {
            try store.delete(characterID: characterID)
        }

        controllers.removeValue(forKey: characterID)
    }
}
