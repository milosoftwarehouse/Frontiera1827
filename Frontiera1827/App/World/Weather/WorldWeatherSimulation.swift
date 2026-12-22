
import Foundation

// MARK: - Regional Climate

struct WorldClimateProfile: Codable, Equatable {

    var winterTemperature: Double
    var springTemperature: Double
    var summerTemperature: Double
    var autumnTemperature: Double

    var averageHumidity: Double
    var averagePressure: Double
    var averageWindSpeed: Double

    var precipitationFrequency: Double

    init(
        winterTemperature: Double = 2,
        springTemperature: Double = 14,
        summerTemperature: Double = 28,
        autumnTemperature: Double = 13,
        averageHumidity: Double = 55,
        averagePressure: Double = 1013.25,
        averageWindSpeed: Double = 3,
        precipitationFrequency: Double = 0.3
    ) {
        self.winterTemperature = winterTemperature
        self.springTemperature = springTemperature
        self.summerTemperature = summerTemperature
        self.autumnTemperature = autumnTemperature
        self.averageHumidity = min(max(averageHumidity, 0), 100)
        self.averagePressure = min(max(averagePressure, 800), 1100)
        self.averageWindSpeed = max(0, averageWindSpeed)
        self.precipitationFrequency = min(max(precipitationFrequency, 0), 1)
    }

    func averageTemperature(for season: WorldSeason) -> Double {
        switch season {
        case .winter: return winterTemperature
        case .spring: return springTemperature
        case .summer: return summerTemperature
        case .autumn: return autumnTemperature
        }
    }
}

// MARK: - Weather Simulation

struct WorldWeatherSimulation: Codable {

    private(set) var state: WorldWeatherState
    private(set) var climate: WorldClimateProfile

    private(set) var regionSeed: UInt64

    init(
        initialState: WorldWeatherState = WorldWeatherState(),
        climate: WorldClimateProfile = WorldClimateProfile(),
        regionSeed: UInt64 = 1827
    ) {
        self.state = initialState
        self.climate = climate
        self.regionSeed = regionSeed
    }

    // MARK: - Main Update

    mutating func update(
        to date: Date,
        season: WorldSeason
    ) {
        let elapsedHours = max(
            0,
            date.timeIntervalSince(state.updatedAt) / 3600
        )

        guard elapsedHours > 0 else {
            return
        }

        let target = calculateAtmosphericConditions(
            at: date,
            season: season
        )

        let smoothing = 1 - exp(-elapsedHours / 8)

        state.temperatureCelsius +=
            (target.temperature - state.temperatureCelsius) * smoothing

        state.humidityPercentage +=
            (target.humidity - state.humidityPercentage) * smoothing

        state.pressureHectopascals +=
            (target.pressure - state.pressureHectopascals) * smoothing

        state.windSpeedMetersPerSecond +=
            (target.windSpeed - state.windSpeedMetersPerSecond) * smoothing

        state.cloudCoveragePercentage +=
            (target.cloudCoverage - state.cloudCoveragePercentage) * smoothing

        state.precipitationMillimetersPerHour +=
            (target.precipitation - state.precipitationMillimetersPerHour) * smoothing

        state.visibilityKilometers +=
            (target.visibility - state.visibilityKilometers) * smoothing

        state.snowfallMillimetersPerHour =
            target.snowfall * smoothing +
            (state.snowfallMillimetersPerHour ?? 0) * (1 - smoothing)

        state.windDirection = target.windDirection

        state.dewPointCelsius = calculateDewPoint(
            temperature: state.temperatureCelsius,
            humidity: state.humidityPercentage
        )

        state.updateCondition(
            determineCondition(
                temperature: state.temperatureCelsius,
                humidity: state.humidityPercentage,
                precipitation: state.precipitationMillimetersPerHour,
                snowfall: state.snowfallMillimetersPerHour ?? 0,
                cloudCoverage: state.cloudCoveragePercentage,
                visibility: state.visibilityKilometers,
                windSpeed: state.windSpeedMetersPerSecond
            )
        )

        state.updateTimestamp(to: date)
    }

    // MARK: - Atmospheric Conditions

