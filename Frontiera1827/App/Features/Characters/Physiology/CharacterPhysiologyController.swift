
import Foundation

final class CharacterPhysiologyController {

    private(set) var state: CharacterPhysiologyState

    init(state: CharacterPhysiologyState = CharacterPhysiologyState()) {
        self.state = state
    }

    // MARK: - Simulation

    func update(
        to date: Date,
        weather: WorldWeatherState,
        activity: CharacterActivityLevel
    ) {
        let elapsedSeconds = date.timeIntervalSince(state.lastUpdate)

        guard elapsedSeconds.isFinite, elapsedSeconds > 0 else {
            return
        }

        state.advance(
            seconds: elapsedSeconds,
            activity: activity,
            weather: weather
        )
    }

    // MARK: - Food and Water

    func eat(calories: Double) {
        state.consumeFood(calories: calories)
    }

    func drink(milliliters: Double) {
        state.drinkWater(milliliters: milliliters)
    }

    // MARK: - Rest

    func rest(for seconds: Double) {
        state.rest(seconds: seconds, sleeping: false)
    }

    func sleep(for seconds: Double) {
        state.rest(seconds: seconds, sleeping: true)
    }

    // MARK: - Current Condition

    var currentCondition: CharacterPhysiologicalCondition {
        state.condition
    }

    var hydration: Double {
        state.hydration
    }

    var energy: Double {
        state.energy
    }

    var fatigue: Double {
        state.fatigue
    }

    var bodyTemperature: Double {
        state.bodyTemperatureCelsius
    }

    var needsWater: Bool {
        state.hydration <= 35
    }

    var needsFood: Bool {
        state.energy <= 30
    }

    var needsSleep: Bool {
        state.fatigue >= 70
    }

    var requiresMedicalAttention: Bool {
        state.isDehydrated
            || state.isOverheated
            || state.isHypothermic
    }
}

