import SwiftUI

/// Presenta il catalogo dei manuali e le relative copertine.
struct ManualPageView: View {
    let onBack: () -> Void

    @State private var showingUnavailableMessage = false

    private let gold = Color(
        red: 0.88,
        green: 0.73,
        blue: 0.48
    )

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .overlay(Color.black.opacity(0.78))

                LinearGradient(
                    colors: [Color(red: 0.22, green: 0.14, blue: 0.08).opacity(0.42), .clear, .black.opacity(0.70)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                VStack(spacing: 0) {
                    ManualPageTopBar(onBack: onBack, gold: gold)

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 22) {
                            ManualCatalogHero(gold: gold)

                            HStack(spacing: 12) {
                                Rectangle().fill(gold.opacity(0.45)).frame(height: 1)
                                Text("I MANUALI")
                                    .font(.system(size: 10, weight: .bold, design: .serif))
                                    .tracking(2.2)
                                    .foregroundStyle(gold.opacity(0.82))
                                    .fixedSize()
                                Rectangle().fill(gold.opacity(0.45)).frame(height: 1)
                            }

                            ManualShowcaseCard(
                                coverName: "CoverGDRManual",
                                title: "MANUALE BASE",
                                subtitle: "EDIZIONE PLAY TEST · AEGIS EDITORE",
                                description:
                                    "Le regole per creare il tuo protagonista, attraversare la Frontiera e vivere ogni scelta nel mondo di Frontiera 1827.",
                                status: "GIOCO DI RUOLO WESTERN",
                                actionTitle: "ACQUISTA IL MANUALE BASE",
                                gold: gold
                            ) {
                                withAnimation(.spring(response: 0.35)) {
                                    showingUnavailableMessage = true
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                    withAnimation(.easeOut(duration: 0.3)) {
                                        showingUnavailableMessage = false
                                    }
                                }
                            }

                            ManualShowcaseCard(
                                coverName: "NativeManualCover",
                                title: "I POPOLI NATIVI AMERICANI",
                                subtitle: "MANUALE DI ESPANSIONE",
                                description:
                                    "Storia, cultura e tradizioni dei popoli indigeni nel 1827. Un’espansione dedicata alle loro terre, alle loro nazioni e alle storie che la Frontiera deve ancora raccontare.",
                                status: "ESPANSIONE UFFICIALE",
                                actionTitle: nil,
                                gold: gold
                            ) {}

                            Text("Una pubblicazione AEGIS Editore")
                                .font(.system(size: 12, design: .serif))
                                .italic()
                                .foregroundStyle(.white.opacity(0.58))
                                .padding(.top, 2)
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 24)
                        .padding(.bottom, 34)
                        .frame(maxWidth: 600)
                        .frame(maxWidth: .infinity)
                    }
                }

                if showingUnavailableMessage {
                    VStack {
                        Text("LINK NON ANCORA DISPONIBILE")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(gold)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 14)
                            .background(Color.black.opacity(0.95))
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(gold.opacity(0.8), lineWidth: 1))
                            .shadow(color: .black.opacity(0.5), radius: 10, y: 5)

                        Spacer()
                    }
                    .padding(.top, 65)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }
}

private struct ManualPageTopBar: View {
    let onBack: () -> Void
    let gold: Color

    var body: some View {
        HStack(spacing: 13) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(gold)
                    .frame(width: 40, height: 40)
                    .background(.black.opacity(0.48), in: Circle())
                    .overlay(Circle().stroke(gold.opacity(0.55), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Torna al menu")

            VStack(alignment: .leading, spacing: 2) {
                Text("AEGIS EDITORE")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.8)
                    .foregroundStyle(gold.opacity(0.75))
                Text("MANUALI DEL GDR")
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .tracking(1.1)
                    .foregroundStyle(.white.opacity(0.94))
            }

            Spacer()

            Image(systemName: "books.vertical.fill")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(gold.opacity(0.82))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.black.opacity(0.48))
        .overlay(alignment: .bottom) { Rectangle().fill(gold.opacity(0.36)).frame(height: 1) }
    }
}

private struct ManualCatalogHero: View {
    let gold: Color

    var body: some View {
        VStack(spacing: 9) {
            Text("IL MONDO DI")
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(3)
                .foregroundStyle(gold.opacity(0.78))

            Text("FRONTIERA 1827")
                .font(.system(size: 30, weight: .black, design: .serif))
                .tracking(1.8)
                .foregroundStyle(gold)
                .multilineTextAlignment(.center)
                .shadow(color: .black.opacity(0.5), radius: 6, y: 2)

            HStack(spacing: 9) {
                Rectangle().fill(gold.opacity(0.55)).frame(width: 38, height: 1)
                Text("GIOCO DI RUOLO WESTERN")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.84))
                Rectangle().fill(gold.opacity(0.55)).frame(width: 38, height: 1)
            }

            Text("Regole, storie e nuove terre da esplorare.")
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(.white.opacity(0.76))
                .multilineTextAlignment(.center)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 19)
        .padding(.horizontal, 12)
        .background(.black.opacity(0.27), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.22), lineWidth: 1))
    }
}

private struct ManualShowcaseCard: View {
    let coverName: String
    let title: String
    let subtitle: String
    let description: String
    let status: String
    let actionTitle: String?
    let gold: Color
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .top, spacing: 17) {
                Image(coverName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 116, height: 166)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(gold, lineWidth: 1.3))
                    .shadow(color: .black.opacity(0.58), radius: 11, y: 5)
                    .accessibilityLabel("Copertina: \(title)")

                VStack(alignment: .leading, spacing: 9) {
                    Text(status)
                        .font(.system(size: 8, weight: .black, design: .serif))
                        .tracking(1.2)
                        .foregroundStyle(gold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(gold.opacity(0.11), in: Capsule())
                        .overlay(Capsule().stroke(gold.opacity(0.32), lineWidth: 1))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(title)
                        .font(.system(size: 18, weight: .black, design: .serif))
                        .tracking(0.4)
                        .foregroundStyle(gold)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(subtitle)
                        .font(.system(size: 10, weight: .semibold, design: .serif))
                        .tracking(0.9)
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 0)

                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(gold.opacity(0.62))
                }
                .frame(maxWidth: .infinity, minHeight: 166, alignment: .leading)
            }

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, gold.opacity(0.48), .clear], startPoint: .leading, endPoint: .trailing)
                )
                .frame(height: 1)

            Text(description)
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(.white.opacity(0.86))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            if let actionTitle {
                Button(action: action) {
                    HStack(spacing: 9) {
                        Text(actionTitle)
                        Image(systemName: "arrow.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .font(.system(size: 11, weight: .black, design: .serif))
                    .tracking(0.8)
                    .foregroundStyle(Color(red: 0.17, green: 0.11, blue: 0.06))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [
                                Color(red: 0.96, green: 0.82, blue: 0.57), Color(red: 0.78, green: 0.55, blue: 0.27)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 5)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(.white.opacity(0.35), lineWidth: 1))
                    .shadow(color: .black.opacity(0.3), radius: 5, y: 3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(17)
        .background(
            LinearGradient(
                colors: [Color(red: 0.22, green: 0.16, blue: 0.10), Color(red: 0.08, green: 0.06, blue: 0.045)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 13)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 13)
                .stroke(gold.opacity(0.48), lineWidth: 1)
                .padding(3)
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(gold.opacity(0.2), lineWidth: 1))
        }
        .shadow(color: .black.opacity(0.45), radius: 13, y: 7)
    }
}
