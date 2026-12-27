import SwiftUI

enum ProtagonistGender {
    case male
    case female
}

/// Avvia la creazione del protagonista con la scelta del genere.
struct CharacterCreationView: View {
    let onContinue: (ProtagonistGender) -> Void

    @Environment(GameSettings.self) private var settings

    @State private var selectedGender: ProtagonistGender = .male

    private let gold = FrontierPalette.gold
    private let darkWood = FrontierPalette.ink

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                MenuBackdrop()
                Color.black.opacity(0.74).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        Spacer(minLength: 10)

                        Text("CREAZIONE DEL PERSONAGGIO")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .tracking(3)
                            .foregroundStyle(gold)

                        Text("Chi interpreterai?")
                            .font(.system(size: 29, weight: .semibold, design: .serif))
                            .foregroundStyle(.white)
                            .padding(.top, 14)

                        Text("Scegli il protagonista della tua storia.")
                            .font(.system(size: 15, design: .serif))
                            .foregroundStyle(.white.opacity(0.78))
                            .padding(.top, 8)

                        HStack(spacing: 14) {
                            genderCard(gender: .male)
                            genderCard(gender: .female)
                        }
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.top, GameLayout.inset)

                        Spacer()

                        Button {
                            HapticManager.shared.buttonTap(settings: settings)

                            onContinue(selectedGender)
                        } label: {
                            Text("CONTINUA")
                                .font(.system(size: 15, weight: .bold, design: .serif))
                                .tracking(2)
                                .foregroundStyle(gold)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(darkWood)
                                .overlay {
                                    RoundedRectangle(cornerRadius: 3)
                                        .stroke(gold.opacity(0.8), lineWidth: 1.5)
                                }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.bottom, GameLayout.margin)
                    }
                    .frame(maxWidth: 620, minHeight: geometry.size.height)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
    }

    private func genderCard(gender: ProtagonistGender) -> some View {
        let isSelected = selectedGender == gender

        return Button {
            HapticManager.shared.buttonTap(settings: settings)
            selectedGender = gender
        } label: {
            ZStack {
                LinearGradient(
                    colors: gender == .male
                        ? [Color(red: 0.30, green: 0.23, blue: 0.15), Color(red: 0.08, green: 0.075, blue: 0.065)]
                        : [Color(red: 0.34, green: 0.23, blue: 0.17), Color(red: 0.09, green: 0.07, blue: 0.065)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(gender == .male ? "MaleCharacterBase" : "FemaleCharacterBase")
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .overlay {
                        LinearGradient(
                            colors: [.clear, .black.opacity(0.78)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                    }
                VStack {
                    HStack {
                        Spacer()
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22, weight: .medium))
                            .foregroundStyle(isSelected ? gold : .white.opacity(0.45))
                    }
                    Spacer()
                    VStack(alignment: .leading, spacing: 5) {
                        Text(gender == .male ? "UOMO" : "DONNA")
                            .font(.system(size: 19, weight: .bold, design: .serif))
                            .tracking(2)
                        Text(isSelected ? "SELEZIONATO" : "SCEGLI QUESTO PERSONAGGIO")
                            .font(.system(size: 9, weight: .bold, design: .serif))
                            .tracking(1.2)
                            .foregroundStyle(gold)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(14)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 250)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isSelected ? gold : gold.opacity(0.32),
                        lineWidth: isSelected ? 2.5 : 1
                    )
            }
            .shadow(color: isSelected ? gold.opacity(0.24) : .black.opacity(0.3), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(gender == .male ? "Personaggio uomo" : "Personaggio donna")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
