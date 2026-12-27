import Foundation

/// Conserva il personaggio codificato nelle preferenze locali.
enum PlayerCharacterStore {
    private static let storageKey = "FRONTIERA1827_PlayerCharacter"

    static func startNewGame(with character: PlayerCharacter) throws {
        let data = try JSONEncoder().encode(character)
        try GameSaveManager.clearWorld()
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func save(_ character: PlayerCharacter) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(character)
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    static func load() throws -> PlayerCharacter? {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else {
            return nil
        }

        let decoder = JSONDecoder()
        return try decoder.decode(PlayerCharacter.self, from: data)
    }

    static func delete() {
        UserDefaults.standard.removeObject(forKey: storageKey)
    }

    static var hasSavedCharacter: Bool {
        UserDefaults.standard.data(forKey: storageKey) != nil
    }
}
