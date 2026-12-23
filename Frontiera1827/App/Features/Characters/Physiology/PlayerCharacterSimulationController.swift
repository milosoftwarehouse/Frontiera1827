import Foundation

/// Coordina il trascorrere del tempo e gli effetti dell’attività sul protagonista.
final class PlayerCharacterSimulationController {

    private let world: WorldSimulationCoordinator
    private let physiology: PlayerCharacterPhysiologyController

    private(set) var currentActivity: CharacterActivityLevel

    init(
        world: WorldSimulationCoordinator,
        character: PlayerCharacter,
        initialActivity: CharacterActivityLevel = .resting
    ) {
        self.world = world
        self.physiology = PlayerCharacterPhysiologyController(
            character: character
        )
        self.currentActivity = initialActivity

        self.physiology.synchronizeClock(to: world.currentDate)
    }

    // MARK: - Attività

    func setActivity(_ activity: CharacterActivityLevel) {
        currentActivity = activity
    }

    // MARK: - Simulazione del tempo

    @discardableResult
    func advanceMinutes(
        _ minutes: Double,
        recovery: CharacterRecoveryMode = .none
    ) throws -> WorldTimeUpdate? {

        guard let update = try world.advanceMinutes(minutes) else {
            return nil
        }

        updatePhysiology(recovery: recovery)
        return update
    }

    @discardableResult
    func advanceHours(
        _ hours: Double,
        recovery: CharacterRecoveryMode = .none
    ) throws -> WorldTimeUpdate? {

        guard let update = try world.advanceHours(hours) else {
            return nil
        }

        updatePhysiology(recovery: recovery)
        return update
    }

    @discardableResult
    func advanceDays(
        _ days: Double,
        recovery: CharacterRecoveryMode = .none
    ) throws -> WorldTimeUpdate? {

        guard let update = try world.advanceDays(days) else {
            return nil
        }

        updatePhysiology(recovery: recovery)
        return update
    }

    // MARK: - Aggiornamento fisiologico

    private func updatePhysiology(
        recovery: CharacterRecoveryMode = .none
    ) {
        physiology.update(
            to: world.currentDate,
            weather: world.currentWeather,
            activity: currentActivity,
            recovery: recovery
        )
    }

    // MARK: - Cibo e acqua

    func eat(calories: Double) {
        physiology.eat(calories: calories)
    }

    func drink(milliliters: Double) {
        physiology.drink(milliliters: milliliters)
    }

    // MARK: - Riposo e sonno immediati

    func rest(for seconds: Double) {
        physiology.rest(for: seconds)
    }

    func sleep(for seconds: Double) {
        physiology.sleep(for: seconds)
    }

    // MARK: - Dati del personaggio

    func currentCharacter() -> PlayerCharacter {
        physiology.currentCharacter()
    }

    func replaceCharacter(_ updatedCharacter: PlayerCharacter) {
        physiology.replaceCharacter(updatedCharacter)
    }

    var characterID: UUID {
        physiology.characterID
    }

    var currentCondition: CharacterPhysiologicalCondition {
        physiology.currentCondition
    }

    var hydration: Double {
        physiology.hydration
    }

    var energy: Double {
        physiology.energy
    }

    var fatigue: Double {
        physiology.fatigue
    }

    var bodyTemperature: Double {
        physiology.bodyTemperature
    }

    var currentDate: Date {
        world.currentDate
    }

    var currentWeather: WorldWeatherState {
        world.currentWeather
    }
}
