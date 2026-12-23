import SwiftUI

/// Presenta le origini storiche disponibili per il territorio scelto.
struct CharacterCountryView: View {
    let region: HistoricalRegion?
    let onBack: () -> Void
    let onContinue: (HistoricalOrigin) -> Void

    @Environment(GameSettings.self) private var settings

    @State private var selectedOriginID: String?
    @State private var awaitingConfirmation = false
    @State private var showingHistoricalMessage = false

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)

    private var origins: [HistoricalOrigin] {
        switch region {
        case .northAmerica:
            HistoricalOriginCatalog.origins(in: .northAmerica)
        case .europe:
            EuropeanOriginCatalog.origins(in: .europe)
        case .centralAmerica:
            CentralAmericanOriginCatalog.origins(in: .centralAmerica)
        case .southAmerica:
            SouthAmericanOriginCatalog.origins(in: .southAmerica)
        case .africa:
            AfricanOriginCatalog.origins(in: .africa)
        case .asia:
            AsianOriginCatalog.origins(in: .asia)
        case .middleEast:
            MiddleEasternOriginCatalog.origins(in: .middleEast)
        case .oceania:
            OceanianOriginCatalog.origins(in: .oceania)
        case .none:
            []
        }
    }

    private var selectedOrigin: HistoricalOrigin? {
        guard let selectedOriginID else { return nil }
        return origins.first { $0.id == selectedOriginID }
    }

    var body: some View {
        ZStack {
            CountrySelectionBackground()

            VStack(spacing: 0) {
                countryHeader

                if origins.isEmpty {
                    Spacer()
                    EmptyOriginCatalogView(gold: gold)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 9) {
                            ForEach(origins) { origin in
                                HistoricalOriginChoiceRow(
                                    origin: origin,
                                    isSelected: selectedOriginID == origin.id,
                                    gold: gold
                                ) {
                                    HapticManager.shared.buttonTap(settings: settings)
                                    selectedOriginID = origin.id
                                    awaitingConfirmation = false
                                    withAnimation(.easeInOut(duration: 0.22)) {
                                        showingHistoricalMessage = true
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 14)
                        .padding(.bottom, 18)
                        .frame(maxWidth: 620)
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HistoricalOriginContinueBar(
                selectedOrigin: selectedOrigin,
                title: awaitingConfirmation ? "CONFERMA NASCITA" : "CONTINUA",
                gold: gold,
                isEnabled: selectedOrigin != nil && !showingHistoricalMessage,
                onBack: {
                    HapticManager.shared.buttonTap(settings: settings)
                    onBack()
                }
            ) {
                guard let selectedOrigin else { return }
                HapticManager.shared.buttonTap(settings: settings)
                if awaitingConfirmation {
                    onContinue(selectedOrigin)
                } else {
                    awaitingConfirmation = true
                }
            }
        }
        .overlay {
            if showingHistoricalMessage, let selectedOrigin {
                HistoricalOriginInformationDialog(
                    origin: selectedOrigin,
                    gold: gold
                ) {
                    HapticManager.shared.buttonTap(settings: settings)
                    withAnimation(.easeInOut(duration: 0.22)) {
                        showingHistoricalMessage = false
                    }
                }
                .zIndex(2)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            selectedOriginID = origins.first?.id
        }
        .onChange(of: region) {
            selectedOriginID = origins.first?.id
            awaitingConfirmation = false
            showingHistoricalMessage = false
        }
    }

    private var countryHeader: some View {
        VStack(spacing: 12) {
            HStack {
                Label(region?.rawValue ?? "PROVENIENZA", systemImage: "globe.americas.fill")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(1.2)
                    .foregroundStyle(gold)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text("TAPPA 3 DI 5")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(0.7))
            }

            VStack(spacing: 5) {
                Text("Dove sei nato?")
                    .font(.system(size: 27, weight: .bold, design: .serif))
                    .foregroundStyle(.white)

                Text("Scegli una terra e apri il suo racconto storico.")
                    .font(.system(size: 13, design: .serif))
                    .foregroundStyle(.white.opacity(0.72))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 18)
        .padding(.top, 18)
        .padding(.bottom, 14)
        .frame(maxWidth: 620)
        .frame(maxWidth: .infinity)
        .background(.black.opacity(0.28))
    }
}

private struct CountrySelectionBackground: View {
    var body: some View {
        GeometryReader { geometry in
            Image("MainMenuBackground")
                .resizable()
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.88), .black.opacity(0.72), .black.opacity(0.93)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .ignoresSafeArea()
        }
        .ignoresSafeArea()
    }
}

private struct EmptyOriginCatalogView: View {
    let gold: Color

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "map")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(gold)
                .frame(width: 72, height: 72)
                .background(gold.opacity(0.11), in: Circle())

            Text("CATALOGO IN PREPARAZIONE")
                .font(.system(size: 14, weight: .bold, design: .serif))
                .tracking(1.4)
                .foregroundStyle(gold)

            Text("Le provenienze di questa regione saranno disponibili con un prossimo aggiornamento.")
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(26)
        .frame(maxWidth: 420)
        .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(gold.opacity(0.35), lineWidth: 1)
        }
        .padding(.horizontal, 24)
    }
}

