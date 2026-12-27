import Foundation

struct CharacterHandState: Codable, Equatable {
    let hand: WorldObjectHand
    var heldObjectID: UUID?

    var isFree: Bool {
        heldObjectID == nil
    }

    init(
        hand: WorldObjectHand,
        heldObjectID: UUID? = nil
    ) {
        self.hand = hand
        self.heldObjectID = heldObjectID
    }
}

/// Rappresenta la posizione, la portata delle braccia e l’occupazione delle mani.
struct CharacterPhysicalState: Codable, Equatable {

    let characterID: UUID

    var position: WorldPosition
    var heightInMeters: Double
    var armReachInMeters: Double

    var leftHand: CharacterHandState
    var rightHand: CharacterHandState

    init(
        characterID: UUID,
        position: WorldPosition,
        heightInMeters: Double = 1.75,
        armReachInMeters: Double = 0.75
    ) {
        self.characterID = characterID
        self.position = position
        self.heightInMeters = max(0.1, heightInMeters)
        self.armReachInMeters = max(0.1, armReachInMeters)

        self.leftHand = CharacterHandState(hand: .left)
        self.rightHand = CharacterHandState(hand: .right)
    }

    // MARK: - Mani

    var availableHands: Set<WorldObjectHand> {
        var result = Set<WorldObjectHand>()

        if leftHand.isFree {
            result.insert(.left)
        }

        if rightHand.isFree {
            result.insert(.right)
        }

        return result
    }

    var hasFreeHand: Bool {
        !availableHands.isEmpty
    }

    var areBothHandsFree: Bool {
        leftHand.isFree && rightHand.isFree
    }

    var heldObjectIDs: Set<UUID> {
        Set(
            [leftHand.heldObjectID, rightHand.heldObjectID]
                .compactMap { $0 }
        )
    }

    // MARK: - Presa degli oggetti

    mutating func hold(
        objectID: UUID,
        in hand: WorldObjectHand
    ) -> Bool {

        guard !heldObjectIDs.contains(objectID) else { return false }
        switch hand {
        case .left:
            guard leftHand.isFree else {
                return false
            }

            leftHand.heldObjectID = objectID

        case .right:
            guard rightHand.isFree else {
                return false
            }

            rightHand.heldObjectID = objectID
        }

        return true
    }

    mutating func holdWithBothHands(
        objectID: UUID
    ) -> Bool {

        guard areBothHandsFree else {
            return false
        }

        leftHand.heldObjectID = objectID
        rightHand.heldObjectID = objectID

        return true
    }

    // MARK: - Rilascio degli oggetti

    mutating func release(
        objectID: UUID
    ) -> Bool {

        var released = false

        if leftHand.heldObjectID == objectID {
            leftHand.heldObjectID = nil
            released = true
        }

        if rightHand.heldObjectID == objectID {
            rightHand.heldObjectID = nil
            released = true
        }

        return released
    }

    mutating func releaseHand(
        _ hand: WorldObjectHand
    ) -> UUID? {

        switch hand {
        case .left:
            let objectID = leftHand.heldObjectID
            leftHand.heldObjectID = nil
            return objectID

        case .right:
            let objectID = rightHand.heldObjectID
            rightHand.heldObjectID = nil
            return objectID
        }
    }

    // MARK: - Posizione

    mutating func move(
        to newPosition: WorldPosition
    ) {
        position = newPosition
    }

    func distance(
        to target: WorldPosition
    ) -> Double? {

        if let currentRegion = position.regionID,
            let targetRegion = target.regionID,
            currentRegion != targetRegion
        {
            return nil
        }

        let deltaX = target.x - position.x
        let deltaY = target.y - position.y
        let deltaZ = target.z - position.z

        return sqrt(
            deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ
        )
    }

    func canReach(
        _ target: WorldPosition
    ) -> Bool {

        guard let distance = distance(to: target) else {
            return false
        }

        return distance <= armReachInMeters
    }
}
