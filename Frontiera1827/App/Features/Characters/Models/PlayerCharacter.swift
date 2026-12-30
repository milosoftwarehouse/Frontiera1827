import Foundation

enum CharacterAttribute: String, CaseIterable, Codable, Identifiable {
    case corpo = "Corpo"
    case agilita = "Agilità"
    case mente = "Mente"
    case volonta = "Volontà"
    case socialita = "Socialità"

    var id: String { rawValue }
}

enum CharacterAbility: String, CaseIterable, Codable, Identifiable {
    case cavalcare = "Cavalcare"
    case sparare = "Sparare"
    case allevare = "Allevare"
    case commerciare = "Commerciare"
    case cucinare = "Cucinare"
    case pescare = "Pescare"
    case cacciare = "Cacciare"
    case costruire = "Costruire"
    case cucire = "Cucire"
    case negoziare = "Negoziare"
    case investigare = "Investigare"
    case guidareCarro = "Guidare un carro"

    var id: String { rawValue }

    var baseAttribute: CharacterAttribute {
        switch self {
        case .cavalcare, .allevare, .cucinare, .costruire:
            return .corpo
        case .sparare, .pescare, .cacciare, .cucire, .guidareCarro:
            return .agilita
        case .commerciare, .negoziare:
            return .socialita
        case .investigare:
            return .mente
        }
    }

    var maximumValue: Int { 5 }
}

struct CharacterJournalEntry: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    var title: String
    var text: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String,
        text: String
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.text = text
    }
}

/// Riunisce identità, attributi, abilità, diario e condizioni del protagonista.
enum StoryQuest: String, Codable, Identifiable {
    case messengerLetter
    case ranch

    var id: String { rawValue }

    func title(isFemale: Bool) -> String {
        switch self {
        case .messengerLetter: isFemale ? "Dolce Ector" : "Dolce Jessie"
        case .ranch: "Un posto da chiamare casa"
        }
    }

    func summary(isFemale: Bool) -> String {
        switch self {
        case .messengerLetter:
            let sender = isFemale ? "Ector Douglas" : "Jessie Cooper"
            return "Un messaggero ti ha consegnato una lettera di \(sender). Dopo tanti anni, ti invita a Pine Ridge. Puoi rileggere la lettera nell’inventario."
        case .ranch:
            return "L’atto lasciato da tuo padre ti assegna un terreno nella radura. Prima di iniziare i lavori, il possesso deve essere registrato a Dunston."
        }
    }

    var objective: String {
        objective(afterCompletedSteps: 0)
    }

    func objective(afterCompletedSteps: Int) -> String {
        switch self {
        case .messengerLetter: "Raggiungi Pine Ridge"
        case .ranch:
            afterCompletedSteps == 0
                ? "Vai a Dunston e registra l’atto presso l’ufficio dello sceriffo"
                : "Atto registrato. Le prossime tappe della costruzione del ranch verranno indicate qui."
        }
    }
}

struct QuestEntry: Codable, Identifiable {
    let quest: StoryQuest
    var isCompleted = false
    var completedSteps: Int? = nil

    var id: StoryQuest { quest }
    var objective: String { quest.objective(afterCompletedSteps: completedSteps ?? 0) }

    mutating func completeCurrentStep() {
        completedSteps = (completedSteps ?? 0) + 1
    }
}

struct PlayerCharacter: Identifiable, Codable {

    let id: UUID

    var firstName: String
    var lastName: String
    var gender: String

    var origin: String
    var country: String

    var skinColor: String
    var eyeColor: String
    var hairColor: String?

    var attributes: [String: Int]
    var abilities: [String: Int]

    var experiencePoints: Int
    var dollars: Int

    private(set) var quests: [QuestEntry] = []

    var hasMessengerLetter: Bool {
        quests.contains { $0.quest == .messengerLetter }
    }

    mutating func startQuest(_ quest: StoryQuest) {
        guard !quests.contains(where: { $0.quest == quest }) else { return }
        quests.insert(QuestEntry(quest: quest), at: 0)
    }

    mutating func completeQuest(_ quest: StoryQuest) {
        guard let index = quests.firstIndex(where: { $0.quest == quest }) else { return }
        quests[index].isCompleted = true
    }

    mutating func completeCurrentQuestStep(_ quest: StoryQuest) {
        guard let index = quests.firstIndex(where: { $0.quest == quest && !$0.isCompleted }) else { return }
        quests[index].completeCurrentStep()
    }

    var journalEntries: [CharacterJournalEntry]
    var encounteredCharacters: [String]
    var visitedLocations: [String]

    // MARK: - Fisiologia

    var physiologyProfile: CharacterPhysiologyProfile
    var physiologyState: CharacterPhysiologyState

    // MARK: - Inizializzazione

