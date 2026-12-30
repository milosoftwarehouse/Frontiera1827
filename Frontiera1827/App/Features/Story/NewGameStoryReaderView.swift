import SwiftUI

/// Accompagna l’avvio della partita con il racconto illustrato.
struct NewGameStoryReaderView: View {
    let character: PlayerCharacter
    let onClose: () -> Void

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
                title: "L’ATTO DI PROPRIETÀ", imageIndex: 1,
                text: """
                    La mattina della partenza, il padre di \(name) stende sul tavolo un foglio consumato agli angoli. Per tenerlo aperto deve posarci sopra entrambe le mani.

                    «Oltre Redstone County c’è una radura. Da una parte il bosco, dall’altra un torrente. È tua.»

                    In fondo all’atto, accanto al nome di suo padre, \(name) legge il proprio.

                    «E che cosa dovrei farne?»

                    Il padre lascia che il foglio si richiuda. «Questo speravo me lo dicessi tu.»
                    """),
            StoryChapter(
                title: "UN VECCHIO AMICO", imageIndex: 2,
                text: """
                    Al primo cigolio della porta della stalla, il cavallo allunga il muso sopra il battente. \(name) gli offre il palmo aperto. Il fiato caldo solletica le dita.

                    Da \(child), \(name) doveva salire su uno sgabello per intrecciare fili d’erba in quella criniera. Il cavallo aspettava paziente, anche quando le trecce venivano storte.

                    Lo sgabello è ancora lì, in un angolo. Oggi basta allungare una mano.
                    """),
            StoryChapter(
                title: "COSA PORTARE CON SÉ", imageIndex: 3,
                text: """
                    \(name) avvolge l’atto in un pezzo di tela e lo infila nella bisaccia. Nello zaino trovano posto due scatole di munizioni. Al cinturone, la fondina con la pistola, il coltello e l’otre.

                    Sul tavolo rimane un cavallino di legno.

                    \(name) stringe le cinghie, solleva la bisaccia per sentirne il peso e la posa di nuovo. Scioglie la prima fibbia e infila il cavallino accanto all’atto.
                    """),
            StoryChapter(
                title: "SULLA SOGLIA", imageIndex: 4,
                text: """
                    «Hai preso tutto?»

                    \(name) annuisce. Suo padre raddrizza una punta del colletto, poi l’altra, proprio come faceva un tempo. Quando ha finito, tiene ancora le mani sulle spalle di \(name).

                    «Scrivimi quando arrivi.»

                    Si abbracciano. Fuori, il cavallo raspa la terra con uno zoccolo. Dalla sella, prima di imboccare la strada, \(name) si volta. Il padre è ancora sulla soglia, con una mano alzata.
                    """),
            StoryChapter(
                title: "OLTRE REDSTONE COUNTY", imageIndex: 5,
                text: """
                    Le case si fanno rade. Per un tratto la strada corre fra due steccati, poi finisce anche l’ultimo recinto e resta una pista nell’erba.

                    Al passo del cavallo, \(name) comincia a comporre a mente la lettera per suo padre.

                    «La terra è buona e la casa…»

                    Scoppia a ridere. Ancora deve vedere il terreno e già ci ha costruito sopra una casa.
                    """)
        ]
    }

    var body: some View {
        let pages = chapters
        NarrativeReader(sequence: "IL LASCITO", chapters: pages.map {
            NarrativeChapter(title: $0.title, text: $0.text)
        }, onClose: onClose) { index in
            Image("Prologue\(isFemaleCharacter ? "Female" : "Male")\(pages[index].imageIndex)")
                .resizable()
                .scaledToFit()
        }
    }
}

struct NarrativeChapter {
    let title: String
    let text: String
}

/// Lettore comune per le sequenze illustrate della partita.
struct NarrativeReader<Artwork: View>: View {
    let sequence: String
    let chapters: [NarrativeChapter]
    let onClose: () -> Void
    @ViewBuilder let artwork: (Int) -> Artwork

    @Environment(GameSettings.self) private var settings
    @State private var showVoiceUpgradeAlert = false
    @State private var pendingNarrationText = ""
    @State private var currentChapter = 0
    @State private var displayedText = ""
    @State private var isTyping = true
    @StateObject private var narration = StoryNarrationManager.shared