private struct HistoricalOriginChoiceRow: View {
    let origin: HistoricalOrigin
    let isSelected: Bool
    let gold: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: isSelected ? "mappin.and.ellipse" : "mappin")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(isSelected ? Color(red: 0.12, green: 0.09, blue: 0.06) : gold)
                    .frame(width: 38, height: 38)
                    .background(isSelected ? gold : gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 5) {
                    Text(origin.name)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(origin.politicalStatus.rawValue.uppercased())
                        .font(.system(size: 9, weight: .semibold, design: .serif))
                        .tracking(1.1)
                        .foregroundStyle(gold.opacity(0.76))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 4)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                    .font(.system(size: isSelected ? 20 : 13, weight: .semibold))
                    .foregroundStyle(isSelected ? gold : .white.opacity(0.38))
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isSelected ? gold.opacity(0.12) : .black.opacity(0.48),
                in: RoundedRectangle(cornerRadius: 12)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? gold.opacity(0.86) : .white.opacity(0.12), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(origin.name), \(origin.politicalStatus.rawValue)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct HistoricalOriginContinueBar: View {
    let selectedOrigin: HistoricalOrigin?
    let title: String
    let gold: Color
    let isEnabled: Bool
    let onBack: () -> Void
    let action: () -> Void

    var body: some View {
        VStack(spacing: 9) {
            if let selectedOrigin {
                HStack(spacing: 7) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundStyle(gold)
                    Text("SELEZIONATO")
                        .font(.system(size: 9, weight: .bold, design: .serif))
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.66))
                    Text(selectedOrigin.name)
                        .font(.system(size: 11, weight: .semibold, design: .serif))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: 620)
                .padding(.horizontal, 18)
            }

            HStack(spacing: 10) {
                Button(action: onBack) {
                    Label("ORIGINI", systemImage: "arrow.uturn.backward")
                        .font(.system(size: 10, weight: .bold, design: .serif))
                        .tracking(0.7)
                        .foregroundStyle(gold)
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(Color(red: 0.36, green: 0.27, blue: 0.18), in: RoundedRectangle(cornerRadius: 11))
                        .overlay {
                            RoundedRectangle(cornerRadius: 11)
                                .stroke(gold.opacity(0.48), lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)

                Button(action: action) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .tracking(1.1)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundStyle(isEnabled ? Color(red: 0.16, green: 0.11, blue: 0.06) : .white.opacity(0.66))
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(
                        isEnabled
                            ? LinearGradient(
                                colors: [
                                    Color(red: 0.96, green: 0.82, blue: 0.57), Color(red: 0.82, green: 0.62, blue: 0.34)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [
                                    Color(red: 0.40, green: 0.31, blue: 0.22), Color(red: 0.31, green: 0.24, blue: 0.17)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                        in: RoundedRectangle(cornerRadius: 11)
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 11)
                            .stroke(gold.opacity(isEnabled ? 0.5 : 0.22), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .disabled(!isEnabled)
            }
            .frame(maxWidth: 620)
            .padding(.horizontal, 16)
        }
        .padding(.top, 11)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(Color(red: 0.24, green: 0.18, blue: 0.12).opacity(0.97))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(gold.opacity(0.42))
                .frame(height: 1)
        }
    }
}

private struct HistoricalOriginInformationDialog: View {
    let origin: HistoricalOrigin
    let gold: Color
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 14) {
                Image(systemName: "scroll.fill")
                    .font(.system(size: 25))
                    .foregroundStyle(gold)

                Text(origin.name)
                    .font(.system(size: 19, weight: .bold, design: .serif))
                    .foregroundStyle(gold)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(origin.politicalStatus.rawValue.uppercased())
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.6)
                    .foregroundStyle(.white.opacity(0.62))

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 13) {
                        HistoricalOriginMessageSection(
                            title: "CONTESTO STORICO",
                            text: origin.historicalDescription,
                            gold: gold
                        )
                        Divider().overlay(gold.opacity(0.26))
                        HistoricalOriginMessageSection(
                            title: "LA TUA STORIA",
                            text: origin.playerDescription,
                            gold: gold
                        )
                        Divider().overlay(gold.opacity(0.26))
                        HistoricalOriginMessageSection(
                            title: "STATUS POLITICO",
                            text: origin.sovereigntyDescription,
                            gold: gold
                        )
                        Text("RIFERIMENTO STORICO · \(origin.referenceDate.uppercased())")
                            .font(.system(size: 9, weight: .semibold, design: .serif))
                            .tracking(0.8)
                            .foregroundStyle(gold.opacity(0.66))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 3)
                    }
                    .padding(.horizontal, 3)
                }
                .frame(maxHeight: 360)

                Button(action: onDismiss) {
                    Text("HO CAPITO")
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(1.8)
                        .foregroundStyle(Color(red: 0.12, green: 0.09, blue: 0.06))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(gold, in: RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }
            .padding(22)
            .frame(maxWidth: 440)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.16, green: 0.12, blue: 0.08), .black.opacity(0.98)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 16)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(gold.opacity(0.56), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.58), radius: 22, y: 10)
            .padding(.horizontal, 22)
        }
    }
}

private struct HistoricalOriginMessageSection: View {
    let title: String
    let text: String
    let gold: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(1.3)
                .foregroundStyle(gold)

            Text(text)
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(.white.opacity(0.9))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
