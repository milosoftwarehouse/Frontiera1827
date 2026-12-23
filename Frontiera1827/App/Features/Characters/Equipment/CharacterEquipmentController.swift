import Foundation

enum CharacterEquipmentControllerError: LocalizedError {
    case objectNotFound
    case objectDestroyed
    case incompatibleObject
    case objectAlreadyWorn
    case objectNotWorn
    case invalidObjectLocation
    case equipmentStateRejected

    var errorDescription: String? {
        switch self {
        case .objectNotFound:
            return "L'oggetto non esiste nel registro."
        case .objectDestroyed:
            return "Non puoi indossare un oggetto distrutto."
        case .incompatibleObject:
            return "Questo oggetto non può essere indossato."
        case .objectAlreadyWorn:
            return "Questo oggetto è già indossato."
        case .objectNotWorn:
            return "Questo oggetto non è indossato."
        case .invalidObjectLocation:
            return "L'oggetto deve essere a terra o dentro un contenitore prima di essere indossato."
        case .equipmentStateRejected:
            return "Non è stato possibile aggiornare l'equipaggiamento."
        }
    }
}

/// Verifica la collocazione degli oggetti quando il personaggio li indossa o li rimuove.
final class CharacterEquipmentController {

    private(set) var equipmentState: CharacterEquipmentState

    private let registry: WorldObjectRegistry

    init(
        characterID: UUID,
        registry: WorldObjectRegistry
    ) {
        self.registry = registry
        self.equipmentState = CharacterEquipmentState(
            characterID: characterID
        )
    }

    // MARK: - Indossare un oggetto

    func wear(
        objectID: UUID,
        at position: CharacterBodyPosition,
        covering positions: Set<CharacterBodyPosition>,
        layer: Int
    ) throws {

        guard let object = registry.object(withID: objectID) else {
            throw CharacterEquipmentControllerError.objectNotFound
        }

        guard !object.isDestroyed else {
            throw CharacterEquipmentControllerError.objectDestroyed
        }

        guard object.category == .clothing || object.category == .accessory || object.category == .container else {
            throw CharacterEquipmentControllerError.incompatibleObject
        }

        guard !equipmentState.isWearing(objectID: objectID) else {
            throw CharacterEquipmentControllerError.objectAlreadyWorn
        }

        guard object.location.kind == .onGround || object.location.kind == .insideContainer else {
            throw CharacterEquipmentControllerError.invalidObjectLocation
        }

        var updatedState = equipmentState

        guard
            updatedState.wear(
                objectID: objectID,
                at: position,
                covering: positions,
                layer: layer
            )
        else {
            throw CharacterEquipmentControllerError.equipmentStateRejected
        }

        try registry.updateLocation(
            of: objectID,
            to: .onBody(position.rawValue)
        )

        equipmentState = updatedState
    }

    // MARK: - Rimozione

    func remove(
        objectID: UUID,
        placingAt destination: WorldObjectLocation
    ) throws {

        guard let object = registry.object(withID: objectID) else {
            throw CharacterEquipmentControllerError.objectNotFound
        }

        guard !object.isDestroyed else {
            throw CharacterEquipmentControllerError.objectDestroyed
        }

        guard let placement = equipmentState.placement(for: objectID) else {
            throw CharacterEquipmentControllerError.objectNotWorn
        }

        switch destination.kind {
        case .onBody, .installed:
            throw CharacterEquipmentControllerError.invalidObjectLocation

        case .held, .insideContainer, .attachedToSupport, .onGround:
            break
        }

        var updatedState = equipmentState

        guard updatedState.remove(objectID: objectID) != nil else {
            throw CharacterEquipmentControllerError.equipmentStateRejected
        }

        try registry.updateLocation(
            of: objectID,
            to: destination
        )

        equipmentState = updatedState
    }

    // MARK: - Consultazione

    func isWearing(objectID: UUID) -> Bool {
        equipmentState.isWearing(objectID: objectID)
    }

    func items(
        covering position: CharacterBodyPosition
    ) -> [CharacterEquipmentPlacement] {
        equipmentState.items(covering: position)
    }

    func items(
        anchoredAt position: CharacterBodyPosition
    ) -> [CharacterEquipmentPlacement] {
        equipmentState.items(anchoredAt: position)
    }

    var wornObjectIDs: Set<UUID> {
        equipmentState.wornObjectIDs
    }
}
