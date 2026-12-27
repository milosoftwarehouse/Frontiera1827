import SwiftUI

/// Accompagna l’avvio della partita con il racconto illustrato.
struct NewGameStoryReaderView: View {
    let character: PlayerCharacter
    let onClose: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var showVoiceUpgradeAlert = false
    @State private var pendingNarrationText = ""
    @State private var currentChapter = 0
    @State private var displayedText = ""
    @State private var isTyping = true
    @StateObject private var narration = StoryNarrationManager.shared

    private let gold = FrontierPalette.gold
    private let darkWood = FrontierPalette.ink

    private struct StoryChapter {
        let title: String
        let imageIndex: Int
        let text: String
    }

    private var isFemaleCharacter: Bool {
        character.gender.localizedCaseInsensitiveContains("female")
            || character.gender.localizedCaseInsensitiveContains("donna")
    }

    private var chapters: [StoryChapter] {
        let name = character.firstName
        let child = isFemaleCharacter ? "bambina" : "bambino"
        return [
            StoryChapter(
                title: "L’ATTO DI SUO PADRE", imageIndex: 1,
                text: """
                    La mattina in cui decise di partire, suo padre non mise in mano a \(name) denaro né promesse. consegnò a \(name) un atto di proprietà, piegato con cura e consumato agli angoli.

                    «Questo terreno è tuo», disse. «È lontano, oltre Redstone County. C’è una radura ai margini del bosco. Non so cosa ne farai, ma almeno avrai un posto da cui cominciare.»

                    Il nome di \(name) era scritto accanto a quello di suo padre. Per la prima volta, la Frontiera non sembrò soltanto una linea sulla carta.
                    """),
            StoryChapter(
                title: "IL COMPAGNO DI UNA VITA", imageIndex: 2,
                text: """
                    Il cavallo attendeva nella stalla. Era lo stesso che \(name) aveva conosciuto da \(child): allora arrivava appena alla sua spalla e lasciava che intrecciasse fili d’erba nella criniera.

                    Erano cresciuti insieme. Il cavallo aveva accompagnato \(name) attraverso inverni, lavori e lunghe strade di campagna. Non servivano parole per sapere che sarebbe partito con \(name).

                    Una mano sul collo, un respiro caldo nel palmo. La strada avrebbe cambiato tutto il resto, ma quel legame sarebbe rimasto.
                    """),
            StoryChapter(
                title: "UNA CASA DA LASCIARE", imageIndex: 3,
                text: """
                    \(name) ripose l’atto nella bisaccia, avvolto in tela perché la pioggia non cancellasse il sigillo. Accanto mise poche cose utili e un piccolo ricordo di casa.

                    Non partiva per fuggire da qualcuno. Partiva perché la vita conosciuta non bastava più, e perché quel pezzo di terra offriva a \(name) la possibilità di costruire qualcosa con le proprie mani.

                    Ogni oggetto scelto rendeva la decisione più concreta. Ogni cosa lasciata sul tavolo somigliava a un saluto.
                    """),
            StoryChapter(
                title: "IL SALUTO", imageIndex: 4,
                text: """
                    Suo padre accompagnò \(name) alla porta. Non chiese a \(name) di restare. Sapeva che trattenere \(name) avrebbe trasformato l’affetto in una catena.

                    Si abbracciarono a lungo, senza cercare frasi abbastanza grandi da contenere quello che provavano. Poi il padre sistemò il colletto di \(name), come faceva quando era \(child).

                    Il cavallo scalpitò piano fuori casa. \(name) montò in sella e guardò un’ultima volta la finestra. Suo padre era ancora sulla soglia.
                    """),
            StoryChapter(
                title: "VERSO UNA TERRA NUOVA", imageIndex: 5,
                text: """
                    La strada si aprì tra campi, boschi e colline. \(name) teneva l’atto al sicuro sotto il cappotto; il cavallo riconosceva il passo della sella e avanzava senza esitazione.

                    Non sapeva ancora che cosa avrebbe trovato alla fine del percorso. Sapeva soltanto che la radura indicata da suo padre esisteva da qualche parte oltre quelle distese.

                    Dietro di lui restava casa. Davanti, la Frontiera. Il vecchio compagno di viaggio era al suo fianco, come lo era stato per tutta la vita.
                    """)
        ].map { chapter in
            StoryChapter(
                title: chapter.title,
                imageIndex: chapter.imageIndex,
                text: chapter.text
            )
        }
    }

