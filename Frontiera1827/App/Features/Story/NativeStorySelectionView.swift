import SwiftUI

enum NativeStory: String, CaseIterable, Identifiable {
    case greatPlains = "Le Grandi Pianure"
    case easternWoodlands = "I Boschi Orientali"
    case southwest = "Il Sud-Ovest"
    case northwestCoast = "La Costa Nord-Occidentale"
    case california = "California e Grande Bacino"
    case centralAmerica = "Le Civiltà dell'America Centrale"
    case southAmerica = "I Popoli del Sud America"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .greatPlains:
            return "Lakota, Cheyenne, Comanche e le nazioni delle praterie."
        case .easternWoodlands:
            return "Haudenosaunee, Algonchini e i popoli delle grandi foreste."
        case .southwest:
            return "Diné, Apache, Hopi e le nazioni Pueblo."
        case .northwestCoast:
            return "Haida, Tlingit, Kwakwaka'wakw e i popoli della costa."
        case .california:
            return "Le nazioni delle coste, delle valli e dei deserti."
        case .centralAmerica:
            return "Maya, Mexica e le grandi culture mesoamericane."
        case .southAmerica:
            return "Mapuche, Quechua, Aymara e molti altri popoli."
        }
    }

    var symbol: String {
        switch self {
        case .greatPlains: return "sun.horizon.fill"
        case .easternWoodlands: return "tree.fill"
        case .southwest: return "mountain.2.fill"
        case .northwestCoast: return "water.waves"
        case .california: return "leaf.fill"
        case .centralAmerica: return "building.columns.fill"
        case .southAmerica: return "mountain.2.circle.fill"
        }
    }
}

/// Presenta le storie dei nativi e apre il racconto scelto.
struct NativeStorySelectionView: View {
    let onBack: () -> Void

    @Environment(GameSettings.self) private var settings

    @State private var selectedStory: NativeStory?
    @State private var showingStoryNotice = false
    @State private var showingNativeStoryReader = false

    private let gold = FrontierPalette.gold
    private let darkWood = FrontierPalette.ink

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image("MainMenuBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.72), .black.opacity(0.86), .black.opacity(0.94)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: GameLayout.gap) {
                            HStack(alignment: .center, spacing: 15) {
                                Image("NativeManualCover")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 92, height: 132)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(gold, lineWidth: 1))
                                    .shadow(color: .black.opacity(0.55), radius: 8, y: 3)
                                    .accessibilityLabel("Copertina del manuale GDR sui Popoli Nativi Americani")

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("FRONTIERA 1827 · GDR")
                                        .font(.system(size: 9, weight: .bold, design: .serif))
                                        .tracking(1.5)
                                        .foregroundStyle(gold.opacity(0.82))

                                    Text("LE VOCI\nDEI POPOLI")
                                        .font(.system(size: 20, weight: .bold, design: .serif))
                                        .tracking(0.8)
                                        .foregroundStyle(gold)
                                        .fixedSize(horizontal: false, vertical: true)

                                    Rectangle()
                                        .fill(gold.opacity(0.65))
                                        .frame(width: 54, height: 1)

                                    Text("Scegli una storia da leggere")
                                        .font(.system(size: 14, weight: .semibold, design: .serif))
                                        .foregroundStyle(.white)