    private let gold = FrontierPalette.gold
    private let darkWood = FrontierPalette.ink

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width > geometry.size.height
            VStack(spacing: 0) {
                header.padding(.vertical, 4)
                if wide {
                    HStack(spacing: 0) {
                        artwork(currentChapter).frame(width: geometry.size.width * 0.39)
                        storyPanel
                    }
                } else {
                    artwork(currentChapter)
                        .frame(maxWidth: .infinity)
                        .frame(height: geometry.size.height * 0.39)
                    storyPanel.frame(maxWidth: 620)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background(FrontierPalette.pine.ignoresSafeArea())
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
            .accessibilityLabel("Salta questa sequenza")

            Spacer()

            VStack(spacing: 5) {
                Text("FRONTIERA 1827")
                    .font(.system(size: 18, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundStyle(gold)
                Text("\(sequence)")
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
        VStack(spacing: 7) {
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
                .frame(maxHeight: .infinity)
                .onChange(of: displayedText) {
                    proxy.scrollTo("storyText", anchor: isTyping ? .bottom : .top)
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
                    if isTyping { showCompleteText() } else if currentChapter > 0 { isTyping = true; currentChapter -= 1 }
                } label: {
                    Text(isTyping ? "MOSTRA TUTTO" : "INDIETRO")
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .tracking(1)
                        .foregroundStyle(gold)
                }
                .buttonStyle(.plain)

                .disabled(!isTyping && currentChapter == 0)

                Spacer()

                Button(action: advanceStory) {
                    HStack(spacing: 8) {
                        Text(
                            isTyping
                                ? "AVANTI"
                                : currentChapter == chapters.count - 1
                                    ? "CONTINUA" : "PROSEGUI")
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
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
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
            isTyping = true
            currentChapter += 1
        } else {
            closeReader()
        }
    }

    private func closeReader() {
        onClose()
    }
}

struct RanchSurveyStoryView: View {
    let characterName: String
    let isFemaleCharacter: Bool
    let onClose: () -> Void

    private var chapters: [NarrativeChapter] {
        [
            NarrativeChapter(
                title: "Seguire l’acqua",
                text: """
                Scendendo da cavallo, \(characterName) percorre la radura senza fretta. Segue il torrente e osserva dove la corrente rallenta, dove la riva cede e dove il terreno resta asciutto.

                L’acqua sarà indispensabile, ma costruire troppo vicino al greto sarebbe un rischio. Dopo una curva, il terreno sale dolcemente verso il margine del bosco. Da lì il torrente si vede ancora, senza sentirlo invadere il campo.
                """
            ),
            NarrativeChapter(
                title: "Misurare la radura",
                text: """
                \(characterName) attraversa il prato contando i passi. Il cavallo resta poco distante, libero di brucare. Una striscia d’erba più alta indica dove la terra trattiene l’umidità; le impronte, invece, restano asciutte sul rialzo.

                Per la casa servirà un punto stabile, riparato dagli alberi e non troppo lontano dall’acqua. La stalla dovrà lasciare spazio al pascolo. Più in là ci sarà posto per un recinto e, un giorno, per un deposito.
                """
            ),
            NarrativeChapter(
                title: "Immaginare il ranch",
                text: """
                Dall’altura, \(characterName) guarda la radura e prova a metterla in ordine. Una casa sul terreno alto. Una stalla rivolta al prato. Un passaggio libero fra le due, così cavallo e persone potranno muoversi senza intralci.

                Per segnare il primo punto, pianta un rametto nel terreno e si allontana di qualche passo. Per un momento riesce quasi a vedere travi, recinti e un tetto vero. Poi ripiega l’atto e lo rimette nella bisaccia.

                Il progetto dovrà aspettare. Prima c’è un campo da montare e una notte da passare.
                """
            )
        ]
    }

    var body: some View {
        NarrativeReader(sequence: "IL SOPRALLUOGO", chapters: chapters, onClose: onClose) { index in
            Image(index == 0 ? "RanchSurvey\(isFemaleCharacter ? "Female" : "Male")" : "RanchSurvey\(isFemaleCharacter ? "Female" : "Male")\(index + 1)")
                .resizable()
                .scaledToFit()
        }
    }
}

struct RaduraArrivalStoryView: View {
    let characterName: String
    let isFemaleCharacter: Bool
    let onClose: () -> Void

    private var artworkName: String {
        "Prologue\(isFemaleCharacter ? "Female" : "Male")6"
    }

    private var storyText: String {
        """
        Il cavallo rallenta. Fra due pini, quasi nascosto dalle felci, spunta un palo di confine.

        \(characterName) apre l’atto sulle ginocchia e segue col dito la riga che ormai conosce a memoria. «Dal palo di confine fra i pini fino alla riva del torrente.»

        Oltre gli alberi si apre una radura. Per un momento si sente soltanto il cavallo che strappa l’erba. Poi, dal fondo del prato, arriva il rumore dell’acqua.

        «È qui», mormora \(characterName). Il cavallo continua a brucare.
        """
    }

    var body: some View {
        NarrativeReader(sequence: "L’ARRIVO", chapters: [NarrativeChapter(title: "La radura del bosco", text: storyText)], onClose: onClose) { index in
            Image(artworkName)
                .resizable()
                .scaledToFit()
        }
    }
}
