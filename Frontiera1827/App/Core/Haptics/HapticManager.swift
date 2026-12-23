import UIKit

enum CampActionHaptic {
    case extinguishFire
    case packTent
    case secureSupplies
    case raiseTent
    case prepareFire
    case unloadSupplies
}

/// Associa le azioni dell’accampamento alle risposte tattili del dispositivo.
@MainActor
final class HapticManager {
    static let shared = HapticManager()

    private init() {}

    func buttonTap(settings: GameSettings) {
        guard settings.vibrationEnabled else {
            return
        }

        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    func waterCollectionStarted(settings: GameSettings) {
        guard settings.vibrationEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }

    func waterCollectionProgress(settings: GameSettings) {
        guard settings.vibrationEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    func waterCollectionCompleted(settings: GameSettings) {
        guard settings.vibrationEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    func campAction(_ action: CampActionHaptic, settings: GameSettings) {
        guard settings.vibrationEnabled else { return }

        switch action {
        case .extinguishFire:
            impact(style: .soft, intensity: 0.48)
        case .packTent:
            impact(style: .rigid, intensity: 0.62)
        case .secureSupplies:
            impact(style: .heavy, intensity: 0.78)
        case .raiseTent:
            impact(style: .rigid, intensity: 0.45)
        case .prepareFire:
            impact(style: .soft, intensity: 0.24)
        case .unloadSupplies:
            impact(style: .medium, intensity: 0.55)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(130))
                guard settings.vibrationEnabled else { return }
                impact(style: .medium, intensity: 0.35)
            }
        }
    }

    private func impact(
        style: UIImpactFeedbackGenerator.FeedbackStyle,
        intensity: CGFloat
    ) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred(intensity: intensity)
    }
}
