import SwiftUI

/// Restringe la scelta dell’origine alla regione selezionata.
struct CharacterRegionSelectionView: View {
    let onBack: () -> Void
    let onContinue: (HistoricalRegion) -> Void

    @Environment(GameSettings.self) private var settings

    @State private var selectedRegion: HistoricalRegion = .southAmerica
    @State private var awaitingConfirmation = false

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)
    private let darkWood = Color(red: 0.10, green: 0.075, blue: 0.045)

    private struct RegionOption: Identifiable {
        let region: HistoricalRegion
        let symbol: String
        let title: String
        let description: String

        var id: HistoricalRegion { region }
    }

    private let regions: [RegionOption] = [
        RegionOption(
            region: .southAmerica, symbol: "globe.americas.fill", title: "SUD AMERICA",
            description: "Le terre del continente meridionale"),
        RegionOption(
            region: .africa, symbol: "sun.horizon.fill", title: "AFRICA",
            description: "Regni, imperi e territori africani"),
        RegionOption(
            region: .asia, symbol: "mountain.2.fill", title: "ASIA", description: "Le grandi terre dell'Oriente"),
        RegionOption(
            region: .middleEast, symbol: "building.columns.fill", title: "MEDIO ORIENTE",
            description: "Antichi regni e territori del Levante"),
        RegionOption(
            region: .oceania, symbol: "water.waves", title: "OCEANIA",
            description: "Isole e culture dell'immenso Pacifico")
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                Color.black.opacity(0.84)

                VStack(spacing: 0) {
                    Spacer(minLength: 35)

                    Text("FRONTIERA 1827")
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .tracking(3)
                        .foregroundStyle(gold)

                    Text("ALTRE PROVENIENZE")
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .tracking(2)
                        .foregroundStyle(gold.opacity(0.8))
                        .padding(.top, 12)

                    Text("Scegli la tua terra.")
                        .font(.system(size: 24, weight: .semibold, design: .serif))
                        .foregroundStyle(.white)
                        .padding(.top, 24)

                    Text("Seleziona la macroarea geografica da cui provieni.")
                        .font(.system(size: 13, design: .serif))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 25)
                        .padding(.top, 8)

                    Button {
                        HapticManager.shared.buttonTap(settings: settings)
                        onBack()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "arrow.left")
                            Text("TORNA ALLE ORIGINI")
                        }
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 11)
                        .background(darkWood)
                        .overlay {
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(gold.opacity(0.65), lineWidth: 1)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 18)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(regions) { option in
                                regionCard(option)
                            }
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 22)
                    }

                    Button {
                        HapticManager.shared.buttonTap(settings: settings)

                        if awaitingConfirmation {
                            onContinue(selectedRegion)
                        } else {
                            awaitingConfirmation = true
                        }
                    } label: {
                        Text(awaitingConfirmation ? "CONFERMA MACRO-AREA" : "CONTINUA")
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .tracking(1.5)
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
                    .padding(.bottom, 30)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .ignoresSafeArea()
        }
        .preferredColorScheme(.dark)
    }

    private func regionCard(_ option: RegionOption) -> some View {
        let isSelected = selectedRegion == option.region

        return Button {
            HapticManager.shared.buttonTap(settings: settings)
            selectedRegion = option.region
            awaitingConfirmation = false
        } label: {
            HStack(spacing: 15) {
                Image(systemName: option.symbol)
                    .font(.system(size: 25))
                    .foregroundStyle(gold)
                    .frame(width: 42)

                VStack(alignment: .leading, spacing: 5) {
                    Text(option.title)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)

                    Text(option.description)
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.leading)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 21))
                    .foregroundStyle(isSelected ? gold : gold.opacity(0.4))
            }
            .padding(15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(darkWood.opacity(0.95))
            .overlay {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isSelected ? gold : gold.opacity(0.25), lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
    }
}
