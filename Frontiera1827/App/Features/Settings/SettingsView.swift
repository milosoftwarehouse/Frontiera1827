import SwiftUI

/// Permette di modificare le preferenze condivise dalle schermate del gioco.
struct SettingsView: View {
    @Environment(GameSettings.self) private var settings
    let onBack: () -> Void

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height
                    )
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.82), .black.opacity(0.46), .black.opacity(0.86)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 22) {
                    Text("IMPOSTAZIONI")
                        .font(.system(size: 30, weight: .bold, design: .serif))
                        .tracking(3)
                        .foregroundStyle(gold)

                    VStack(alignment: .leading, spacing: 20) {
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
                    .padding(22)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.14, green: 0.11, blue: 0.08), .black.opacity(0.94)],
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
                .padding(.horizontal, 28)
                .frame(maxWidth: 520)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    private var gold: Color {
        Color(red: 0.88, green: 0.73, blue: 0.48)
    }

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
                .tint(gold)
                .disabled(!enabled)
        }
        .opacity(enabled ? 1 : 0.45)
    }
}
