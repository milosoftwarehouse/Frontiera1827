import Foundation

enum WorldSeason: String, Codable, CaseIterable, Identifiable {
    case winter
    case spring
    case summer
    case autumn

    var id: String { rawValue }

    var italianName: String {
        switch self {
        case .winter: return "Inverno"
        case .spring: return "Primavera"
        case .summer: return "Estate"
        case .autumn: return "Autunno"
        }
    }
}

struct WorldCalendarEvent: Codable, Equatable, Identifiable {
    let id: UUID
    var title: String
    var date: Date
    var category: String
    var description: String?
    var repeatsAnnually: Bool

    init(
        id: UUID = UUID(),
        title: String,
        date: Date,
        category: String,
        description: String? = nil,
        repeatsAnnually: Bool = false
    ) {
        self.id = id
        self.title = title
        self.date = date
        self.category = category
        self.description = description
        self.repeatsAnnually = repeatsAnnually
    }
}

struct WorldBirthday: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var birthDate: Date

    init(
        id: UUID = UUID(),
        name: String,
        birthDate: Date
    ) {
        self.id = id
        self.name = name
        self.birthDate = birthDate
    }
}

/// Associa stagioni, eventi e compleanni alle date del mondo di gioco.
struct WorldCalendar: Codable {

    private(set) var events: [WorldCalendarEvent]
    private(set) var birthdays: [WorldBirthday]

    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = .gmt
        return value
    }

    init(
        events: [WorldCalendarEvent] = [],
        birthdays: [WorldBirthday] = []
    ) {
        self.events = events
        self.birthdays = birthdays
    }

    // MARK: - Stagioni

    func season(on date: Date) -> WorldSeason {
        let month = calendar.component(.month, from: date)

        switch month {
        case 12, 1, 2:
            return .winter
        case 3, 4, 5:
            return .spring
        case 6, 7, 8:
            return .summer
        default:
            return .autumn
        }
    }

    func currentSeason(using clock: WorldClock) -> WorldSeason {
        season(on: clock.currentDate)
    }

    // MARK: - Eventi

    mutating func addEvent(_ event: WorldCalendarEvent) {
        guard !events.contains(where: { $0.id == event.id }) else {
            return
        }

        events.append(event)
        events.sort { $0.date < $1.date }
    }

    mutating func removeEvent(withID id: UUID) {
        events.removeAll { $0.id == id }
    }

    // Restituisce la prossima ricorrenza senza modificare la data originale.
    func occurrence(of event: WorldCalendarEvent, from date: Date, inclusive: Bool = true) -> WorldCalendarEvent? {
        if event.date > date || (inclusive && event.date == date) { return event }
        guard event.repeatsAnnually else { return nil }
        let components = calendar.dateComponents([.month, .day, .hour, .minute, .second], from: event.date)
        let start = inclusive ? Date(timeIntervalSinceReferenceDate: date.timeIntervalSinceReferenceDate.nextDown) : date
        guard let next = calendar.nextDate(after: start,
                                          matching: components, matchingPolicy: .strict) else { return nil }
        var result = event
        result.date = next
        return result
    }

    func upcomingEvents(
        from date: Date,
        limit: Int = 20
    ) -> [WorldCalendarEvent] {
        Array(events.compactMap { occurrence(of: $0, from: date) }
            .sorted { $0.date < $1.date }
            .prefix(max(0, limit)))
    }

    func events(on date: Date) -> [WorldCalendarEvent] {
        let start = calendar.startOfDay(for: date)
        return events.compactMap { occurrence(of: $0, from: start) }
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date < $1.date }
    }

    // MARK: - Compleanni

    mutating func registerBirthday(_ birthday: WorldBirthday) {
        guard !birthdays.contains(where: { $0.id == birthday.id }) else {
            return
        }

        birthdays.append(birthday)
    }

    mutating func removeBirthday(withID id: UUID) {
        birthdays.removeAll { $0.id == id }
    }

    func age(
        of birthday: WorldBirthday,
        on date: Date
    ) -> Int {
        let birthComponents = calendar.dateComponents(
            [.year, .month, .day],
            from: birthday.birthDate
        )

        let currentComponents = calendar.dateComponents(
            [.year, .month, .day],
            from: date
        )

        guard let birthYear = birthComponents.year,
            let currentYear = currentComponents.year,
            date >= birthday.birthDate
        else {
            return 0
        }

        var years = currentYear - birthYear

        let birthMonth = birthComponents.month ?? 1
        let currentMonth = currentComponents.month ?? 1
        let birthDay = birthComponents.day ?? 1
        let currentDay = currentComponents.day ?? 1

        if currentMonth < birthMonth || (currentMonth == birthMonth && currentDay < birthDay) {
            years -= 1
        }

        return max(0, years)
    }

    func birthdays(on date: Date) -> [WorldBirthday] {
        birthdays.filter {
            calendar.startOfDay(for: $0.birthDate) <= date
                && calendar.component(.month, from: $0.birthDate) == calendar.component(.month, from: date)
                && calendar.component(.day, from: $0.birthDate) == calendar.component(.day, from: date)
        }
    }

    // MARK: - Informazioni sul calendario

    func dayOfWeek(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "it_IT")
        formatter.dateFormat = "EEEE"

        return formatter.string(from: date)
    }

    func daysInYear(containing date: Date) -> Int {
        calendar.range(
            of: .day,
            in: .year,
            for: date
        )?.count ?? 365
    }

    func isLeapYear(_ year: Int) -> Bool {
        guard
            let date = calendar.date(
                from: DateComponents(year: year, month: 1, day: 1)
            )
        else {
            return false
        }

        return daysInYear(containing: date) == 366
    }

    // MARK: - Data corrente

    func today(using clock: WorldClock) -> [WorldCalendarEvent] {
        events(on: clock.currentDate)
    }

    func birthdaysToday(using clock: WorldClock) -> [WorldBirthday] {
        birthdays(on: clock.currentDate)
    }
}
