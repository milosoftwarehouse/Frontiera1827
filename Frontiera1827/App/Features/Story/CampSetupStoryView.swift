import SwiftUI

struct CampSetupStoryView: View {
    let characterName: String
    let isFemaleCharacter: Bool
    let onClose: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var currentChapter = 0
    @State private var displayedText = ""
    @State private var isTyping = true

    private struct Chapter {
        let title: String
        let text: String
    }

    private var chapters: [Chapter] {
        [
            Chapter(
                title: "La radura è sua",
                text: "L’atto di proprietà riposa nella bisaccia. Dopo il viaggio, \(characterName) riconosce il terreno affidato da suo padre: una radura quieta, chiusa dagli alberi e ancora tutta da conoscere. Non c’è una casa. Per la prima notte bisogna preparare un riparo."
            ),
            Chapter(
                title: "Scaricare il necessario",
                text: "\(characterName) smonta e mette piede a terra. Dal basto scendono la tela, le coperte e le poche cose portate da casa. Il cavallo aspetta vicino, paziente come quando \(characterName) era bambino."
            ),
            Chapter(
                title: "Un posto sicuro",
                text: "Prima di pensare alla tenda, \(characterName) conduce il cavallo su un tratto d’erba asciutto. Lo lega dove può brucare senza impigliarsi e gli allenta i finimenti. Il compagno di una vita è al sicuro; ora si può lavorare."
            ),
            Chapter(
                title: "La tela prende forma",
                text: "Con il martello e i picchetti, \(characterName) tende la tela fra gli alberi. Il primo colpo affonda storto; il successivo trova terra più ferma. Poco alla volta il riparo si alza e tiene fuori l’umidità del bosco."
            ),
            Chapter(
                title: "Preparare il focolare",
                text: "Vicino alla tenda, ma abbastanza lontano dalla tela, \(characterName) sistema le pietre del focolare e raccoglie la legna. La pentola e le provviste trovano posto a portata di mano. Per stasera, questo basta."
            ),
            Chapter(
                title: "La prima sera",
                text: "Quando scende il crepuscolo, il campo è pronto. Il cavallo pascola poco distante e la radura non sembra più un luogo sconosciuto. \(characterName) guarda la tenda, poi il bosco oltre il fuoco: questa terra sarà casa, se saprà conquistarsela giorno dopo giorno."
            )
        ]
    }

    private var artworkName: String {
        "CampSetup\(isFemaleCharacter ? "Female" : "Male")\(currentChapter + 1)"
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                Image(artworkName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()
                LinearGradient(
                    colors: [.black.opacity(0.10), .clear, .black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Text("FRONTIERA 1827")
                            .font(.system(size: 15, weight: .bold, design: .serif))
                            .tracking(3)
                            .foregroundStyle(FrontierPalette.gold)
                        Spacer()
                        Text("\(currentChapter + 1)/\(chapters.count)")
                            .font(.system(.caption, design: .serif).bold())
                            .foregroundStyle(FrontierPalette.gold)
                    }
                    .padding(.horizontal, 22)
                    .padding(.top, 24)

                    Spacer(minLength: 10)

                    VStack(spacing: 13) {
                        Text("IL PRIMO ACCAMPAMENTO")
                            .font(.system(size: 10, weight: .bold, design: .serif))
                            .tracking(2)
                            .foregroundStyle(FrontierPalette.gold.opacity(0.82))
                        Text(chapters[currentChapter].title)
                            .font(.system(size: 21, weight: .bold, design: .serif))
                            .foregroundStyle(FrontierPalette.gold)
                            .multilineTextAlignment(.center)

                        ScrollView(showsIndicators: false) {
                            Text(displayedText)
                                .font(.system(size: 15, design: .serif))
                                .foregroundStyle(.white)
                                .lineSpacing(6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: min(210, geometry.size.height * 0.28))

                        HStack {
                            if isTyping {
                                Button(action: showCompleteText) {
                                    Text("MOSTRA TUTTO")
                                        .font(.system(size: 11, weight: .bold, design: .serif))
                                        .tracking(1)
                                        .foregroundStyle(FrontierPalette.gold)
                                }
                                .buttonStyle(.plain)
                            } else {
                                Button {
                                    if currentChapter > 0 {
                                        currentChapter -= 1
                                    }
                                } label: {
                                    Text("INDIETRO")
                                        .font(.system(size: 11, weight: .bold, design: .serif))
                                        .tracking(1)
                                        .foregroundStyle(FrontierPalette.gold)
                                }
                                .buttonStyle(.plain)
                                .disabled(currentChapter == 0)
                                .opacity(currentChapter == 0 ? 0.4 : 1)
                            }

                            Spacer()

                            Button {
                                if isTyping {
                                    showCompleteText()
                                } else if currentChapter < chapters.count - 1 {
                                    currentChapter += 1
                                } else {
                                    onClose()
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Text(
                                        isTyping ? "AVANTI" :
                                            currentChapter == chapters.count - 1 ? "ENTRA NEL CAMPO" : "PROSEGUI"
                                    )
                                    Image(systemName: !isTyping && currentChapter == chapters.count - 1
                                        ? "checkmark" : "arrow.right")
                                }
                                .font(.system(size: 11, weight: .bold, design: .serif))
                                .tracking(0.6)
                                .foregroundStyle(FrontierPalette.ink)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 12)
                                .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: 560)
                    .background(.black.opacity(0.78), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(FrontierPalette.gold.opacity(0.62)))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 22)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            AudioManager.shared.beginGameplay(settings: settings)
        }
        .onDisappear {
            AudioManager.shared.endNativeStory(settings: settings)
        }
        .task(id: currentChapter) {
            await animateText()
        }
    }

    @MainActor
    private func animateText() async {
        displayedText = ""
        isTyping = true

        for character in chapters[currentChapter].text {
            guard !Task.isCancelled, isTyping else { return }
            displayedText.append(character)
            do {
                try await Task.sleep(for: .milliseconds(60))
            } catch {
                return
            }
        }

        guard !Task.isCancelled else { return }
        isTyping = false
    }

    private func showCompleteText() {
        displayedText = chapters[currentChapter].text
        isTyping = false
    }
}
