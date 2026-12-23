import Foundation

enum CharacterBodyPosition: String, Codable, CaseIterable, Identifiable {
    case head
    case face
    case neck
    case torso
    case waist
    case leftArm
    case rightArm
    case leftHand
    case rightHand
    case leftLeg
    case rightLeg
    case leftFoot
    case rightFoot

    var id: String { rawValue }
}

struct CharacterEquipmentPlacement: Codable, Equatable, Identifiable {
    let objectID: UUID
    var anchorPosition: CharacterBodyPosition
    var coveredPositions: Set<CharacterBodyPosition>
    var layer: Int

    var id: UUID { objectID }

    init(
        objectID: UUID,
        anchorPosition: CharacterBodyPosition,
        coveredPositions: Set<CharacterBodyPosition>,
        layer: Int
    ) {
        self.objectID = objectID
        self.anchorPosition = anchorPosition
        self.coveredPositions = coveredPositions.union([anchorPosition])
        self.layer = max(0, layer)
    }
}

/// Descrive quali posizioni del corpo sono occupate dall’equipaggiamento.
struct CharacterEquipmentState: Codable, Equatable {

    let characterID: UUID
    private(set) var wornItems: [CharacterEquipmentPlacement] = []

    init(characterID: UUID) {
        self.characterID = characterID
    }

    // MARK: - Vestizione

    mutating func wear(
        objectID: UUID,
        at position: CharacterBodyPosition,
        covering positions: Set<CharacterBodyPosition>,
        layer: Int
    ) -> Bool {

        guard
            !wornItems.contains(where: {
                $0.objectID == objectID
            })
        else {
            return false
        }

        let placement = CharacterEquipmentPlacement(
            objectID: objectID,
            anchorPosition: position,
            coveredPositions: positions,
            layer: layer
        )

        wornItems.append(placement)
        wornItems.sort {
            if $0.layer == $1.layer {
                return $0.objectID.uuidString < $1.objectID.uuidString
            }
            return $0.layer < $1.layer
        }

        return true
    }

    // MARK: - Rimozione

    @discardableResult
    mutating func remove(objectID: UUID) -> CharacterEquipmentPlacement? {
        guard
            let index = wornItems.firstIndex(where: {
                $0.objectID == objectID
            })
        else {
            return nil
        }

        return wornItems.remove(at: index)
    }

    // MARK: - Consultazione

    func placement(
        for objectID: UUID
    ) -> CharacterEquipmentPlacement? {
        wornItems.first {
            $0.objectID == objectID
        }
    }

    func items(
        covering position: CharacterBodyPosition
    ) -> [CharacterEquipmentPlacement] {
        wornItems
            .filter { $0.coveredPositions.contains(position) }
            .sorted { $0.layer < $1.layer }
    }

    func items(
        anchoredAt position: CharacterBodyPosition
    ) -> [CharacterEquipmentPlacement] {
        wornItems
            .filter { $0.anchorPosition == position }
            .sorted { $0.layer < $1.layer }
    }

    func isWearing(objectID: UUID) -> Bool {
        wornItems.contains {
            $0.objectID == objectID
        }
    }

    var wornObjectIDs: Set<UUID> {
        Set(wornItems.map(\.objectID))
    }
}
