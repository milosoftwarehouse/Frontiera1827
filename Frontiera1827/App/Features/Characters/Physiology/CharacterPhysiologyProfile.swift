import Foundation

/// Descrive i parametri biologici che influenzano il fabbisogno del personaggio.
struct CharacterPhysiologyProfile: Codable {

    var bodyMassKilograms: Double
    var heightCentimeters: Double
    var ageYears: Int

    var basalCaloriesPerDay: Double
    var waterRequirementMillilitersPerDay: Double

    var thermalResistance: Double
    var heatTolerance: Double
    var coldTolerance: Double

    init(
        bodyMassKilograms: Double = 75,
        heightCentimeters: Double = 175,
        ageYears: Int = 25,
        basalCaloriesPerDay: Double = 1800,
        waterRequirementMillilitersPerDay: Double = 2500,
        thermalResistance: Double = 1,
        heatTolerance: Double = 1,
        coldTolerance: Double = 1
    ) {
        self.bodyMassKilograms = Self.clamp(
            bodyMassKilograms,
            minimum: 25,
            maximum: 250
        )

        self.heightCentimeters = Self.clamp(
            heightCentimeters,
            minimum: 100,
            maximum: 230
        )

        self.ageYears = max(0, min(120, ageYears))

        self.basalCaloriesPerDay = Self.clamp(
            basalCaloriesPerDay,
            minimum: 500,
            maximum: 6000
        )

        self.waterRequirementMillilitersPerDay = Self.clamp(
            waterRequirementMillilitersPerDay,
            minimum: 250,
            maximum: 10000
        )

        self.thermalResistance = Self.clamp(
            thermalResistance,
            minimum: 0.1,
            maximum: 3
        )

        self.heatTolerance = Self.clamp(
            heatTolerance,
            minimum: 0.1,
            maximum: 3
        )

        self.coldTolerance = Self.clamp(
            coldTolerance,
            minimum: 0.1,
            maximum: 3
        )
    }

    // MARK: - Valori derivati

    var bodyMassIndex: Double {
        let heightMeters = heightCentimeters / 100
        return bodyMassKilograms / (heightMeters * heightMeters)
    }

    var dailyEnergyRequirement: Double {
        basalCaloriesPerDay
    }

    var hourlyEnergyRequirement: Double {
        dailyEnergyRequirement / 24
    }

    var hourlyWaterRequirement: Double {
        waterRequirementMillilitersPerDay / 24
    }

    var ageCategory: CharacterAgeCategory {
        switch ageYears {
        case 0..<13:
            return .child
        case 13..<18:
            return .adolescent
        case 18..<60:
            return .adult
        case 60..<75:
            return .senior
        default:
            return .elderly
        }
    }

    // MARK: - Resistenza ambientale

    func effectiveColdResistance(
        clothingInsulation: Double
    ) -> Double {
        max(
            0.05,
            thermalResistance * coldTolerance
                + max(0, clothingInsulation)
        )
    }

    func effectiveHeatResistance(
        clothingBreathability: Double
    ) -> Double {
        max(
            0.05,
            heatTolerance * thermalResistance
                + max(0, clothingBreathability)
        )
    }

    // MARK: - Funzioni di supporto

    private static func clamp(
        _ value: Double,
        minimum: Double,
        maximum: Double
    ) -> Double {
        guard value.isFinite else {
            return minimum
        }

        return min(maximum, max(minimum, value))
    }
}

enum CharacterAgeCategory: String, Codable {
    case child
    case adolescent
    case adult
    case senior
    case elderly
}
