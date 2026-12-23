import Foundation
import Observation

// MARK: - Stato del fuoco

struct CampfireState: Codable, Equatable {

    var isBurning: Bool
    var remainingFuelSeconds: Double

    init(
        isBurning: Bool = true,
        remainingFuelSeconds: Double = 3600
    ) {
        self.isBurning = isBurning
        self.remainingFuelSeconds = max(
            0,
            remainingFuelSeconds
        )

        if self.remainingFuelSeconds <= 0 {
            self.isBurning = false
        }
    }

    var remainingFuelMinutes: Int {
        Int(remainingFuelSeconds / 60)
    }

    var statusDescription: String {
        if !isBurning {
            return "SPENTO"
        }

        if remainingFuelSeconds <= 600 {
            return "QUASI ESAURITO"
        }

        return "ACCESO"
    }
}

// MARK: - Errori del focolare

enum CampfireSimulationError: LocalizedError {

    case fireIsNotBurning
    case fireAlreadyBurning
    case objectNotHeld
    case objectCannotBurn
    case invalidFuelAmount
    case noFuelToIgnite

    var errorDescription: String? {

        switch self {

        case .fireIsNotBurning:
            return "Il fuoco è spento. Non puoi aggiungere legna a un fuoco inattivo."

        case .fireAlreadyBurning:
            return "Il fuoco è già acceso."

        case .objectNotHeld:
            return "Per accendere il fuoco, tieni le foglie in mano o riponile nello zaino equipaggiato."

        case .objectCannotBurn:
            return "Questo oggetto non può essere utilizzato come combustibile."

        case .invalidFuelAmount:
            return "La quantità di combustibile non è valida."
        case .noFuelToIgnite:
            return "Aggiungi prima legna tagliata al focolare, poi accendilo con le foglie secche."
        }
    }
}

// MARK: - Simulazione del fuoco

/// Gestisce accensione, consumo del combustibile e spegnimento del focolare.
@Observable
final class CampfireSimulation {

    private(set) var state: CampfireState

    private let fileURL: URL

    // Combustibile residuo espresso in secondi.

    private let firewoodBurningSeconds: Double = 90 * 60

    // MARK: - Inizializzazione

    init(fileURL: URL? = nil, characterID: UUID? = nil) throws {

        if let fileURL {
            self.fileURL = fileURL
        } else {

            let directory = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            )

            let worldDirectory =
                directory
                .appendingPathComponent(
                    "FRONTIERA1827",
                    isDirectory: true
                )
                .appendingPathComponent(
                    "World",
                    isDirectory: true
                )

            try FileManager.default.createDirectory(
                at: worldDirectory,
                withIntermediateDirectories: true
            )

            let fileName =
                characterID.map {
                    "Campfire-\($0.uuidString).json"
                } ?? "Campfire.json"
            self.fileURL = worldDirectory.appendingPathComponent(fileName)
        }

