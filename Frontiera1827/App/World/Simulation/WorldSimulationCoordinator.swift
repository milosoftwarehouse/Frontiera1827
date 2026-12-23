import Foundation

enum WorldSimulationCoordinatorError: LocalizedError {
    case invalidStartingDate

    var errorDescription: String? {
        switch self {
        case .invalidStartingDate:
            return "La data iniziale del mondo non è valida."
        }
    }
}

/// Sincronizza i sistemi del mondo quando avanza l’orologio di gioco.
final class WorldSimulationCoordinator {

    // MARK: - Oggetti e contenitori

    let objectRegistry: WorldObjectRegistry
    let containerRegistry: WorldContainerRegistry
    let containerService: WorldContainerService

    // MARK: - Punti di ispezione

    let inspectionPointStore: WorldInspectionPointStore
    let inspectionPointRegistry: WorldInspectionPointRegistry
    let inspectionPointService: WorldInspectionPointService
    let inspectionInteractionService: WorldInspectionInteractionService

    // MARK: - Tempo e meteo

    private(set) var timeSimulation: WorldTimeSimulation
    private(set) var weatherSimulation: WorldWeatherSimulation

    private let timeStore: WorldTimeStore
    private let weatherStore: WorldWeatherStore

    // MARK: - Inizializzazione

    init(startingDate: Date) throws {

        guard startingDate.timeIntervalSince1970.isFinite else {
            throw WorldSimulationCoordinatorError.invalidStartingDate
        }

        let objects = try WorldObjectRegistry()
        let containers = try WorldContainerRegistry()

        let inspectionStorage = try WorldInspectionPointStore()
        let inspectionPoints = WorldInspectionPointRegistry(
            store: inspectionStorage
        )

        let timeStorage = try WorldTimeStore()
        let weatherStorage = try WorldWeatherStore()

        let time: WorldTimeSimulation

        if timeStorage.hasSave {
            time = try timeStorage.load()
            time.setTimeScale(WorldClock.standardRate)
        } else {
            let clock = WorldClock(
                startingDate: startingDate,
                gameSecondsPerRealSecond: WorldClock.standardRate
            )

            time = WorldTimeSimulation(clock: clock)
        }

        let weather: WorldWeatherSimulation

        if weatherStorage.hasSave {
            weather = try weatherStorage.load()
        } else {
            let initialWeather = WorldWeatherState(
                updatedAt: time.clock.currentDate
            )

            weather = WorldWeatherSimulation(
                initialState: initialWeather,
                climate: WorldClimateProfile(),
                regionSeed: 1827
            )
        }

        self.objectRegistry = objects
        self.containerRegistry = containers

        self.inspectionPointStore = inspectionStorage
        self.inspectionPointRegistry = inspectionPoints

        self.inspectionPointService = WorldInspectionPointService(
            registry: inspectionPoints
        )

        self.inspectionInteractionService = WorldInspectionInteractionService(
            registry: inspectionPoints
        )

        self.timeStore = timeStorage
        self.weatherStore = weatherStorage

        self.timeSimulation = time
        self.weatherSimulation = weather

        self.containerService = WorldContainerService(
            objectRegistry: objects,
            containerRegistry: containers
        )
    }

    // MARK: - Avanzamento del tempo

    @discardableResult
    func advanceMinutes(_ minutes: Double) throws -> WorldTimeUpdate? {
        guard minutes.isFinite, minutes > 0 else {
            return nil
        }

        guard let update = timeSimulation.advanceMinutes(minutes) else {
            return nil
        }

        try updateWorldSystems()
        return update
    }

    @discardableResult
    func advanceHours(_ hours: Double) throws -> WorldTimeUpdate? {
        guard hours.isFinite, hours > 0 else {
            return nil
        }

        guard let update = timeSimulation.advanceHours(hours) else {
            return nil
        }

        try updateWorldSystems()
        return update
    }

    @discardableResult
    func advanceDays(_ days: Double) throws -> WorldTimeUpdate? {
        guard days.isFinite, days > 0 else {
            return nil
        }

        guard let update = timeSimulation.advanceDays(days) else {
            return nil
        }

        try updateWorldSystems()
        return update
    }

    // MARK: - Aggiornamento del mondo

    private func updateWorldSystems() throws {

        weatherSimulation.update(
            to: timeSimulation.clock.currentDate,
            season: timeSimulation.currentSeason()
        )

        try saveTime()
        try saveWeather()
    }

    // MARK: - Controlli del tempo

    func pauseWorld() throws {
        timeSimulation.pause()
        try saveTime()
    }

    func resumeWorld() throws {
        timeSimulation.resume()
        try saveTime()
    }

    func setTimeScale(_ scale: Double) throws {
        guard scale.isFinite, scale > 0 else {
            return
        }

        timeSimulation.setTimeScale(scale)
        try saveTime()
    }

    // MARK: - Calendario

    func registerEvent(_ event: WorldCalendarEvent) throws {
        timeSimulation.addEvent(event)
        try saveTime()
    }

    func registerBirthday(_ birthday: WorldBirthday) throws {
        timeSimulation.registerBirthday(birthday)
        try saveTime()
    }

    // MARK: - Meteo

    var currentWeather: WorldWeatherState {
        weatherSimulation.state
    }

    func updateClimate(_ climate: WorldClimateProfile) {
        weatherSimulation = WorldWeatherSimulation(
            initialState: weatherSimulation.state,
            climate: climate,
            regionSeed: 1827
        )
    }

    func saveWeather() throws {
        try weatherStore.save(weatherSimulation)
    }

    // MARK: - Informazioni sul mondo

    var currentDate: Date {
        timeSimulation.clock.currentDate
    }

    var currentSeason: WorldSeason {
        timeSimulation.currentSeason()
    }

    var isPaused: Bool {
        timeSimulation.clock.isPaused
    }

    var currentTemperature: Double {
        weatherSimulation.state.temperatureCelsius
    }

    var currentWeatherCondition: WorldWeatherCondition {
        weatherSimulation.state.condition
    }

    // MARK: - Persistenza

    func saveTime() throws {
        try timeStore.save(timeSimulation)
    }

    func saveWorld() throws {
        try saveTime()
        try saveWeather()
    }
}
