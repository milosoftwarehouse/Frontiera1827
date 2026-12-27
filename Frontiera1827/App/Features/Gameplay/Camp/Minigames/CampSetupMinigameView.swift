import SwiftUI

private enum CampSetupTask: String, CaseIterable, Identifiable {
    case raiseTent
    case prepareFire
    case unloadSupplies

    var id: String { rawValue }

    var title: String {
        switch self {
        case .raiseTent: "MONTA LA TENDA"
        case .prepareFire: "PREPARA IL FOCOLARE"
        case .unloadSupplies: "SCARICA LE PROVVISTE"
        }
    }

    var instruction: String {
        switch self {
        case .raiseTent: "Apri la tela, pianta i pali e fissa i tiranti."
        case .prepareFire: "Sistema la legna e prepara l'esca per accendere il fuoco."
        case .unloadSupplies: "Slega il carico e sistema le provviste nell'accampamento."
        }
    }


}

/// Guida il montaggio del campo e comunica i progressi della fase corrente.
struct CampSetupMinigameView: View {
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
        _taskIndex = State(initialValue: min(max(initialTaskIndex, 0), CampSetupTask.allCases.count - 1))
        _actionProgress = State(initialValue: min(max(initialActionProgress, 0), 2))
        self.portrait = portrait
        self.onCancel = onCancel
        self.onComplete = onComplete
        self.onProgress = onProgress
    }

    private let requiredActions = 3
    private var currentTask: CampSetupTask {
        CampSetupTask.allCases[taskIndex]
    }

    private var currentArtworkName: String {
        let female = portrait == "FemaleCharacterBase"
        switch currentTask {
        case .raiseTent: return female ? "SetupTentFemale" : "SetupTentScene"
        case .prepareFire: return female ? "SetupFireFemale" : "SetupFireScene"
        case .unloadSupplies: return female ? "SetupSuppliesFemale" : "SetupSuppliesScene"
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
            dismantling: false
        )
    }

    private func performAction() {
        let haptic: CampActionHaptic =
            switch currentTask {
            case .raiseTent: .raiseTent
            case .prepareFire: .prepareFire
            case .unloadSupplies: .unloadSupplies
            }
        HapticManager.shared.campAction(haptic, settings: settings)

        guard actionProgress + 1 >= requiredActions else {
            actionProgress += 1
            onProgress(taskIndex, actionProgress)
            return
        }

        guard taskIndex < CampSetupTask.allCases.count - 1 else {
            onProgress(taskIndex, requiredActions)
            onComplete()
            return
        }

        taskIndex += 1
        actionProgress = 0
        onProgress(taskIndex, actionProgress)
    }
}
