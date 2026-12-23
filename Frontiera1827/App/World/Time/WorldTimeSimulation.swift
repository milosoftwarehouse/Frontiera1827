import Foundation

struct WorldTimeUpdate {
    let previousDate: Date
    let currentDate: Date
    let elapsedGameSeconds: Double
    let daysPassed: Int
    let monthChanged: Bool
    let yearChanged: Bool
    let previousSeason: WorldSeason
    let currentSeason: WorldSeason
    let triggeredEvents: [WorldCalendarEvent]
    let birthdaysReached: [WorldBirthday]

    var dayChanged: Bool {
        daysPassed > 0
    }

    var seasonChanged: Bool {
        previousSeason != currentSeason
    }
}

/// Rileva gli eventi del calendario attraversati durante un avanzamento del tempo.
final class WorldTimeSimulation {

    private(set) var clock: WorldClock
    private(set) var calendar: WorldCalendar

    private var gregorianCalendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(secondsFromGMT: 0)!
        return value
    }

    init(
        clock: WorldClock,
        calendar: WorldCalendar = WorldCalendar()
    ) {
        self.clock = clock
        self.calendar = calendar
    }

    // MARK: - Avanzamento del tempo

    @discardableResult
    func advanceMinutes(_ minutes: Double) -> WorldTimeUpdate? {
        guard minutes.isFinite, minutes > 0 else {
            return nil
        }

        return advanceSeconds(minutes * 60)
    }

    @discardableResult
    func advanceHours(_ hours: Double) -> WorldTimeUpdate? {
        guard hours.isFinite, hours > 0 else {
            return nil
        }

        return advanceSeconds(hours * 3600)
    }

    @discardableResult
    func advanceDays(_ days: Double) -> WorldTimeUpdate? {
        guard days.isFinite, days > 0 else {
            return nil
        }

        return advanceSeconds(days * 86400)
    }

    @discardableResult
    func advanceSeconds(_ seconds: Double) -> WorldTimeUpdate? {
        guard !clock.isPaused,
            seconds.isFinite,
            seconds > 0
        else {
            return nil
        }

        let previousDate = clock.currentDate
        let previousSeason = calendar.season(on: previousDate)

        clock.advanceGameTime(by: seconds)

        let currentDate = clock.currentDate
        let currentSeason = calendar.season(on: currentDate)

        let previousComponents = gregorianCalendar.dateComponents(
            [.year, .month],
            from: previousDate
        )

        let currentComponents = gregorianCalendar.dateComponents(
            [.year, .month],
            from: currentDate
        )

        let previousDay = gregorianCalendar.startOfDay(for: previousDate)
        let currentDay = gregorianCalendar.startOfDay(for: currentDate)

        let daysPassed =
            gregorianCalendar.dateComponents(
                [.day],
                from: previousDay,
                to: currentDay
            ).day ?? 0

        let triggeredEvents = eventsBetween(
            previousDate,
            and: currentDate
        )

        let birthdaysReached = birthdaysBetween(
            previousDate,
            and: currentDate
        )

        return WorldTimeUpdate(
            previousDate: previousDate,
            currentDate: currentDate,
            elapsedGameSeconds: currentDate.timeIntervalSince(previousDate),
            daysPassed: max(0, daysPassed),
            monthChanged: previousComponents.month != currentComponents.month,
            yearChanged: previousComponents.year != currentComponents.year,
            previousSeason: previousSeason,
            currentSeason: currentSeason,
            triggeredEvents: triggeredEvents,
            birthdaysReached: birthdaysReached
        )
    }

    // MARK: - Controllo dell’orologio

    func pause() {
        clock.pause()
    }

    func resume() {
        clock.resume()
    }

    func setTimeScale(_ scale: Double) {
        clock.setTimeScale(scale)
    }

    // MARK: - Accesso al calendario

    func addEvent(_ event: WorldCalendarEvent) {
        calendar.addEvent(event)
    }

    func registerBirthday(_ birthday: WorldBirthday) {
        calendar.registerBirthday(birthday)
    }

    func currentSeason() -> WorldSeason {
        calendar.currentSeason(using: clock)
    }

    // MARK: - Rilevamento degli eventi

    private func eventsBetween(
        _ startDate: Date,
        and endDate: Date
    ) -> [WorldCalendarEvent] {

        calendar.events.filter { event in
            if event.repeatsAnnually {
                return annualEventOccurs(
                    event,
                    between: startDate,
                    and: endDate
                )
            }

            return event.date > startDate && event.date <= endDate
        }
    }

    private func annualEventOccurs(
        _ event: WorldCalendarEvent,
        between startDate: Date,
        and endDate: Date
    ) -> Bool {

        let components = gregorianCalendar.dateComponents(
            [.month, .day],
            from: event.date
        )

        guard let month = components.month,
            let day = components.day
        else {
            return false
        }

        let startYear = gregorianCalendar.component(.year, from: startDate)
        let endYear = gregorianCalendar.component(.year, from: endDate)

        for year in startYear...endYear {
            var occurrenceComponents = DateComponents()
            occurrenceComponents.year = year
            occurrenceComponents.month = month
            occurrenceComponents.day = day

            guard
                let occurrence = gregorianCalendar.date(
                    from: occurrenceComponents
                )
            else {
                continue
            }

            if occurrence > startDate && occurrence <= endDate {
                return true
            }
        }

        return false
    }

    // MARK: - Rilevamento dei compleanni

    private func birthdaysBetween(
        _ startDate: Date,
        and endDate: Date
    ) -> [WorldBirthday] {

        calendar.birthdays.filter { birthday in
            birthdayOccurs(
                birthday,
                between: startDate,
                and: endDate
            )
        }
    }

    private func birthdayOccurs(
        _ birthday: WorldBirthday,
        between startDate: Date,
        and endDate: Date
    ) -> Bool {

        let components = gregorianCalendar.dateComponents(
            [.month, .day],
            from: birthday.birthDate
        )

        guard let month = components.month,
            let day = components.day
        else {
            return false
        }

        let startYear = gregorianCalendar.component(.year, from: startDate)
        let endYear = gregorianCalendar.component(.year, from: endDate)

        for year in startYear...endYear {
            var occurrenceComponents = DateComponents()
            occurrenceComponents.year = year
            occurrenceComponents.month = month
            occurrenceComponents.day = day

            guard
                let occurrence = gregorianCalendar.date(
                    from: occurrenceComponents
                )
            else {
                continue
            }

            if occurrence > startDate && occurrence <= endDate {
                return true
            }
        }

        return false
    }
}
