import SwiftUI

/// Permette di modificare le preferenze condivise dalle schermate del gioco.
struct SettingsView: View {
    @Environment(GameSettings.self) private var settings
    let onBack: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                MenuBackdrop()
                Color.black.opacity(0.52).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: GameLayout.inset) {
                        Text("IMPOSTAZIONI")
                            .font(.system(size: 30, weight: .bold, design: .serif))
                            .tracking(3)
                            .foregroundStyle(gold)

                        VStack(alignment: .leading, spacing: GameLayout.inset) {
                            settingsSection("AUDIO")

                            Toggle("Musica di sottofondo", isOn: Bindable(settings).musicEnabled)
                                .tint(gold)

                            volumeControl(
                                title: "Volume musica",
                                value: Bindable(settings).musicVolume,
                                enabled: settings.musicEnabled
                            )

                            Divider().overlay(gold.opacity(0.5))

                            Toggle("Effetti sonori", isOn: Bindable(settings).soundEffectsEnabled)
                                .tint(gold)

                            volumeControl(
                                title: "Volume effetti",
                                value: Bindable(settings).soundEffectsVolume,
                                enabled: settings.soundEffectsEnabled
                            )

                            Divider().overlay(gold.opacity(0.5))

                            settingsSection("GIOCO")

                            Toggle("Vibrazione", isOn: Bindable(settings).vibrationEnabled)
                                .tint(gold)
                        }
                        .font(.system(size: 16, weight: .medium, design: .serif))
                        .foregroundStyle(.white)
                        .padding(GameLayout.inset)
                        .background(
                            LinearGradient(
                                colors: [FrontierPalette.pineLight, FrontierPalette.ink.opacity(0.98)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                        .overlay {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(gold.opacity(0.65), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.4), radius: 16, y: 8)

                        MenuButton(title: "TORNA AL MENU", action: onBack)
                            .frame(maxWidth: 280)
                    }
                    .padding(.horizontal, GameLayout.inset)
                    .frame(maxWidth: 520)
                    .padding(.vertical, GameLayout.margin)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var gold: Color { FrontierPalette.gold }

    private func settingsSection(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .bold, design: .serif))
            .tracking(2)
            .foregroundStyle(gold)
    }

    private func volumeControl(
        title: String,
        value: Binding<Double>,
        enabled: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                Spacer()
                Text("\(Int(value.wrappedValue * 100))%")
                    .monospacedDigit()
                    .foregroundStyle(gold)
            }

            Slider(value: value, in: 0...1)
                .accessibilityLabel(title)
                .tint(gold)
                .disabled(!enabled)
        }
        .opacity(enabled ? 1 : 0.45)
    }
}