    init(
        firstName: String,
        lastName: String,
        gender: String,
        origin: String,
        country: String,
        skinColor: String,
        eyeColor: String,
        hairColor: String? = nil,
        attributes: [String: Int] = [:],
        abilities: [String: Int] = [:],
        experiencePoints: Int = 0,
        dollars: Int = 0,
        journalEntries: [CharacterJournalEntry] = [],
        encounteredCharacters: [String] = [],
        visitedLocations: [String] = [],
        physiologyProfile: CharacterPhysiologyProfile = CharacterPhysiologyProfile(),
        physiologyState: CharacterPhysiologyState = CharacterPhysiologyState()
    ) {
        self.id = UUID()

        self.firstName = firstName
        self.lastName = lastName
        self.gender = gender

        self.origin = origin
        self.country = country

        self.skinColor = skinColor
        self.eyeColor = eyeColor
        self.hairColor = hairColor

        self.attributes = Self.completeAttributes(attributes)
        self.abilities = Self.completeAbilities(abilities)

        self.experiencePoints = experiencePoints
        self.dollars = max(0, dollars)
        self.journalEntries = journalEntries
        self.encounteredCharacters = encounteredCharacters
        self.visitedLocations = visitedLocations

        self.physiologyProfile = physiologyProfile
        self.physiologyState = physiologyState
    }

    // MARK: - Completamento degli attributi

    // Completa gli attributi mancanti senza sovrascrivere i valori già assegnati.
    private static func completeAttributes(
        _ values: [String: Int]
    ) -> [String: Int] {
        var result = values

        for attribute in CharacterAttribute.allCases {
            result[attribute.rawValue] = values[attribute.rawValue] ?? 0
        }

        return result
    }

    // MARK: - Completamento delle abilità

    // I salvataggi precedenti possono omettere le abilità introdotte in seguito.
    private static func completeAbilities(
        _ values: [String: Int]
    ) -> [String: Int] {
        var result = values

        for ability in CharacterAbility.allCases {
            result[ability.rawValue] = values[ability.rawValue] ?? 0
        }

        return result
    }

    // MARK: - Diario e cronologia

    mutating func addJournalEntry(
        title: String,
        text: String,
        date: Date = Date()
    ) {
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanedTitle.isEmpty, !cleanedText.isEmpty else {
            return
        }

        journalEntries.insert(
            CharacterJournalEntry(
                date: date,
                title: cleanedTitle,
                text: cleanedText
            ),
            at: 0
        )
    }

    mutating func recordEncounter(_ name: String) {
        recordUniqueValue(name, in: &encounteredCharacters)
    }

    mutating func recordVisit(_ location: String) {
        recordUniqueValue(location, in: &visitedLocations)
    }

    private func recordUniqueValue(
        _ value: String,
        in collection: inout [String]
    ) {
        let cleanedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanedValue.isEmpty,
            !collection.contains(where: {
                $0.caseInsensitiveCompare(cleanedValue) == .orderedSame
            })
        else {
            return
        }

        collection.append(cleanedValue)
    }

    // MARK: - Codifica e decodifica

    private enum CodingKeys: String, CodingKey {
        case id
        case firstName
        case lastName
        case gender
        case origin
        case country
        case skinColor
        case eyeColor
        case hairColor
        case attributes
        case abilities
        case experiencePoints
        case dollars
        case quests
        case journalEntries
        case encounteredCharacters
        case visitedLocations
        case physiologyProfile
        case physiologyState
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        id =
            try container.decodeIfPresent(
                UUID.self,
                forKey: .id
            ) ?? UUID()

        firstName = try container.decode(
            String.self,
            forKey: .firstName
        )

        lastName = try container.decode(
            String.self,
            forKey: .lastName
        )

        gender = try container.decode(
            String.self,
            forKey: .gender
        )

        origin = try container.decode(
            String.self,
            forKey: .origin
        )

        country = try container.decode(
            String.self,
            forKey: .country
        )

        skinColor = try container.decode(
            String.self,
            forKey: .skinColor
        )

        eyeColor = try container.decode(
            String.self,
            forKey: .eyeColor
        )

        hairColor = try container.decodeIfPresent(
            String.self,
            forKey: .hairColor
        )

        let decodedAttributes =
            try container.decodeIfPresent(
                [String: Int].self,
                forKey: .attributes
            ) ?? [:]

        let decodedAbilities =
            try container.decodeIfPresent(
                [String: Int].self,
                forKey: .abilities
            ) ?? [:]

        attributes = Self.completeAttributes(decodedAttributes)
        abilities = Self.completeAbilities(decodedAbilities)

        experiencePoints =
            try container.decodeIfPresent(
                Int.self,
                forKey: .experiencePoints
            ) ?? 0

        dollars = max(0, try container.decodeIfPresent(Int.self, forKey: .dollars) ?? 0)

        // Prima del diario missioni la consegna era registrata solo nelle preferenze.
        quests = try container.decodeIfPresent([QuestEntry].self, forKey: .quests)
            ?? (UserDefaults.standard.bool(forKey: "frontiera1827.openingMessengerStorySeen")
                ? [QuestEntry(quest: .messengerLetter)] : [])

        journalEntries =
            try container.decodeIfPresent(
                [CharacterJournalEntry].self,
                forKey: .journalEntries
            ) ?? []

        encounteredCharacters =
            try container.decodeIfPresent(
                [String].self,
                forKey: .encounteredCharacters
            ) ?? []

        visitedLocations =
            try container.decodeIfPresent(
                [String].self,
                forKey: .visitedLocations
            ) ?? []

        physiologyProfile =
            try container.decodeIfPresent(
                CharacterPhysiologyProfile.self,
                forKey: .physiologyProfile
            ) ?? CharacterPhysiologyProfile()

        physiologyState =
            try container.decodeIfPresent(
                CharacterPhysiologyState.self,
                forKey: .physiologyState
            ) ?? CharacterPhysiologyState()
    }
}
