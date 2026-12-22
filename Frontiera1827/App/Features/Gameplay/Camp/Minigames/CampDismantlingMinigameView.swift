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

    var symbol: String {
        switch self {
        case .extinguishFire: "flame"
        case .packTent: "tent.fill"
        case .secureSupplies: "shippingbox.fill"
        }
    }
}

struct CampDismantlingMinigameView: View {
    @Environment(GameSettings.self) private var settings

    let onCancel: () -> Void
    let onComplete: () -> Void
    let onProgress: (Int, Int) -> Void

    @State private var taskIndex: Int
    @State private var actionProgress: Int
    @State private var completedTasks: Set<DismantlingTask> = []

    init(
        initialTaskIndex: Int = 0,
        initialActionProgress: Int = 0,
        onCancel: @escaping () -> Void,
        onComplete: @escaping () -> Void,
        onProgress: @escaping (Int, Int) -> Void
    ) {
        _taskIndex = State(initialValue: min(max(initialTaskIndex, 0), DismantlingTask.allCases.count - 1))
        _actionProgress = State(initialValue: min(max(initialActionProgress, 0), 2))
        self.onCancel = onCancel
        self.onComplete = onComplete
        self.onProgress = onProgress
    }

    private let requiredActions = 3
    private let parchment = Color(red: 0.91, green: 0.82, blue: 0.64)
    private let ink = Color(red: 0.16, green: 0.11, blue: 0.07)

    private var currentTask: DismantlingTask {
        DismantlingTask.allCases[taskIndex]
    }

    private var currentArtworkName: String {
        switch currentTask {
        case .extinguishFire: "DismantleFireScene"
        case .packTent: "DismantleTentScene"
        case .secureSupplies: "DismantleSuppliesScene"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.10, green: 0.08, blue: 0.06), Color(red: 0.24, green: 0.16, blue: 0.09)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                HStack {
                    Text("PREPARATIVI DI PARTENZA")
                        .font(.system(size: 12, weight: .black, design: .serif))
                        .tracking(1.3)
                        .foregroundStyle(parchment)
                    Spacer()
                    Button("ANNULLA", action: onCancel)
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .foregroundStyle(parchment.opacity(0.85))
                }

                Image(currentArtworkName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 310)
                    .clipped()
                    .overlay(alignment: .bottom) {
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.72)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                        .frame(height: 120)
                        .overlay(alignment: .bottomLeading) {
                            Text("Smantellare il campo")
                                .font(.system(size: 21, weight: .bold, design: .serif))
                                .foregroundStyle(.white)
                                .padding(16)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(parchment.opacity(0.7), lineWidth: 1))

                HStack(spacing: 8) {
                    ForEach(Array(DismantlingTask.allCases.enumerated()), id: \.element.id) { index, task in
                        VStack(spacing: 6) {
                            Image(systemName: completedTasks.contains(task) ? "checkmark.circle.fill" : task.symbol)
                                .font(.system(size: 17, weight: .bold))
                            Text("\(index + 1)")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                        }
                        .foregroundStyle(completedTasks.contains(task) ? parchment : .white.opacity(0.55))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(ink.opacity(0.65), in: RoundedRectangle(cornerRadius: 5))
                    }
                }

                VStack(spacing: 9) {
                    Text(currentTask.title)
                        .font(.system(size: 18, weight: .black, design: .serif))
                        .tracking(0.6)
                        .foregroundStyle(ink)
                    Text(currentTask.instruction)
                        .font(.system(size: 13, design: .serif))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(ink.opacity(0.85))

                    ProgressView(value: Double(actionProgress), total: Double(requiredActions))
                        .tint(Color(red: 0.49, green: 0.30, blue: 0.12))
                        .padding(.vertical, 5)

                    Button(action: performAction) {
                        Label(actionLabel, systemImage: currentTask.symbol)
                            .font(.system(size: 12, weight: .black, design: .serif))
                            .tracking(0.8)
                            .foregroundStyle(parchment)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(ink, in: RoundedRectangle(cornerRadius: 5))
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
                .background(parchment, in: RoundedRectangle(cornerRadius: 7))

                Text("AZIONE \(actionProgress + 1) DI \(requiredActions) · FASE \(taskIndex + 1) DI \(DismantlingTask.allCases.count)")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(parchment.opacity(0.75))

                Spacer(minLength: 0)
            }
            .padding(16)
        }
        .preferredColorScheme(.dark)
    }

    private func performAction() {
        let haptic: CampActionHaptic = switch currentTask {
        case .extinguishFire: .extinguishFire
        case .packTent: .packTent
        case .secureSupplies: .secureSupplies
        }
        HapticManager.shared.campAction(haptic, settings: settings)

        actionProgress += 1

        guard actionProgress >= requiredActions else {
            onProgress(taskIndex, actionProgress)
            return
        }

        completedTasks.insert(currentTask)
        guard taskIndex < DismantlingTask.allCases.count - 1 else {
            onProgress(taskIndex, actionProgress)
            onComplete()
            return
        }

        taskIndex += 1
        actionProgress = 0
        onProgress(taskIndex, actionProgress)
    }

    private var actionLabel: String {
        switch currentTask {
        case .extinguishFire: "GETTA ACQUA SULLE BRACI"
        case .packTent: "RIPIEGA LA TELA"
        case .secureSupplies: "SISTEMA IL CARICO"
        }
    }
}
