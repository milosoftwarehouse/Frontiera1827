import SwiftUI

enum CharacterOrigin: String, CaseIterable {
    case northAmerica = "Nord America"
    case europe = "Europa"
    case centralAmerica = "Messico e America Centrale"
    case other = "Altre provenienze"
}

/// Presenta le provenienze disponibili e indirizza alla scelta del territorio.
struct CharacterOriginView: View {
    let onContinue: (CharacterOrigin) -> Void

    @Environment(GameSettings.self) private var settings

    @State private var selectedOrigin: CharacterOrigin = .northAmerica
    @State private var awaitingConfirmation = false

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)

    private let origins: [(CharacterOrigin, String, String, String)] = [
        (.northAmerica, "NorthAmerica", "NORD AMERICA", "Colonie, territori e frontiera"),
        (.europe, "Europe", "EUROPA", "Regni, città e province"),
        (.centralAmerica, "CentralAmerica", "MESSICO E AMERICA CENTRALE", "Nuove repubbliche e territori"),
        (.other, "WorldOrigins", "ALTRE PROVENIENZE", "Africa, Asia, Sud America e Oceania")
    ]

    var body: some View {
        ZStack {
            CreationBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    OriginScreenHeader(
                        step: "TAPPA 2 DI 5",
                        title: "Da dove provieni?",
                        subtitle: "Scegli la macro-area che ha segnato le tue origini.",
                        gold: gold
                    )

                    LazyVGrid(
                        columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(origins, id: \.0) { origin, imageName, title, detail in
                            CharacterOriginChoiceCard(
                                imageName: imageName,
                                title: title,
                                detail: detail,
                                isSelected: selectedOrigin == origin,
                                gold: gold
                            ) {
                                HapticManager.shared.buttonTap(settings: settings)
                                selectedOrigin = origin
                                awaitingConfirmation = false
                            }
                        }
                    }

                    NativeOriginPromoCard(gold: gold)
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 18)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            OriginContinueBar(
                title: awaitingConfirmation ? "CONFERMA PROVENIENZA" : "CONTINUA",
                isEnabled: true,
                gold: gold
            ) {
                HapticManager.shared.buttonTap(settings: settings)
                if awaitingConfirmation {
                    onContinue(selectedOrigin)
                } else {
                    awaitingConfirmation = true
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct CreationBackground: View {
    var body: some View {
        GeometryReader { geometry in
            Image("MainMenuBackground")
                .resizable()
                .scaledToFill()
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.86), .black.opacity(0.58), .black.opacity(0.90)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .ignoresSafeArea()
        }
        .ignoresSafeArea()
    }
}

private struct OriginScreenHeader: View {
    let step: String
    let title: String
    let subtitle: String
    let gold: Color

    var body: some View {
        VStack(spacing: 10) {
            Text(step)
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(2.4)
                .foregroundStyle(gold)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(gold.opacity(0.12), in: Capsule())

            Text(title)
                .font(.system(size: 29, weight: .bold, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white)

            Text(subtitle)
                .font(.system(size: 14, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.74))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 2)
    }
}

private struct CharacterOriginChoiceCard: View {
    let imageName: String
    let title: String
    let detail: String
    let isSelected: Bool
    let gold: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                GeometryReader { geometry in
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                }

                LinearGradient(
                    colors: [.clear, .black.opacity(0.28), .black.opacity(0.76)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(0.9)
                        .foregroundStyle(gold)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)

                    Text(detail)
                        .font(.system(size: 10, weight: .medium, design: .serif))
                        .foregroundStyle(.white.opacity(0.96))
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 8)
                .background(.black.opacity(0.46), in: RoundedRectangle(cornerRadius: 8))
                .padding(9)

                VStack {
                    HStack {
                        Spacer()
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundStyle(isSelected ? gold : .white.opacity(0.72))
                            .padding(9)
                    }
                    Spacer()
                }
            }
            .frame(height: 142)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? gold : gold.opacity(0.32), lineWidth: isSelected ? 2.5 : 1)
            }
            .shadow(color: isSelected ? gold.opacity(0.20) : .black.opacity(0.28), radius: 9, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct NativeOriginPromoCard: View {
    let gold: Color

    var body: some View {
        ZStack(alignment: .leading) {
            GeometryReader { geometry in
                Image("NativeOrigins")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
                    .clipped()
            }

            LinearGradient(
                colors: [.black.opacity(0.16), .black.opacity(0.88)],
                startPoint: .topTrailing,
                endPoint: .bottomLeading
            )

            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(gold)
                    .frame(width: 38, height: 38)
                    .background(.black.opacity(0.42), in: Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("POPOLAZIONI INDIGENE")
                        .font(.system(size: 12, weight: .bold, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)
                    Text("Le loro storie saranno disponibili in un’espansione.")
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(.white.opacity(0.88))
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 0)
            }
            .padding(14)
        }
        .frame(height: 92)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(gold.opacity(0.44), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Popolazioni indigene, bloccate fino a un'espansione")
    }
}

private struct OriginContinueBar: View {
    let title: String
    let isEnabled: Bool
    let gold: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .serif))
                    .tracking(1.2)
                if isEnabled {
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .bold))
                }
            }
            .foregroundStyle(isEnabled ? Color(red: 0.16, green: 0.11, blue: 0.06) : .white.opacity(0.68))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(cornerRadius: 11)
                    .fill(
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
                            )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 11)
                    .stroke(isEnabled ? .white.opacity(0.32) : gold.opacity(0.22), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.28), radius: 7, y: 3)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: 620)
        .frame(maxWidth: .infinity)
        .background(Color(red: 0.24, green: 0.18, blue: 0.12).opacity(0.97))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(gold.opacity(0.42))
                .frame(height: 1)
        }
    }
}

