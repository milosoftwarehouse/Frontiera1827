import Foundation

enum CharacterActivityLevel: String, Codable {
    case resting
    case light
    case moderate
    case intense
    case extreme

    var energyConsumptionMultiplier: Double {
        switch self {
        case .resting: return 0.8
        case .light: return 1.0
        case .moderate: return 1.5
        case .intense: return 2.2
        case .extreme: return 3.2
        }
    }

    var hydrationConsumptionMultiplier: Double {
        switch self {
        case .resting: return 0.7
        case .light: return 1.0
        case .moderate: return 1.5
        case .intense: return 2.2
        case .extreme: return 3.0
        }
    }
}

// MARK: - Recovery Mode

enum CharacterRecoveryMode: String, Codable {
    case none
    case resting
    case sleeping
}

// MARK: - Physiological Condition

enum CharacterPhysiologicalCondition: String, Codable {
    case normal
    case hungry
    case starving
    case thirsty
    case dehydrated
    case exhausted
    case overheated
    case hypothermia
}

// MARK: - Physiological State

struct CharacterPhysiologyState: Codable {

    private(set) var hydration: Double
    private(set) var energy: Double
    private(set) var fatigue: Double
    private(set) var bodyTemperatureCelsius: Double
    private(set) var caloriesConsumed: Double
    private(set) var waterConsumedMilliliters: Double
    private(set) var lastUpdate: Date

    init(
        hydration: Double = 100,
        energy: Double = 100,
        fatigue: Double = 0,
        bodyTemperatureCelsius: Double = 37,
        lastUpdate: Date = Date()
    ) {
        self.hydration = Self.clamp(
            hydration,
            minimum: 0,
            maximum: 100
        )

        self.energy = Self.clamp(
            energy,
            minimum: 0,
            maximum: 100
        )

        self.fatigue = Self.clamp(
            fatigue,
            minimum: 0,
            maximum: 100
        )

        self.bodyTemperatureCelsius = Self.clamp(
            bodyTemperatureCelsius,
            minimum: 30,
            maximum: 43
        )

        self.caloriesConsumed = 0
        self.waterConsumedMilliliters = 0
        self.lastUpdate = lastUpdate
    }

    // MARK: - Clock Synchronization

    mutating func synchronizeClock(to date: Date) {
        guard date.timeIntervalSince1970.isFinite else {
            return
        }

        lastUpdate = date
    }

    // MARK: - Physiological Update

    mutating func advance(
        seconds: Double,
        activity: CharacterActivityLevel,
        weather: WorldWeatherState,
        recovery: CharacterRecoveryMode = .none
    ) {
        guard seconds.isFinite, seconds > 0 else {
            return
        }

        let hours = seconds / 3600

        // MARK: Energy Consumption

        let energyLoss = 1.2
            * activity.energyConsumptionMultiplier
            * hours

        energy = Self.clamp(
            energy - energyLoss,
            minimum: 0,
            maximum: 100
        )

        // MARK: Hydration Consumption

        let heatMultiplier =
            weather.temperatureCelsius > 28 ? 1.5 : 1.0

        let coldMultiplier =
            weather.temperatureCelsius < 5 ? 1.2 : 1.0

        let hydrationLoss = 1.0
            * activity.hydrationConsumptionMultiplier
            * hours
            * heatMultiplier
            * coldMultiplier

        hydration = Self.clamp(
            hydration - hydrationLoss,
            minimum: 0,
            maximum: 100
        )

        // MARK: Fatigue Accumulation

        let fatigueGain: Double

        if weather.temperatureCelsius < 5 {
            fatigueGain = 0.4 * coldMultiplier * hours
        } else {
            fatigueGain = 0.25
                * activity.energyConsumptionMultiplier
                * hours
        }

        fatigue = Self.clamp(
            fatigue + fatigueGain,
            minimum: 0,
            maximum: 100
        )

        // MARK: Rest and Sleep Recovery

        switch recovery {

        case .none:
            break

        case .resting:
            fatigue = Self.clamp(
                fatigue - 3.0 * hours,
                minimum: 0,
                maximum: 100
            )

        case .sleeping:
            fatigue = Self.clamp(
                fatigue - 12.0 * hours,
                minimum: 0,
                maximum: 100
            )

            energy = Self.clamp(
                energy + 5.0 * hours,
                minimum: 0,
                maximum: 100
            )
        }

        // MARK: Body Temperature

        let environmentalTemperature =
            weather.temperatureCelsius

        let temperatureDifference =
            environmentalTemperature - 20

        let temperatureChangePerHour = Self.clamp(
            temperatureDifference * 0.0008,
            minimum: -0.15,
            maximum: 0.15
        )
        let exposureEffect = temperatureChangePerHour * hours

        bodyTemperatureCelsius = Self.clamp(
            bodyTemperatureCelsius + exposureEffect,
            minimum: 30,
            maximum: 43
        )

        // MARK: Clock

        lastUpdate = lastUpdate.addingTimeInterval(seconds)
    }

    // MARK: - Food and Water

    mutating func consumeFood(calories: Double) {
        guard calories.isFinite, calories > 0 else {
            return
        }

        energy = Self.clamp(
            energy + calories / 25,
            minimum: 0,
            maximum: 100
        )

        caloriesConsumed += calories
    }

    mutating func drinkWater(milliliters: Double) {
        guard milliliters.isFinite, milliliters > 0 else {
            return
        }

        hydration = Self.clamp(
            hydration + milliliters / 50,
            minimum: 0,
            maximum: 100
        )

        waterConsumedMilliliters += milliliters
    }

    // MARK: - Direct Rest and Sleep

    mutating func rest(seconds: Double, sleeping: Bool) {
        guard seconds.isFinite, seconds > 0 else {
            return
        }

        let hours = seconds / 3600
        let recoveryRate = sleeping ? 12.0 : 3.0

        fatigue = Self.clamp(
            fatigue - recoveryRate * hours,
            minimum: 0,
            maximum: 100
        )

        if sleeping {
            energy = Self.clamp(
                energy + 5.0 * hours,
                minimum: 0,
                maximum: 100
            )
        }

        lastUpdate = lastUpdate.addingTimeInterval(seconds)
    }

    // MARK: - Conditions

    var condition: CharacterPhysiologicalCondition {
        if bodyTemperatureCelsius <= 35 {
            return .hypothermia
        }

        if bodyTemperatureCelsius >= 39 {
            return .overheated
        }

        if hydration <= 15 {
            return .dehydrated
        }

        if hydration <= 35 {
            return .thirsty
        }

        if energy <= 10 {
            return .starving
        }

        if energy <= 30 {
            return .hungry
        }

        if fatigue >= 90 {
            return .exhausted
        }

        return .normal
    }

    var isDehydrated: Bool {
        hydration <= 15
    }

    var isExhausted: Bool {
        fatigue >= 90
    }

    var isOverheated: Bool {
        bodyTemperatureCelsius >= 39
    }

    var isHypothermic: Bool {
        bodyTemperatureCelsius <= 35
    }

    // MARK: - Utilities

    private static func clamp(
        _ value: Double,
        minimum: Double,
        maximum: Double
    ) -> Double {
        min(maximum, max(minimum, value))
    }
}