    private func calculateAtmosphericConditions(
        at date: Date,
        season: WorldSeason
    ) -> AtmosphericTargets {

        let timestamp = date.timeIntervalSince1970 / 3600

        let dailyCycle = sin(
            2 * Double.pi * (timestamp / 24 - 0.375)
        )

        let slowCycle = sin(
            2 * Double.pi * timestamp / 168 +
            phase(offset: 1)
        )

        let weatherCycle = sin(
            2 * Double.pi * timestamp / 72 +
            phase(offset: 2)
        )

        let seasonalTemperature = climate.averageTemperature(
            for: season
        )

        let temperature =
            seasonalTemperature +
            dailyCycle * 5 +
            slowCycle * 2

        let humidity = min(
            100,
            max(
                0,
                climate.averageHumidity +
                weatherCycle * 15 +
                slowCycle * 8
            )
        )

        let pressure = min(
            1100,
            max(
                800,
                climate.averagePressure +
                weatherCycle * 9 +
                slowCycle * 5
            )
        )

        let windSpeed = max(
            0,
            climate.averageWindSpeed +
            abs(weatherCycle) * 4 +
            abs(slowCycle) * 2
        )

        let precipitationProbability =
            climate.precipitationFrequency *
            humidity / 100 *
            (1 + max(0, 1013 - pressure) / 30)

        let precipitation: Double

        if precipitationProbability > 0.65 {
            precipitation = min(
                40,
                (precipitationProbability - 0.55) * 18
            )
        } else {
            precipitation = 0
        }

        let snowfall = temperature <= 0
            ? precipitation * 0.8
            : 0

        let cloudCoverage = min(
            100,
            max(
                0,
                humidity * 0.65 +
                max(0, 1013 - pressure) * 2
            )
        )

        let visibility: Double

        if humidity > 95 && windSpeed < 3 {
            visibility = 0.5
        } else if precipitation > 15 {
            visibility = 2
        } else if cloudCoverage > 90 {
            visibility = 8
        } else {
            visibility = 20
        }

        return AtmosphericTargets(
            temperature: temperature,
            humidity: humidity,
            pressure: pressure,
            windSpeed: windSpeed,
            cloudCoverage: cloudCoverage,
            precipitation: precipitation,
            snowfall: snowfall,
            visibility: visibility,
            windDirection: determineWindDirection(
                at: timestamp
            )
        )
    }

    // MARK: - Condition Classification

    private func determineCondition(
        temperature: Double,
        humidity: Double,
        precipitation: Double,
        snowfall: Double,
        cloudCoverage: Double,
        visibility: Double,
        windSpeed: Double
    ) -> WorldWeatherCondition {

        if visibility <= 1 && temperature <= 0 {
            return .freezingFog
        }

        if visibility <= 1 {
            return .fog
        }

        if windSpeed >= 20 && humidity < 35 {
            return .sandstorm
        }

        if snowfall > 15 {
            return .heavySnow
        }

        if snowfall > 0.5 {
            return .snow
        }

        if precipitation > 20 {
            return .heavyRain
        }

        if precipitation > 0 {
            return .rain
        }

        if cloudCoverage >= 90 {
            return .overcast
        }

        if cloudCoverage >= 65 {
            return .cloudy
        }

        if cloudCoverage >= 30 {
            return .partlyCloudy
        }

        if cloudCoverage >= 10 {
            return .mostlyClear
        }

        return .clear
    }

    // MARK: - Wind

    private func determineWindDirection(
        at timestamp: Double
    ) -> WorldWindDirection {

        let directions: [WorldWindDirection] = [
            .north,
            .northEast,
            .east,
            .southEast,
            .south,
            .southWest,
            .west,
            .northWest
        ]

        let interval = Int(timestamp / 12)
        let index = abs(interval &+ Int(regionSeed % 8)) % directions.count

        return directions[index]
    }

    // MARK: - Dew Point

    private func calculateDewPoint(
        temperature: Double,
        humidity: Double
    ) -> Double {

        guard humidity > 0 else {
            return temperature - 30
        }

        let a = 17.27
        let b = 237.7

        let gamma = log(humidity / 100) +
            (a * temperature) / (b + temperature)

        return (b * gamma) / (a - gamma)
    }

    // MARK: - Deterministic Variation

    private func phase(offset: Double) -> Double {
        let value = Double(regionSeed % 10000) / 10000
        return 2 * Double.pi * (value + offset * 0.37)
    }
}

// MARK: - Internal Targets

private struct AtmosphericTargets {
    let temperature: Double
    let humidity: Double
    let pressure: Double
    let windSpeed: Double
    let cloudCoverage: Double
    let precipitation: Double
    let snowfall: Double
    let visibility: Double
    let windDirection: WorldWindDirection
}