    private var currentArtworkName: String {
        "Prologue\(isFemaleCharacter ? "Female" : "Male")\(chapters[currentChapter].imageIndex)"
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea()

                Image(currentArtworkName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.black.opacity(0.18), .clear, .black.opacity(0.12), .black.opacity(0.30)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 10) {
                    header
                        .padding(.vertical, GameLayout.gap)
                        .background(.black.opacity(0.65))
                    Spacer(minLength: 0)
                    storyPanel
                        .frame(maxWidth: 560)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .preferredColorScheme(.dark)
        .alert("MIGLIORA LA VOCE NARRANTE", isPresented: $showVoiceUpgradeAlert) {
            Button("ASCOLTA COMUNQUE") { narration.speak(pendingNarrationText) }
            Button("HO CAPITO", role: .cancel) {}
        } message: {
            Text(
                "Per una narrazione più naturale, puoi installare una voce italiana di qualità superiore. Apri Impostazioni > Accessibilità > Contenuto letto ad alta voce > Voci > Italiano e verifica se è disponibile una voce Enhanced o Premium. Dopo averla scaricata, torna qui: FRONTIERA 1827 la selezionerà automaticamente. Puoi anche continuare subito con la voce attualmente disponibile."
            )
        }
        .onAppear {
            AudioManager.shared.beginGameplay(settings: settings)
        }
        .onDisappear {
            narration.stop()
            AudioManager.shared.endNativeStory(settings: settings)
        }
        .onChange(of: settings.musicEnabled) {
            AudioManager.shared.updateNativeStoryAudio(settings: settings)
        }
        .onChange(of: settings.musicVolume) {
            AudioManager.shared.updateNativeStoryAudio(settings: settings)
        }
        .onChange(of: settings.soundEffectsEnabled) {
            AudioManager.shared.updateTypewriter(settings: settings)
        }
        .onChange(of: settings.soundEffectsVolume) {
            AudioManager.shared.updateTypewriter(settings: settings)
        }
        .task(id: currentChapter) {
            narration.stop()
            await animateText()
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            Button(action: closeReader) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(gold)
                    .frame(width: 44, height: 44)
                    .background(darkWood.opacity(0.9))
                    .clipShape(Circle())
                    .overlay { Circle().stroke(gold.opacity(0.7), lineWidth: 1) }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Chiudi la storia e vai al campo")

            Spacer()

            VStack(spacing: 5) {
                Text("FRONTIERA 1827")
                    .font(.system(size: 18, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundStyle(gold)
                Text("UNA NUOVA STORIA")
                    .font(.system(size: 9, weight: .bold, design: .serif))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Spacer()

            Text("\(currentChapter + 1)/\(chapters.count)")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundStyle(gold)
                .frame(width: 44, height: 44)
                .background(darkWood.opacity(0.9))
                .clipShape(Circle())
                .overlay { Circle().stroke(gold.opacity(0.7), lineWidth: 1) }
        }
        .padding(.horizontal, 20)
    }

    private var storyPanel: some View {
        VStack(spacing: 13) {
            Text("CAPITOLO \(currentChapter + 1)")
                .font(.system(size: 10, weight: .bold, design: .serif))
                .tracking(2)
                .foregroundStyle(gold.opacity(0.8))

            Text(chapters[currentChapter].title)
                .font(.system(size: 19, weight: .bold, design: .serif))
                .tracking(0.8)
                .foregroundStyle(gold)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle()
                .fill(gold.opacity(0.6))
                .frame(width: 65, height: 1)

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    Text(displayedText)
                        .font(.system(size: 15, design: .serif))
                        .foregroundStyle(.white.opacity(0.98))
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .id("storyText")
                        .padding(.bottom, 12)
                }
                .frame(maxHeight: 250)
                .onChange(of: displayedText) {
                    withAnimation(.linear(duration: 0.08)) {
                        proxy.scrollTo("storyText", anchor: .bottom)
                    }
                }
            }

            HStack(spacing: 22) {
                Button {
                    handleNarrationButton()
                } label: {
                    Label(
                        narration.isPaused ? "RIPRENDI" : narration.isSpeaking ? "PAUSA" : "ASCOLTA",
                        systemImage: narration.isPaused || !narration.isSpeaking ? "play.fill" : "pause.fill"
                    )
                    .font(.system(size: 11, weight: .bold, design: .serif))
                    .tracking(1)
                    .foregroundStyle(gold)
                }
                .buttonStyle(.plain)

                if narration.isSpeaking || narration.isPaused {
                    Button {
                        narration.stop()
                    } label: {
                        Label("FERMA", systemImage: "stop.fill")
                            .font(.system(size: 11, weight: .bold, design: .serif))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.2))
                    Capsule().fill(gold)
                        .frame(width: proxy.size.width * CGFloat(currentChapter + 1) / CGFloat(chapters.count))
                }
            }
            .frame(height: 3)

            HStack {
                Button {
                    if isTyping { showCompleteText() } else if currentChapter > 0 { currentChapter -= 1 }
                } label: {
                    Text(isTyping ? "MOSTRA TUTTO" : "INDIETRO")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(1)
                        .foregroundStyle(gold)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: advanceStory) {
                    HStack(spacing: 8) {
                        Text(
                            isTyping
                                ? "AVANTI"
                                : currentChapter == chapters.count - 1
                                    ? "VAI AL VIAGGIO" : "PROSEGUI")
                        Image(
                            systemName: currentChapter == chapters.count - 1 && !isTyping ? "checkmark" : "arrow.right")
                    }
                    .font(.system(size: 12, weight: .bold, design: .serif))
                    .tracking(1)
                    .foregroundStyle(darkWood)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(gold)
                    .clipShape(RoundedRectangle(cornerRadius: 3))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 20)
        .background {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(.ultraThinMaterial.opacity(0.58))
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.black.opacity(0.10), Color.black.opacity(0.22)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.30), gold.opacity(0.55), Color.white.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
                .shadow(color: .black.opacity(0.28), radius: 24, x: 0, y: 12)
        }
        .padding(.horizontal, 16)
    }

    private func handleNarrationButton() {
        if narration.isPaused || narration.isSpeaking {
            narration.toggle(text: chapters[currentChapter].text)
            return
        }

        pendingNarrationText = chapters[currentChapter].text
        if narration.needsVoiceUpgrade() {
            showVoiceUpgradeAlert = true
        } else {
            narration.speak(pendingNarrationText)
        }
    }

    @MainActor
    private func animateText() async {
        displayedText = ""
        isTyping = true
        let text = chapters[currentChapter].text

        for character in text {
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

    private func advanceStory() {
        if isTyping {
            showCompleteText()
        } else if currentChapter < chapters.count - 1 {
            currentChapter += 1
        } else {
            closeReader()
        }
    }

    private func closeReader() {
        onClose()
    }
}

struct RaduraArrivalStoryView: View {
    let characterName: String
    let isFemaleCharacter: Bool
    let onClose: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var displayedText = ""
    @State private var isTyping = true

    private var artworkName: String {
        "Prologue\(isFemaleCharacter ? "Female" : "Male")6"
    }

    private var storyText: String {
        """
        Il cavallo rallenta dove il sentiero si allarga. Davanti a \(characterName), tra i tronchi, si apre la radura descritta nell’atto.

        Il sigillo di suo padre è ancora intatto. Le pieghe della carta indicano quel terreno senza lasciare dubbi: questa è la proprietà che suo padre ha affidato a \(characterName), il posto da cui la sua nuova vita può cominciare.

        Non c’è una casa ad accogliere \(characterName). Ci sono erba alta, alberi, terra da conoscere e spazio per immaginare ciò che verrà. Il cavallo posa gli zoccoli sul prato e resta vicino al suo compagno di sempre.

        \(characterName) ripone l’atto. La radura nel bosco è finalmente lì, davanti ai suoi occhi. Da qui comincia Frontiera 1827.
        """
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
                    colors: [.black.opacity(0.18), .clear, .black.opacity(0.78)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    Text("FRONTIERA 1827")
                        .font(.system(size: 16, weight: .bold, design: .serif))
                        .tracking(3)
                        .foregroundStyle(FrontierPalette.gold)
                        .padding(.top, 24)
                    Spacer()
                    VStack(spacing: 14) {
                        Text("LA RADURA INDICATA DA SUO PADRE")
                            .font(.system(size: 19, weight: .bold, design: .serif))
                            .tracking(0.6)
                            .foregroundStyle(FrontierPalette.gold)
                            .multilineTextAlignment(.center)
                        ScrollView(showsIndicators: false) {
                            Text(displayedText)
                                .font(.system(size: 15, design: .serif))
                                .foregroundStyle(.white)
                                .lineSpacing(6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 230)
                        HStack {
                            if isTyping {
                                Button(action: showCompleteText) {
                                    Text("MOSTRA TUTTO")
                                        .font(.system(size: 11, weight: .bold, design: .serif))
                                        .tracking(1)
                                        .foregroundStyle(FrontierPalette.gold)
                                }
                                .buttonStyle(.plain)
                            }
                            Spacer()
                            Button {
                                if isTyping {
                                    showCompleteText()
                                } else {
                                    onClose()
                                }
                            } label: {
                                Text(isTyping ? "AVANTI" : "ENTRA NELLA RADURA")
                                    .font(.system(size: 12, weight: .bold, design: .serif))
                                    .tracking(1)
                                    .foregroundStyle(FrontierPalette.ink)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 12)
                                    .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: 560)
                    .background(.black.opacity(0.76), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(FrontierPalette.gold.opacity(0.62)))
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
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
        .task {
            await animateText()
        }
    }

    @MainActor
    private func animateText() async {
        displayedText = ""
        isTyping = true

        for character in storyText {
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
        displayedText = storyText
        isTyping = false
    }
}