                                    Text("Ogni popolo custodisce una memoria.")
                                        .font(.system(size: 11, design: .serif))
                                        .foregroundStyle(.white.opacity(0.72))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(14)
                            .background(darkWood.opacity(0.95), in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.72), lineWidth: 1))

                            VStack(alignment: .leading, spacing: 10) {
                                Text("STORIE DISPONIBILI")
                                    .font(.system(size: 10, weight: .bold, design: .serif))
                                    .tracking(1.8)
                                    .foregroundStyle(gold.opacity(0.85))
                                    .padding(.leading, 3)

                                ForEach(NativeStory.allCases) { story in
                                    storyCard(story)
                                }
                            }
                        }
                        .padding(.horizontal, GameLayout.inset)
                        .padding(.top, GameLayout.gap)
                        .padding(.bottom, GameLayout.margin)
                        .frame(maxWidth: 620)
                        .frame(maxWidth: .infinity)
                    }

                    Button {
                        HapticManager.shared.buttonTap(settings: settings)
                        onBack()
                    } label: {
                        Label("TORNA ALLA MAPPA", systemImage: "arrow.uturn.backward")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .tracking(1.2)
                            .foregroundStyle(gold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(darkWood)
                            .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold.opacity(0.8), lineWidth: 1.2))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, GameLayout.inset)
                    .padding(.top, 10)
                    .padding(.bottom, GameLayout.margin)
                    .background(.black.opacity(0.88))
                    .overlay(alignment: .top) { Rectangle().fill(gold.opacity(0.45)).frame(height: 1) }
                }

                if let story = selectedStory {
                    storyConfirmationPopup(story)
                        .transition(.opacity.combined(with: .scale(scale: 0.94)))
                        .zIndex(2)
                }

                if showingStoryNotice {
                    storyNoticePopup
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .zIndex(3)
                }

                if showingNativeStoryReader {
                    NativeStoryReaderView {
                        showingNativeStoryReader = false
                    }
                    .transition(.opacity)
                    .zIndex(4)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.25), value: selectedStory)
            .animation(.easeInOut(duration: 0.25), value: showingStoryNotice)
            .animation(.easeInOut(duration: 0.25), value: showingNativeStoryReader)
        }
        .preferredColorScheme(.dark)
    }

    private func storyCard(_ story: NativeStory) -> some View {
        Button {
            HapticManager.shared.buttonTap(settings: settings)
            selectedStory = story
        } label: {
            HStack(spacing: 13) {
                Image(systemName: story.symbol)
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(gold)
                    .frame(width: 42, height: 42)
                    .background(gold.opacity(0.10), in: Circle())
                    .overlay(Circle().stroke(gold.opacity(0.48), lineWidth: 1))

                VStack(alignment: .leading, spacing: 5) {
                    Text(story.rawValue.uppercased())
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(0.7)
                        .foregroundStyle(gold)
                        .multilineTextAlignment(.leading)

                    Text(story.subtitle)
                        .font(.system(size: 11, design: .serif))
                        .foregroundStyle(.white.opacity(0.77))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 2)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(gold.opacity(0.8))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color(red: 0.19, green: 0.14, blue: 0.09), darkWood],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold.opacity(0.38), lineWidth: 1))
            .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Leggi la storia: \(story.rawValue)")
    }

    private func storyConfirmationPopup(_ story: NativeStory) -> some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()
                .onTapGesture {
                    selectedStory = nil
                }

            VStack(spacing: 19) {
                Image(systemName: story.symbol)
                    .font(.system(size: 36))
                    .foregroundStyle(gold)

                Text("STORIA SELEZIONATA")
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundStyle(gold.opacity(0.75))

                Text(story.rawValue.uppercased())
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .tracking(1)
                    .foregroundStyle(gold)
                    .multilineTextAlignment(.center)

                Text(story.subtitle)
                    .font(.system(size: 14, design: .serif))
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text("Preparati a scoprire la memoria, le tradizioni e il destino di questi popoli.")
                    .font(.system(size: 12, design: .serif))
                    .italic()
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)

                VStack(spacing: 11) {
                    Button {
                        HapticManager.shared.buttonTap(settings: settings)
                        selectedStory = nil

                        if story == .greatPlains {
                            showingNativeStoryReader = true
                        } else {
                            showingStoryNotice = true
                        }
                    } label: {
                        Text("AVVIA STORIA")
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(gold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(darkWood)
                            .overlay {
                                RoundedRectangle(cornerRadius: 3)
                                    .stroke(gold, lineWidth: 1.3)
                            }
                    }
                    .buttonStyle(.plain)

                    Button {
                        HapticManager.shared.buttonTap(settings: settings)
                        selectedStory = nil
                    } label: {
                        Text("INDIETRO")
                            .font(.system(size: 12, weight: .bold, design: .serif))
                            .tracking(1.5)
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 5)
            }
            .padding(27)
            .frame(maxWidth: 340)
            .background(darkWood.opacity(0.99))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(gold, lineWidth: 1.5)
            }
            .padding(.horizontal, 25)
        }
    }

    private var storyNoticePopup: some View {
        ZStack {
            Color.black.opacity(0.78)
                .ignoresSafeArea()

            VStack(spacing: 17) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(gold)

                Text("IL RACCONTO TI ATTENDE")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(gold)
                    .multilineTextAlignment(.center)

                Text(
                    "Questa storia è in preparazione. Presto potrai immergerti nel suo racconto attraverso immagini, musica e narrazione."
                )
                .font(.system(size: 13, design: .serif))
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)

                Button {
                    showingStoryNotice = false
                } label: {
                    Text("HO CAPITO")
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .tracking(2)
                        .foregroundStyle(gold)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                        .background(darkWood)
                        .overlay {
                            RoundedRectangle(cornerRadius: 3)
                                .stroke(gold, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
            }
            .padding(28)
            .frame(maxWidth: 340)
            .background(darkWood.opacity(0.99))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .stroke(gold, lineWidth: 1.5)
            }
            .padding(.horizontal, 25)
        }
    }
}
