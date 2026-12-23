import SwiftUI

private enum CharacterSkin: String, CaseIterable, Identifiable {
    case skin1 = "Chiara"
    case skin2 = "Medio-chiara"
    case skin3 = "Olivastra"
    case skin4 = "Scura"

    var id: String { rawValue }

    var imageName: String {
        switch self {
        case .skin1: "MaleCharacterSkin1"
        case .skin2: "MaleCharacterSkin2"
        case .skin3: "MaleCharacterSkin3"
        case .skin4: "MaleCharacterSkin4"
        }
    }

    var swatchColor: Color {
        switch self {
        case .skin1: Color(red: 0.88, green: 0.72, blue: 0.59)
        case .skin2: Color(red: 0.76, green: 0.54, blue: 0.39)
        case .skin3: Color(red: 0.62, green: 0.39, blue: 0.25)
        case .skin4: Color(red: 0.39, green: 0.23, blue: 0.16)
        }
    }
}

private enum CharacterEyeColor: String, CaseIterable, Identifiable {
    case darkBrown = "Marrone scuro"
    case brown = "Marrone"
    case amber = "Ambra"
    case blue = "Azzurro"
    case green = "Verde"
    case gray = "Grigio"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .darkBrown: Color(red: 0.25, green: 0.13, blue: 0.07)
        case .brown: Color(red: 0.43, green: 0.25, blue: 0.11)
        case .amber: Color(red: 0.68, green: 0.40, blue: 0.10)
        case .blue: Color(red: 0.22, green: 0.48, blue: 0.70)
        case .green: Color(red: 0.34, green: 0.48, blue: 0.22)
        case .gray: Color(red: 0.48, green: 0.52, blue: 0.54)
        }
    }
}

private enum CharacterHairColor: String, CaseIterable, Identifiable {
    case black = "Nero"
    case darkBrown = "Castano scuro"
    case brown = "Castano"
    case lightBrown = "Castano chiaro"
    case darkBlond = "Biondo scuro"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .black: Color(red: 0.10, green: 0.075, blue: 0.06)
        case .darkBrown: Color(red: 0.25, green: 0.14, blue: 0.075)
        case .brown: Color(red: 0.43, green: 0.25, blue: 0.13)
        case .lightBrown: Color(red: 0.58, green: 0.37, blue: 0.20)
        case .darkBlond: Color(red: 0.69, green: 0.52, blue: 0.30)
        }
    }
}

/// Mostra in anteprima i colori scelti per il volto del personaggio.
struct CharacterEyeColorPreviewView: View {
    var onBack: () -> Void = {}
    var onConfirm: () -> Void = {}

    var onAppearanceSelected: (String, String, String) -> Void = { _, _, _ in }

    @Environment(GameSettings.self) private var settings

    @State private var selectedSkin: CharacterSkin = .skin2
    @State private var selectedEyeColor: CharacterEyeColor = .brown
    @State private var selectedHairColor: CharacterHairColor = .darkBrown

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)
    private let backgroundColor = Color(red: 0.10, green: 0.07, blue: 0.045)

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                backgroundColor.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        header

                        Text("PERSONALIZZAZIONE DEL VOLTO")
                            .font(.system(size: 21, weight: .bold, design: .serif))
                            .tracking(1.5)
                            .foregroundStyle(gold)
                            .multilineTextAlignment(.center)

                        characterPortrait
                            .frame(maxWidth: 420)
                            .frame(maxHeight: geometry.size.height * 0.58)

                        skinSection
                        eyeSection
                        hairSection

                        Text("Le modifiche vengono applicate direttamente al ritratto.")
                            .font(.system(size: 12, design: .serif))
                            .foregroundStyle(.white.opacity(0.65))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)

                        actionButtons
                    }
                    .padding(.vertical, 18)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        Text("FRONTIERA 1827")
            .font(.system(size: 14, weight: .bold, design: .serif))
            .tracking(3)
            .foregroundStyle(gold)
    }

    private var characterPortrait: some View {
        ZStack {
            Image(selectedSkin.imageName)
                .resizable()
                .scaledToFit()

            selectedEyeColor.color
                .mask {
                    Image("MaleCharacterBase_EyeMask")
                        .resizable()
                        .scaledToFit()
                }
                .blendMode(.color)

            selectedHairColor.color
                .mask {
                    Image("MaleCharacterBase_HairMask")
                        .resizable()
                        .scaledToFit()
                }
                .blendMode(.color)
        }
        .compositingGroup()
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(gold, lineWidth: 1.5)
        }
        .shadow(color: .black.opacity(0.5), radius: 12)
        .padding(.horizontal, 18)
    }

    private var skinSection: some View {
        VStack(spacing: 12) {
            sectionTitle("CARNAGIONE")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(CharacterSkin.allCases) { option in
                    selectionButton(
                        title: option.rawValue,
                        color: option.swatchColor,
                        isSelected: selectedSkin == option
                    ) {
                        selectedSkin = option
                    }
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private var eyeSection: some View {
        VStack(spacing: 12) {
            sectionTitle("COLORE DEGLI OCCHI")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(CharacterEyeColor.allCases) { option in
                    selectionButton(
                        title: option.rawValue,
                        color: option.color,
                        isSelected: selectedEyeColor == option
                    ) {
                        selectedEyeColor = option
                    }
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private var hairSection: some View {
        VStack(spacing: 12) {
            sectionTitle("COLORE DEI CAPELLI")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(CharacterHairColor.allCases) { option in
                    selectionButton(
                        title: option.rawValue,
                        color: option.color,
                        isSelected: selectedHairColor == option
                    ) {
                        selectedHairColor = option
                    }
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private var actionButtons: some View {
        HStack(spacing: 12) {
            actionButton(title: "INDIETRO", secondary: true) {
                onBack()
            }

            actionButton(title: "CONFERMA", secondary: false) {
                onAppearanceSelected(
                    selectedSkin.rawValue,
                    selectedEyeColor.rawValue,
                    selectedHairColor.rawValue
                )
                onConfirm()
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 16, weight: .bold, design: .serif))
            .tracking(2)
            .foregroundStyle(gold)
    }

    private func selectionButton(
        title: String,
        color: Color,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticManager.shared.buttonTap(settings: settings)
            withAnimation(.easeInOut(duration: 0.2)) {
                action()
            }
        } label: {
            VStack(spacing: 8) {
                Circle()
                    .fill(color)
                    .frame(width: 34, height: 34)
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.65), lineWidth: 1)
                    }

                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(0.5)
                    .foregroundStyle(isSelected ? gold : .white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                isSelected ? gold.opacity(0.15) : Color.white.opacity(0.04)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 6)
                    .stroke(
                        isSelected ? gold : gold.opacity(0.25),
                        lineWidth: isSelected ? 2 : 1
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: 6))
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
                        ? backgroundColor.opacity(0.65)
                        : backgroundColor.opacity(0.95)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(
                            gold.opacity(secondary ? 0.55 : 1),
                            lineWidth: 1.5
                        )
                }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CharacterEyeColorPreviewView()
        .environment(GameSettings())
}
