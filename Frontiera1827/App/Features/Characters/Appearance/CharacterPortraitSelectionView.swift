import SwiftUI

/// Consente di scegliere il ritratto da associare al personaggio.
struct CharacterPortraitSelectionView: View {
    @Environment(GameSettings.self) private var settings

    let gender: ProtagonistGender
    let onBack: () -> Void
    let onContinue: (String) -> Void

    @State private var selectedPortrait = 1

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)
    private let darkWood = Color(red: 0.10, green: 0.075, blue: 0.045)

    private var portraitPrefix: String {
        gender == .male ? "MaleCharacter" : "FemaleCharacter"
    }

    private var portraitName: String {
        "\(portraitPrefix)\(selectedPortrait)"
    }

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()

                Image("MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .opacity(0.35)
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.black.opacity(0.25), .black.opacity(0.85)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 12) {
                    header

                    Text("SCEGLI IL TUO VOLTO")
                        .font(.system(size: 23, weight: .bold, design: .serif))
                        .tracking(2)
                        .foregroundStyle(gold)
                        .multilineTextAlignment(.center)

                    Text("Seleziona il ritratto che rappresenterà il tuo protagonista.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)

                    Image(portraitName)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: geometry.size.height * 0.35)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(gold, lineWidth: 2)
                        }
                        .shadow(color: .black.opacity(0.6), radius: 12)

                    Text("RITRATTO \(selectedPortrait) DI 12")
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(2)
                        .foregroundStyle(gold)

                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(1...12, id: \.self) { number in
                                portraitThumbnail(number)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 6)
                    }

                    HStack(spacing: 12) {
                        actionButton(title: "INDIETRO", secondary: true) {
                            onBack()
                        }

                        actionButton(title: "CONFERMA", secondary: false) {
                            onContinue(portraitName)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                }
                .padding(.top, 12)
            }
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack {
            Text("FRONTIERA 1827")
                .font(.system(size: 13, weight: .bold, design: .serif))
                .tracking(3)
                .foregroundStyle(gold)

            Spacer()

            Text("CREAZIONE PERSONAGGIO")
                .font(.system(size: 9, weight: .semibold, design: .serif))
                .tracking(1)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(.horizontal, 20)
    }

    private func portraitThumbnail(_ number: Int) -> some View {
        let isSelected = selectedPortrait == number

        return Button {
            HapticManager.shared.buttonTap(settings: settings)
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedPortrait = number
            }
        } label: {
            Image("\(portraitPrefix)\(number)")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .aspectRatio(2 / 3, contentMode: .fit)
                .clipped()
                .overlay {
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(
                            isSelected ? gold : Color.white.opacity(0.25),
                            lineWidth: isSelected ? 3 : 1
                        )
                }
                .overlay(alignment: .bottomTrailing) {
                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 19))
                            .foregroundStyle(gold)
                            .padding(5)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 5))
        }
        .buttonStyle(.plain)
    }

    private func actionButton(
        title: String,
        secondary: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticManager.shared.buttonTap(settings: settings)
            action()
        } label: {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .serif))
                .tracking(1.5)
                .foregroundStyle(gold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    secondary
                        ? darkWood.opacity(0.65)
                        : darkWood.opacity(0.95)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(gold.opacity(secondary ? 0.55 : 1), lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
    }
}