        if FileManager.default.fileExists(
            atPath: self.fileURL.path
        ) {

            let data = try Data(
                contentsOf: self.fileURL
            )

            state = try JSONDecoder().decode(
                CampfireState.self,
                from: data
            )

        } else {

            state = CampfireState(
                isBurning: false,
                remainingFuelSeconds: 0
            )

            try save()
        }
    }

    // MARK: - Aggiunta di combustibile

    func addFuel(
        objectID: UUID,
        registry: WorldObjectRegistry
    ) throws {
        guard state.isBurning else {
            throw CampfireSimulationError.fireIsNotBurning
        }

        guard
            let object = registry.object(
                withID: objectID
            ),
            !object.isDestroyed
        else {
            throw CampfireSimulationError.objectNotHeld
        }

        let isAvailableFuelLocation: Bool
        switch object.location.kind {
        case .onBody, .held, .insideContainer, .attachedToSupport:
            isAvailableFuelLocation = true
        case .onGround:
            isAvailableFuelLocation =
                object.customProperties["campArea"] == "wood"
        case .installed:
            isAvailableFuelLocation = false
        }
        guard isAvailableFuelLocation else {
            throw CampfireSimulationError.objectNotHeld
        }

        guard
            let objectKey = object.customProperties[
                "campObjectKey"
            ]
        else {
            throw CampfireSimulationError.objectCannotBurn
        }

        let fuelSeconds: Double

        switch objectKey {

        case "chopped_firewood":
            fuelSeconds = firewoodBurningSeconds

        default:
            throw CampfireSimulationError.objectCannotBurn
        }

        guard fuelSeconds.isFinite,
            fuelSeconds > 0
        else {
            throw CampfireSimulationError.invalidFuelAmount
        }

        // Salviamo il nuovo stato del fuoco.

        let previousState = state

        state.remainingFuelSeconds += fuelSeconds

        do {
            try save()

            try registry.markAsDestroyed(objectID)

        } catch {

            // Ripristino dello stato precedente
            // in caso di errore.

            state = previousState

            try? save()

            throw error
        }
    }

    // MARK: - Accensione

    func ignite(
        using tinderID: UUID,
        fuelIDs: [UUID],
        registry: WorldObjectRegistry
    ) throws {
        guard !state.isBurning else {
            throw CampfireSimulationError.fireAlreadyBurning
        }

        guard let tinder = registry.object(withID: tinderID),
            !tinder.isDestroyed,
            tinder.location.kind == .onGround,
            tinder.customProperties["depositedAtFireHotspot"] == "true",
            tinder.customProperties["campObjectKey"] == "dry_leaves"
        else {
            throw CampfireSimulationError.objectNotHeld
        }

        let fuelObjects: [WorldObject]
        if state.remainingFuelSeconds > 0 {
            fuelObjects = []
        } else {
            guard !fuelIDs.isEmpty else {
                throw CampfireSimulationError.noFuelToIgnite
            }

            fuelObjects = try fuelIDs.map { fuelID in
                guard let fuel = registry.object(withID: fuelID),
                    !fuel.isDestroyed,
                    fuel.location.kind == .onGround,
                    fuel.customProperties["depositedAtFireHotspot"] == "true",
                    fuel.customProperties["campObjectKey"] == "chopped_firewood",
                    fuel.quantity > 0
                else {
                    throw CampfireSimulationError.objectCannotBurn
                }
                return fuel
            }

            let fuelSeconds = fuelObjects.reduce(0.0) {
                $0 + firewoodBurningSeconds * Double($1.quantity)
            }
            guard fuelSeconds.isFinite, fuelSeconds > 0 else {
                throw CampfireSimulationError.invalidFuelAmount
            }
            state.remainingFuelSeconds += fuelSeconds
        }

        let consumedObjects = fuelObjects + [tinder]
        let previousState = CampfireState(
            isBurning: state.isBurning,
            remainingFuelSeconds: state.remainingFuelSeconds
                - (fuelObjects.reduce(0.0) {
                    $0 + firewoodBurningSeconds * Double($1.quantity)
                })
        )
        do {
            for object in consumedObjects {
                try registry.markAsDestroyed(object.id)
            }
            state.isBurning = true
            try save()
        } catch {
            state = previousState
            try? save()
            for object in consumedObjects {
                try? registry.update(object)
            }
            throw error
        }
    }

    // MARK: - Consumo del combustibile

    func advance(seconds: Double) throws {

        guard seconds.isFinite,
            seconds >= 0
        else {
            throw CampfireSimulationError.invalidFuelAmount
        }

        guard seconds > 0,
            state.isBurning
        else {
            return
        }

        state.remainingFuelSeconds = max(
            0,
            state.remainingFuelSeconds - seconds
        )

        if state.remainingFuelSeconds <= 0 {
            state.isBurning = false
            state.remainingFuelSeconds = 0
        }

        try save()
    }

    // MARK: - Spegnimento manuale

    func extinguish() throws {
        guard state.isBurning else { return }
        state.isBurning = false
        try save()
    }

    // MARK: - Persistenza

    func save() throws {

        let encoder = JSONEncoder()

        encoder.outputFormatting = [
            .prettyPrinted,
            .sortedKeys
        ]

        let data = try encoder.encode(state)

        try data.write(
            to: fileURL,
            options: .atomic
        )
    }
}
