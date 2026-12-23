import Foundation

enum HistoricalPoliticalStatus: String, CaseIterable, Identifiable {
    case sovereignState = "Stato sovrano"
    case empire = "Impero"
    case kingdom = "Regno"
    case principality = "Principato"
    case duchy = "Ducato"
    case republic = "Repubblica"
    case federation = "Federazione"
    case confederation = "Confederazione"
    case colony = "Colonia"
    case territory = "Territorio"
    case protectorate = "Protettorato"
    case disputed = "Territorio conteso"
    case indigenousPolity = "Autorità politica indigena"
    case localAuthority = "Autorità locale"

    var id: String { rawValue }
}

enum HistoricalRegion: String, CaseIterable, Identifiable {
    case northAmerica = "Nord America"
    case europe = "Europa"
    case centralAmerica = "Messico e America Centrale"
    case southAmerica = "Sud America"
    case africa = "Africa"
    case asia = "Asia"
    case middleEast = "Medio Oriente"
    case oceania = "Oceania"

    var id: String { rawValue }
}

enum HistoricalVerificationStatus: String, CaseIterable, Identifiable {
    case verified = "Verificato"
    case partial = "Verifica parziale"
    case researchRequired = "Da verificare"

    var id: String { rawValue }
}

/// Descrive il territorio, lo stato politico e il grado di verifica di un’origine.
struct HistoricalOrigin: Identifiable, Hashable {
    let id: String
    let name: String
    let region: HistoricalRegion
    let politicalStatus: HistoricalPoliticalStatus
    let historicalDescription: String
    let playerDescription: String
    let sovereigntyDescription: String
    let verificationStatus: HistoricalVerificationStatus
    let referenceDate: String

    init(
        id: String,
        name: String,
        region: HistoricalRegion,
        politicalStatus: HistoricalPoliticalStatus,
        historicalDescription: String,
        playerDescription: String,
        sovereigntyDescription: String,
        verificationStatus: HistoricalVerificationStatus = .researchRequired,
        referenceDate: String = "31 dicembre 1827"
    ) {
        self.id = id
        self.name = name
        self.region = region
        self.politicalStatus = politicalStatus
        self.historicalDescription = historicalDescription
        self.playerDescription = playerDescription
        self.sovereigntyDescription = sovereigntyDescription
        self.verificationStatus = verificationStatus
        self.referenceDate = referenceDate
    }
}
