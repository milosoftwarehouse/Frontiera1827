import SwiftUI

private enum DismantlingTask: String, CaseIterable, Identifiable {
    case extinguishFire
    case packTent
    case secureSupplies

    var id: String { rawValue }

    var title: String {
        switch self {
        case .extinguishFire: "SPEGNI IL FUOCO"
        case .packTent: "SMONTA LA TENDA"
        case .secureSupplies: "SISTEMA LE PROVVISTE"
        }
    }

    var instruction: String {
        switch self {
        case .extinguishFire: "Raccogli acqua e terra per spegnere ogni brace."
        case .packTent: "Ripiega la tela e lega saldamente i pali."
        case .secureSupplies: "Carica le provviste e controlla la sella."
        }
    }


}

/// Guida lo smontaggio del campo e comunica i progressi della fase corrente.
struct CampDismantlingMinigameView: View {
    @Environment(GameSettings.self) private var settings

    let portrait: String
    let onCancel: () -> Void
    let onComplete: () -> Void
    let onProgress: (Int, Int) -> Void

    @State private var taskIndex: Int
    @State private var actionProgress: Int
    init(
        portrait: String,
        initialTaskIndex: Int = 0,
        initialActionProgress: Int = 0,
        onCancel: @escaping () -> Void,
        onComplete: @escaping () -> Void,
        onProgress: @escaping (Int, Int) -> Void
    ) {
        _taskIndex = State(initialValue: min(max(initialTaskIndex, 0), DismantlingTask.allCases.count - 1))
        _actionProgress = State(initialValue: min(max(initialActionProgress, 0), 2))
        self.portrait = portrait
        self.onCancel = onCancel
        self.onComplete = onComplete
        self.onProgress = onProgress
    }

    private let requiredActions = 3
    private var currentTask: DismantlingTask {
        DismantlingTask.allCases[taskIndex]
    }

    private var currentArtworkName: String {
        let female = portrait == "FemaleCharacterBase"
        switch currentTask {
        case .extinguishFire: return female ? "DismantleFireFemale" : "DismantleFireScene"
        case .packTent: return female ? "DismantleTentFemale" : "DismantleTentScene"
        case .secureSupplies: return female ? "DismantleSuppliesFemale" : "DismantleSuppliesScene"
        }
    }

    var body: some View {
        CampTrailView(
            portrait: portrait,
            artwork: currentArtworkName,
            title: currentTask.title,
            instruction: currentTask.instruction,
            phase: taskIndex,
            step: actionProgress,
            onCancel: onCancel,
            onSuccess: performAction,
            dismantling: true
        )
    }

    private func performAction() {
        let haptic: CampActionHaptic =
            switch currentTask {
            case .extinguishFire: .extinguishFire
            case .packTent: .packTent
            case .secureSupplies: .secureSupplies
            }
        HapticManager.shared.campAction(haptic, settings: settings)

        guard actionProgress + 1 >= requiredActions else {
            actionProgress += 1
            onProgress(taskIndex, actionProgress)
            return
        }

        guard taskIndex < DismantlingTask.allCases.count - 1 else {
            onProgress(taskIndex, requiredActions)
            onComplete()
            return
        }

        taskIndex += 1
        actionProgress = 0
        onProgress(taskIndex, actionProgress)
    }
}