struct NativeOriginInformationDialog: View {
    let gold: Color
    let onDismiss: () -> Void
    let onOpenStory: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 12) {
                Image("NativeManualCover")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 118, height: 166)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold, lineWidth: 1.2))
                    .shadow(color: .black.opacity(0.55), radius: 12, y: 5)
                    .accessibilityLabel("Copertina del manuale GDR I Popoli Nativi Americani")

                Text("LE VOCI DELLA TERRA")
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .tracking(1.8)
                    .foregroundStyle(gold)

                Text("«Ci sono storie che la Frontiera non ha ancora raccontato…»")
                    .font(.system(size: 14, weight: .medium, design: .serif))
                    .italic()
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)

                Text(
                    "Le antiche nazioni di queste terre attendono il momento di raccontare la propria storia. Il manuale GDR dedicato ai Popoli Nativi Americani ne custodisce le vicende."
                )
                .font(.system(size: 12, design: .serif))
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)

                Text("CONTENUTO DELL'ESPANSIONE")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.7)
                    .foregroundStyle(gold.opacity(0.76))

                VStack(spacing: 8) {
                    Button(action: onOpenStory) {
                        dialogButtonTitle("SCEGLI UNA STORIA", gold: gold, strong: true)
                    }
                    .buttonStyle(.plain)

                    Button(action: onDismiss) {
                        dialogButtonTitle("CHIUDI", gold: gold, strong: false)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 2)
            }
            .padding(20)
            .frame(maxWidth: 390)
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
                    .stroke(gold.opacity(0.62), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.55), radius: 22, y: 10)
            .padding(.horizontal, 24)
        }
    }

    private func dialogButtonTitle(_ title: String, gold: Color, strong: Bool) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .bold, design: .serif))
            .tracking(1.2)
            .foregroundStyle(gold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(.black.opacity(strong ? 0.56 : 0.34), in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(gold.opacity(strong ? 0.72 : 0.4), lineWidth: 1)
            }
    }
}
