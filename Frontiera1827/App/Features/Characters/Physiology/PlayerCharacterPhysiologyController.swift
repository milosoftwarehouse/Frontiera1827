import Foundation

/// Sincronizza la fisiologia del protagonista con l’orologio del mondo.
final class PlayerCharacterPhysiologyController {

    private(set) var character: PlayerCharacter

    init(character: PlayerCharacter) {
        self.character = character
    }

    // MARK: - Sincronizzazione dell’orologio

    func synchronizeClock(to date: Date) {
        var state = character.physiologyState
        state.synchronizeClock(to: date)
        character.physiologyState = state
    }

    // MARK: - Simulazione ambientale

    func update(
        to date: Date,
        weather: WorldWeatherState,
        activity: CharacterActivityLevel,
        recovery: CharacterRecoveryMode = .none
    ) {
        let elapsedSeconds = date.timeIntervalSince(
            character.physiologyState.lastUpdate
        )

        guard elapsedSeconds.isFinite, elapsedSeconds > 0 else {
            return
        }

        var state = character.physiologyState

        state.advance(
            seconds: elapsedSeconds,
            activity: activity,
            weather: weather,
            recovery: recovery
        )

        character.physiologyState = state
    }

    // MARK: - Cibo e acqua

    func eat(calories: Double) {
        var state = character.physiologyState
        state.consumeFood(calories: calories)
        character.physiologyState = state
    }

    func drink(milliliters: Double) {
        var state = character.physiologyState
        state.drinkWater(milliliters: milliliters)
        character.physiologyState = state
    }

    // MARK: - Riposo e sonno

    func rest(for seconds: Double) {
        var state = character.physiologyState
        state.rest(seconds: seconds, sleeping: false)
        character.physiologyState = state
    }

    func sleep(for seconds: Double) {
        var state = character.physiologyState
        state.rest(seconds: seconds, sleeping: true)
        character.physiologyState = state
    }

    // MARK: - Profilo biologico

    func updateProfile(_ profile: CharacterPhysiologyProfile) {
        character.physiologyProfile = profile
    }

    // MARK: - Dati del personaggio

    func currentCharacter() -> PlayerCharacter {
        character
    }

    func replaceCharacter(_ updatedCharacter: PlayerCharacter) {
        guard updatedCharacter.id == character.id else { return }
        character = updatedCharacter
    }

    var characterID: UUID {
        character.id
    }

    var currentCondition: CharacterPhysiologicalCondition {
        character.physiologyState.condition
    }

    var hydration: Double {
        character.physiologyState.hydration
    }

    var energy: Double {
        character.physiologyState.energy
    }

    var fatigue: Double {
        character.physiologyState.fatigue
    }

    var bodyTemperature: Double {
        character.physiologyState.bodyTemperatureCelsius
    }

    var needsWater: Bool {
        character.physiologyState.hydration <= 35
    }

    var needsFood: Bool {
        character.physiologyState.energy <= 30
    }

    var needsSleep: Bool {
        character.physiologyState.fatigue >= 70
    }
}
