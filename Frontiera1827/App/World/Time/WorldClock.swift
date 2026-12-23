import Foundation

/// Mantiene la data simulata e regola la velocità di avanzamento del tempo.
struct WorldClock: Codable {
    static let standardRate = 15.0

    private(set) var currentDate: Date
    private(set) var isPaused: Bool
    private(set) var gameSecondsPerRealSecond: Double

    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(secondsFromGMT: 0)!
        return value
    }

    init(
        startingDate: Date,
        gameSecondsPerRealSecond: Double = WorldClock.standardRate
    ) {
        self.currentDate = startingDate
        self.isPaused = false
        self.gameSecondsPerRealSecond = max(
            0.01,
            gameSecondsPerRealSecond.isFinite
                ? gameSecondsPerRealSecond
                : Self.standardRate
        )
    }

    // MARK: - Informazioni sul calendario

    var year: Int {
        calendar.component(.year, from: currentDate)
    }

    var month: Int {
        calendar.component(.month, from: currentDate)
    }

    var day: Int {
        calendar.component(.day, from: currentDate)
    }

    var hour: Int {
        calendar.component(.hour, from: currentDate)
    }

    var minute: Int {
        calendar.component(.minute, from: currentDate)
    }

    var second: Int {
        calendar.component(.second, from: currentDate)
    }

    var dayOfYear: Int {
        calendar.ordinality(
            of: .day,
            in: .year,
            for: currentDate
        ) ?? 1
    }

    var weekday: Int {
        calendar.component(.weekday, from: currentDate)
    }

    var isDaytime: Bool {
        hour >= 6 && hour < 18
    }

    var isNight: Bool {
        !isDaytime
    }

    // MARK: - Controllo del tempo

    mutating func pause() {
        isPaused = true
    }

    mutating func resume() {
        isPaused = false
    }

    mutating func setTimeScale(_ value: Double) {
        guard value.isFinite, value > 0 else {
            return
        }

        gameSecondsPerRealSecond = value
    }

    // MARK: - Avanzamento della simulazione

    mutating func advanceRealTime(
        by realSeconds: Double
    ) {
        guard !isPaused,
            realSeconds.isFinite,
            realSeconds > 0
        else {
            return
        }

        let gameSeconds = realSeconds * gameSecondsPerRealSecond
        advanceGameTime(by: gameSeconds)
    }

    mutating func advanceGameTime(
        by seconds: Double
    ) {
        guard seconds.isFinite, seconds > 0 else {
            return
        }

        currentDate.addTimeInterval(seconds)
    }

    mutating func advanceMinutes(_ minutes: Double) {
        guard minutes.isFinite, minutes > 0 else {
            return
        }

        advanceGameTime(by: minutes * 60)
    }

    mutating func advanceHours(_ hours: Double) {
        guard hours.isFinite, hours > 0 else {
            return
        }

        advanceGameTime(by: hours * 3600)
    }

    mutating func advanceDays(_ days: Double) {
        guard days.isFinite, days > 0 else {
            return
        }

        advanceGameTime(by: days * 86400)
    }

    // MARK: - Confronto tra date

    func secondsUntil(_ date: Date) -> Double {
        max(0, date.timeIntervalSince(currentDate))
    }

    func hasReached(_ date: Date) -> Bool {
        currentDate >= date
    }

    // MARK: - Formattazione

    func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "it_IT")
        formatter.dateStyle = .long
        formatter.timeStyle = .none

        return formatter.string(from: currentDate)
    }

    func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "it_IT")
        formatter.dateFormat = "HH:mm:ss"

        return formatter.string(from: currentDate)
    }
}
