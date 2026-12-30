import Foundation

enum RanchStructure: String, Codable, CaseIterable, Identifiable {
    case homestead
    case stable
    case corral
    case well
    case workshop

    var id: String { rawValue }

    var title: String {
        switch self {
        case .homestead: "Casa"
        case .stable: "Stalla"
        case .corral: "Recinto"
        case .well: "Pozzo"
        case .workshop: "Officina"
        }
    }

    var symbol: String {
        switch self {
        case .homestead: "house.fill"
        case .stable: "horse.fill"
        case .corral: "figure.equestrian.sports"
        case .well: "drop.fill"
        case .workshop: "hammer.fill"
        }
    }

    var description: String {
        switch self {
        case .homestead: "La casa del ranch, da progettare e costruire un passo alla volta."
        case .stable: "Una stalla per riparare il cavallo e custodire finimenti e mangime."
        case .corral: "Un recinto per gestire gli animali e gli spostamenti nel ranch."
        case .well: "Un punto d’acqua per le persone, il cavallo e le attività quotidiane."
        case .workshop: "Un’officina per riparare attrezzi e lavorare i materiali."
        }
    }

    var defaultPlotIndex: Int {
        switch self {
        case .homestead: 0
        case .stable: 1
        case .corral: 2
        case .well: 3
        case .workshop: 4
        }
    }
}

enum RanchBuildStage: String, Codable, CaseIterable, Identifiable {
    case planned
    case materialsDelivered
    case foundation
    case frame
    case complete

    var id: String { rawValue }

    var title: String {
        switch self {
        case .planned: "Progetto"
        case .materialsDelivered: "Materiali sul terreno"
        case .foundation: "Fondazioni"
        case .frame: "Struttura in costruzione"
        case .complete: "Completata"
        }
    }

    var next: RanchBuildStage? {
        guard let index = Self.allCases.firstIndex(of: self), Self.allCases.indices.contains(index + 1) else {
            return nil
        }
        return Self.allCases[index + 1]
    }
}

struct RanchMaterialRequirement: Equatable, Identifiable {
    let material: WorldObjectCatalogID
    let amount: Int
    let title: String

    var id: String { material.rawValue }
}

struct RanchStructureProgress: Codable, Equatable {
    var stage: RanchBuildStage
    var plotIndex: Int
}

enum RanchStableRules {
    static let maximumHorseCapacity = 3
}

struct RanchProgress: Codable, Equatable {
    var structures: [RanchStructure: RanchStructureProgress]
    var constructionOrder: [RanchStructure]

    static let initial = RanchProgress(structures: [:], constructionOrder: [])

    static func materialRequirements(for structure: RanchStructure) -> [RanchMaterialRequirement] {
        switch structure {
        case .homestead:
            [
                .init(material: .woodLog, amount: 24, title: "Ciocchi"),
                .init(material: .nails, amount: 20, title: "Chiodi"),
                .init(material: .cloth, amount: 6, title: "Tela")
            ]
        case .stable:
            [
                .init(material: .woodLog, amount: 20, title: "Ciocchi"),
                .init(material: .nails, amount: 16, title: "Chiodi"),
                .init(material: .rope, amount: 4, title: "Corde")
            ]
        case .corral:
            [
                .init(material: .woodLog, amount: 18, title: "Ciocchi"),
                .init(material: .nails, amount: 12, title: "Chiodi"),
                .init(material: .rope, amount: 6, title: "Corde")
            ]
        case .well:
            [
                .init(material: .woodLog, amount: 10, title: "Ciocchi"),
                .init(material: .ironScrap, amount: 8, title: "Parti di ferro"),
                .init(material: .rope, amount: 4, title: "Corde"),
                .init(material: .nails, amount: 6, title: "Chiodi")
            ]
        case .workshop:
            [
                .init(material: .woodLog, amount: 18, title: "Ciocchi"),
                .init(material: .nails, amount: 18, title: "Chiodi"),
                .init(material: .ironScrap, amount: 6, title: "Parti di ferro")
            ]
        }
    }

    var canManageRanch: Bool {
        RanchStructure.allCases.allSatisfy { stage(for: $0) == .complete }
    }

    var plannedStructures: [RanchStructure] {
        constructionOrder.filter { structures[$0] != nil }
    }

    var sceneArtworkName: String {
        let house = structures[.homestead]?.stage
        let stable = structures[.stable]?.stage

        switch (house, stable) {
        case (.some(.complete), .some(.complete)):
            return "RanchSceneBothComplete"
        case (.some(.complete), .some(.foundation)), (.some(.complete), .some(.frame)):
            return "RanchSceneHouseFirstStableFrame"
        case (.some(.foundation), .some(.complete)), (.some(.frame), .some(.complete)):
            return "RanchSceneStableFirstHouseFrame"
        case (.some(.foundation), .some(.foundation)),
             (.some(.foundation), .some(.frame)),
             (.some(.frame), .some(.foundation)),
             (.some(.frame), .some(.frame)):
            return "RanchSceneBothStarted"
        case (.some(.complete), .some(.materialsDelivered)),
             (.some(.complete), .some(.planned)):
            return "RanchSceneHouseComplete"
        case (.some(.materialsDelivered), .some(.complete)),
             (.some(.planned), .some(.complete)):
            return "RanchSceneStableComplete"
        case (.some(.complete), _):
            return "RanchSceneHouseComplete"
        case (_, .some(.complete)):
            return "RanchSceneStableComplete"
        case (.some(.foundation), _), (.some(.frame), _):
            return "RanchSceneHouseFrame"
        case (_, .some(.foundation)), (_, .some(.frame)):
            return "RanchSceneStableFrame"
        case (.some(.materialsDelivered), _), (_, .some(.materialsDelivered)):
            return "RanchSceneMaterials"
        default:
            return "ForestClearingScene"
        }
    }

    mutating func plan(_ structure: RanchStructure, plotIndex: Int) {
        if structures[structure] == nil {
            constructionOrder.append(structure)
        }
        structures[structure] = RanchStructureProgress(stage: .planned, plotIndex: plotIndex)
    }

    mutating func advance(_ structure: RanchStructure) {
        guard var progress = structures[structure], let next = progress.stage.next else { return }
        progress.stage = next
        structures[structure] = progress
    }

    func stage(for structure: RanchStructure) -> RanchBuildStage? {
        structures[structure]?.stage
    }
}
