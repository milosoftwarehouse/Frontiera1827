import Foundation

// MARK: - Condizioni meteorologiche

enum WorldWeatherCondition: String, Codable, CaseIterable, Identifiable {
    case clear
    case mostlyClear
    case partlyCloudy
    case cloudy
    case overcast
    case drizzle
    case rain
    case heavyRain
    case thunderstorm
    case hail
    case snow
    case heavySnow
    case sleet
    case fog
    case freezingFog
    case dust
    case sandstorm

    var id: String { rawValue }

    var italianName: String {
        switch self {
        case .clear: return "Sereno"
        case .mostlyClear: return "Prevalentemente sereno"
        case .partlyCloudy: return "Parzialmente nuvoloso"
        case .cloudy: return "Nuvoloso"
        case .overcast: return "Coperto"
        case .drizzle: return "Pioviggine"
        case .rain: return "Pioggia"
        case .heavyRain: return "Pioggia intensa"
        case .thunderstorm: return "Temporale"
        case .hail: return "Grandine"
        case .snow: return "Neve"
        case .heavySnow: return "Neve intensa"
        case .sleet: return "Nevischio"
        case .fog: return "Nebbia"
        case .freezingFog: return "Nebbia gelata"
        case .dust: return "Polvere nell'aria"
        case .sandstorm: return "Tempesta di sabbia"
        }
    }

    var producesPrecipitation: Bool {
        switch self {
        case .drizzle, .rain, .heavyRain,
            .thunderstorm, .hail, .snow,
            .heavySnow, .sleet:
            return true
        default:
            return false
        }
    }
}

// MARK: - Direzione del vento

enum WorldWindDirection: String, Codable, CaseIterable, Identifiable {
    case north
    case northEast
    case east
    case southEast
    case south
    case southWest
    case west
    case northWest
    case variable
    case calm

    var id: String { rawValue }

    var italianName: String {
        switch self {
        case .north: return "Nord"
        case .northEast: return "Nord-est"
        case .east: return "Est"
        case .southEast: return "Sud-est"
        case .south: return "Sud"
        case .southWest: return "Sud-ovest"
        case .west: return "Ovest"
        case .northWest: return "Nord-ovest"
        case .variable: return "Variabile"
        case .calm: return "Calma"
        }
    }
}

// MARK: - Stato atmosferico

/// Rappresenta le misure atmosferiche e i valori derivati usati dalla simulazione.
struct WorldWeatherState: Codable, Equatable {

    var condition: WorldWeatherCondition

    // Temperatura in gradi Celsius.
    var temperatureCelsius: Double

    // Umidità relativa da 0 a 100%.
    var humidityPercentage: Double

    // Velocità del vento in metri al secondo.
    var windSpeedMetersPerSecond: Double

    var windDirection: WorldWindDirection

    // Precipitazioni in millimetri all’ora.
    var precipitationMillimetersPerHour: Double

    // Copertura nuvolosa da 0 a 100%.
    var cloudCoveragePercentage: Double

    // Visibilità in chilometri.
    var visibilityKilometers: Double

    // Pressione atmosferica in ettopascal.
    var pressureHectopascals: Double

    // Misure atmosferiche facoltative.
    var dewPointCelsius: Double?
    var snowfallMillimetersPerHour: Double?

    var updatedAt: Date

    init(
        condition: WorldWeatherCondition = .clear,
        temperatureCelsius: Double = 20,
        humidityPercentage: Double = 50,
        windSpeedMetersPerSecond: Double = 0,
        windDirection: WorldWindDirection = .calm,
        precipitationMillimetersPerHour: Double = 0,
        cloudCoveragePercentage: Double = 0,
        visibilityKilometers: Double = 20,
        pressureHectopascals: Double = 1013.25,
        dewPointCelsius: Double? = nil,
        snowfallMillimetersPerHour: Double? = nil,
        updatedAt: Date = Date()
    ) {
        self.condition = condition

        self.temperatureCelsius = Self.validValue(
            temperatureCelsius,
            fallback: 20
        )

        self.humidityPercentage = Self.clamped(
            humidityPercentage,
            minimum: 0,
            maximum: 100,
            fallback: 50
        )

        self.windSpeedMetersPerSecond = Self.clamped(
            windSpeedMetersPerSecond,
            minimum: 0,
            maximum: 150,
            fallback: 0
        )

        self.windDirection = windDirection

        self.precipitationMillimetersPerHour = Self.clamped(
            precipitationMillimetersPerHour,
            minimum: 0,
            maximum: 500,
            fallback: 0
        )

        self.cloudCoveragePercentage = Self.clamped(
            cloudCoveragePercentage,
            minimum: 0,
            maximum: 100,
            fallback: 0
        )

        self.visibilityKilometers = Self.clamped(
            visibilityKilometers,
            minimum: 0,
            maximum: 100,
            fallback: 20
        )

        self.pressureHectopascals = Self.clamped(
            pressureHectopascals,
            minimum: 800,
            maximum: 1100,
            fallback: 1013.25
        )

        self.dewPointCelsius = dewPointCelsius.flatMap {
            $0.isFinite ? $0 : nil
        }

        self.snowfallMillimetersPerHour = snowfallMillimetersPerHour.flatMap {
            $0.isFinite ? max(0, $0) : nil
        }

        self.updatedAt = updatedAt
    }

    // MARK: - Informazioni derivate

    var isPrecipitating: Bool {
        precipitationMillimetersPerHour > 0 || (snowfallMillimetersPerHour ?? 0) > 0
    }

    var isWindy: Bool {
        windSpeedMetersPerSecond >= 8
    }

    var isFoggy: Bool {
        condition == .fog || condition == .freezingFog
    }

    var isFreezing: Bool {
        temperatureCelsius <= 0
    }

    var windSpeedKilometersPerHour: Double {
        windSpeedMetersPerSecond * 3.6
    }

    var estimatedWindChillCelsius: Double {
        let temperature = temperatureCelsius
        let wind = windSpeedKilometersPerHour

        guard temperature <= 10, wind >= 4.8 else {
            return temperature
        }

        let windPower = pow(wind, 0.16)

        return 13.12
            + 0.6215 * temperature
            - 11.37 * windPower
            + 0.3965 * temperature * windPower
    }

    // MARK: - Aggiornamenti

    mutating func updateTimestamp(to date: Date) {
        updatedAt = date
    }

    mutating func updateCondition(
        _ newCondition: WorldWeatherCondition
    ) {
        condition = newCondition
    }

    mutating func updateTemperature(_ temperature: Double) {
        guard temperature.isFinite else {
            return
        }

        temperatureCelsius = temperature
    }

    // MARK: - Funzioni di verifica

    private static func validValue(
        _ value: Double,
        fallback: Double
    ) -> Double {
        value.isFinite ? value : fallback
    }

    private static func clamped(
        _ value: Double,
        minimum: Double,
        maximum: Double,
        fallback: Double
    ) -> Double {
        guard value.isFinite else {
            return fallback
        }

        return min(max(value, minimum), maximum)
    }
}
