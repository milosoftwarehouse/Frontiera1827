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
    @State private var awaitingConfirmation = false

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)
    private let darkWood = Color(red: 0.10, green: 0.075, blue: 0.045)

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.84), .black.opacity(0.48), .black.opacity(0.88)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 0) {
                    Spacer(minLength: 24)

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
                        femaleComingSoonCard
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 28)

                    Spacer()

                    Button {
                        HapticManager.shared.buttonTap(settings: settings)

                        if awaitingConfirmation {
                            onContinue(selectedGender)
                        } else {
                            awaitingConfirmation = true
                        }
                    } label: {
                        Text(awaitingConfirmation ? "CONFERMA SCELTA" : "CONTINUA")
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
                    .padding(.horizontal, 40)
                    .padding(.bottom, 45)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    private var femaleComingSoonCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "person.crop.rectangle.stack")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(gold.opacity(0.75))
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text("DONNA")
                .font(.system(size: 19, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(.white)

            Text(
                "La scelta del personaggio donna sarà una delle possibilità offerte dal prossimo aggiornamento, quando uscirà."
            )
            .font(.system(size: 10, weight: .medium, design: .serif))
            .foregroundStyle(.white.opacity(0.78))
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 250)
        .background(Color(red: 0.12, green: 0.10, blue: 0.085))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(gold.opacity(0.32), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private func genderCard(gender: ProtagonistGender) -> some View {
        let isSelected = selectedGender == gender

        return Button {
            HapticManager.shared.buttonTap(settings: settings)
            selectedGender = gender
            awaitingConfirmation = false
        } label: {
            ZStack {
                LinearGradient(
                    colors: gender == .male
                        ? [Color(red: 0.30, green: 0.23, blue: 0.15), Color(red: 0.08, green: 0.075, blue: 0.065)]
                        : [Color(red: 0.34, green: 0.23, blue: 0.17), Color(red: 0.09, green: 0.07, blue: 0.065)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Text(gender == .male ? "♂" : "♀")
                    .font(.system(size: 112, weight: .regular, design: .serif))
                    .foregroundStyle(gold.opacity(isSelected ? 0.95 : 0.68))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.bottom, 30)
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
