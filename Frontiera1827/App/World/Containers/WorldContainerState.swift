import Foundation

/// Descrive i limiti di peso, volume e apertura di un contenitore.
struct WorldContainerState: Codable, Equatable {

    let containerID: UUID

    var internalDimensions: WorldObjectDimensions
    var openingDimensions: WorldObjectDimensions

    var maximumWeightInGrams: Double
    var allowsFlexibleObjects: Bool

    init(
        containerID: UUID,
        internalDimensions: WorldObjectDimensions,
        openingDimensions: WorldObjectDimensions,
        maximumWeightInGrams: Double,
        allowsFlexibleObjects: Bool = false
    ) {
        self.containerID = containerID
        self.internalDimensions = internalDimensions
        self.openingDimensions = openingDimensions
        self.maximumWeightInGrams = max(0, maximumWeightInGrams)
        self.allowsFlexibleObjects = allowsFlexibleObjects
    }

    var internalVolumeInCubicMeters: Double {
        internalDimensions.width * internalDimensions.height * internalDimensions.depth
    }

    var openingAreaInSquareMeters: Double {
        openingDimensions.width * openingDimensions.height
    }

    // MARK: - Verifica delle proprietà fisiche

    func canContain(
        _ object: WorldObject,
        currentContents: [WorldObject]
    ) -> Bool {

        guard !object.isDestroyed,
            object.id != containerID,
            object.physicalProperties.requiredHands >= 0
        else {
            return false
        }

        // Il peso è sempre necessario per verificare la capacità.
        guard let objectMass = object.physicalProperties.massInGrams,
            objectMass.isFinite,
            objectMass >= 0
        else {
            return false
        }

        // Verifica del peso complessivo.
        let currentWeight = currentContents.reduce(0.0) {
            $0 + ($1.physicalProperties.massInGrams ?? 0)
        }

        guard currentWeight.isFinite,
            currentWeight + objectMass <= maximumWeightInGrams
        else {
            return false
        }

        // Gli oggetti senza dimensioni sono ammessi soltanto
        // quando il contenitore consente oggetti flessibili.
        guard let objectDimensions = object.physicalProperties.dimensions else {
            return allowsFlexibleObjects
        }

        let objectSides = [
            objectDimensions.width,
            objectDimensions.height,
            objectDimensions.depth
        ]

        guard
            objectSides.allSatisfy({
                $0.isFinite && $0 > 0
            })
        else {
            return false
        }

        // Calcolo del volume occupato.
        let objectVolume =
            objectDimensions.width * objectDimensions.height * objectDimensions.depth

        let occupiedVolume = currentContents.reduce(0.0) {
            total, item in

            guard let dimensions = item.physicalProperties.dimensions else {
                return total
            }

            return total + dimensions.width * dimensions.height * dimensions.depth
        }

        guard objectVolume.isFinite,
            occupiedVolume.isFinite,
            occupiedVolume + objectVolume <= internalVolumeInCubicMeters
        else {
            return false
        }

        // Verifica dell'apertura del contenitore.
        return fitsThroughOpening(objectDimensions)
    }

    // MARK: - Verifica dell’apertura

    private func fitsThroughOpening(
        _ dimensions: WorldObjectDimensions
    ) -> Bool {

        let objectSides = [
            dimensions.width,
            dimensions.height,
            dimensions.depth
        ].sorted()

        let openingSides = [
            openingDimensions.width,
            openingDimensions.height,
            openingDimensions.depth
        ].sorted()

        guard
            objectSides.allSatisfy({
                $0.isFinite && $0 > 0
            }),
            openingSides.allSatisfy({
                $0.isFinite && $0 > 0
            })
        else {
            return false
        }

        return objectSides[0] <= openingSides[0] && objectSides[1] <= openingSides[1]
            && objectSides[2] <= openingSides[2]
    }

    // MARK: - Peso

    func currentWeight(
        of objects: [WorldObject]
    ) -> Double {

        objects.reduce(0.0) {
            $0 + ($1.physicalProperties.massInGrams ?? 0)
        }
    }

    func remainingWeight(
        with objects: [WorldObject]
    ) -> Double {

        max(
            0,
            maximumWeightInGrams - currentWeight(of: objects)
        )
    }

    // MARK: - Volume

    func occupiedVolume(
        by objects: [WorldObject]
    ) -> Double {

        objects.reduce(0.0) {
            total, object in

            guard let dimensions = object.physicalProperties.dimensions else {
                return total
            }

            return total + dimensions.width * dimensions.height * dimensions.depth
        }
    }

    func remainingVolume(
        with objects: [WorldObject]
    ) -> Double {

        max(
            0,
            internalVolumeInCubicMeters - occupiedVolume(by: objects)
        )
    }
}
