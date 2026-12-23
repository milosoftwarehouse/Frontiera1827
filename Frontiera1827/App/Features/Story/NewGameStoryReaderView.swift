import SwiftUI

/// Accompagna l’avvio della partita con il racconto illustrato.
struct NewGameStoryReaderView: View {
    let onClose: () -> Void

    @Environment(GameSettings.self) private var settings
    @State private var showVoiceUpgradeAlert = false
    @State private var pendingNarrationText = ""
    @State private var currentChapter = 0
    @State private var displayedText = ""
    @State private var isTyping = true
    @State private var typingTask: Task<Void, Never>?
    @StateObject private var narration = StoryNarrationManager.shared

    private let gold = Color(red: 0.88, green: 0.73, blue: 0.48)
    private let darkWood = Color(red: 0.10, green: 0.075, blue: 0.045)

    private struct StoryChapter {
        let title: String
        let image: String
        let text: String
    }

    private let chapters = [
        StoryChapter(
            title: "UN PIANO DISPERATO", image: "NewGameStory1",
            text: """
                La Frontiera non prometteva una vita facile. Per te, in quel momento, prometteva soltanto un'occasione: un colpo rapido alla bottega di un mercante, abbastanza denaro per lasciarti alle spalle i debiti e ricominciare.

                Da giorni osservavi il piccolo avamposto. Conoscevi gli orari, gli ingressi e il momento in cui la strada restava deserta. Ti ripetevi che sarebbe stato semplice.
                """),
        StoryChapter(
            title: "UN COMPLICE NELL'OMBRA", image: "NewGameStory2",
            text: """
                Non avresti agito da solo. Un conoscente incontrato dietro le stalle ti aveva passato una mappa disegnata in fretta e promesso di tenere d'occhio la strada.

                Le sue mani tremavano mentre parlava. Disse che nessuno si sarebbe fatto male e che, prima dell'alba, sareste stati lontani. Volevi credergli: non avevi più molto da perdere.
                """),
        StoryChapter(
            title: "VERSO LA BOTTEGA", image: "NewGameStory3",
            text: """
                Prima dell'alba ti avvicinasti all'avamposto attraversando l'erba alta. Le finestre erano ancora buie e il vento copriva i tuoi passi.

                Ti fermasti al margine della strada. Per un istante pensasti di tornare indietro. Poi ricordasti i debiti, le promesse non mantenute e la strada senza ritorno che avevi davanti.
                """),
        StoryChapter(
            title: "IL COLPO", image: "NewGameStory4",
            text: """
                Entrasti nella bottega con il volto nascosto e la voce bassa. Chiedesti il denaro senza alzare l'arma. Il mercante rimase immobile, fissandoti come se cercasse ancora una via per calmare la situazione.

                Il cassetto era chiuso. Mentre cercavi di aprirlo, sentisti un passo dietro la porta sul retro. Il piano non era più sotto il tuo controllo.
                """),
        StoryChapter(
            title: "IL PIANO CROLLA", image: "NewGameStory5",
            text: """
                Il mercante chiamò aiuto. Una sedia cadde, una pistola scivolò sul pavimento e fuori qualcuno gridò il tuo nome.

                Non prendesti il denaro. Lasciasti cadere la borsa e scattasti verso l'uscita, con le mani vuote e il cuore in gola. Il colpo era fallito; restava soltanto la fuga.
                """),
        StoryChapter(
            title: "LA CORSA", image: "NewGameStory6",
            text: """
                Corresti oltre le ultime case, attraversando il sentiero fangoso che portava al bosco. Dietro di te, le voci si confusero con il rumore degli zoccoli.

                Ogni ramo ti graffiava il viso, ogni respiro bruciava. Non sapevi se ti stessero ancora seguendo, ma continuasti a correre finché gli alberi non inghiottirono la strada.
                """),
        StoryChapter(
            title: "UOMINI SUL SENTIERO", image: "NewGameStory7",
            text: """
                Le lanterne apparvero tra i tronchi. I tuoi inseguitori erano entrati nel bosco e chiamavano a gran voce, avanzando lungo il sentiero.

                Ti appiattisti dietro un tronco caduto, trattenendo il respiro mentre i cavalli passavano a pochi passi. Quando le luci si allontanarono, capisti che non potevi tornare indietro.
                """),
        StoryChapter(
            title: "SENZA UNA VIA", image: "NewGameStory8",
            text: """
                Il silenzio tornò poco alla volta. Avevi perso la direzione e la notte diventava sempre più fredda. Un taglio al fianco rendeva ogni passo più difficile, ma non osavi fermarti.

                Seguisti il suono dell'acqua tra le rocce. Il torrente ti guidò lontano dal sentiero, dove nessuno avrebbe potuto distinguere le tue tracce.
                """),
        StoryChapter(
            title: "LA LUCE DELL'ALBA", image: "NewGameStory9",
            text: """
                Al primo chiarore raggiungesti una radura. Oltre i rami, una sottile colonna di fumo saliva verso il cielo. Non sapevi chi avesse acceso quel fuoco né se saresti stato accolto.

                Avevi freddo, fame e nessun posto dove andare. Ti avvicinasti comunque, seguendo il corso d'acqua e le impronte che conducevano al riparo.
                """),
        StoryChapter(
            title: "UN RIPARO PROVVISORIO", image: "NewGameStory10",
            text: """
                Trovasti un piccolo accampamento nascosto presso il torrente: un fuoco basso, una tela tesa fra i rami e abbastanza distanza dagli uomini che ti cercavano.

                Non era una casa e non era una promessa di salvezza. Era soltanto un luogo dove riprendere fiato. Ti lasciasti cadere vicino al fuoco, ferito, stanco e senza un piano.

                È qui che comincia la tua storia.
                """)
    ]

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea()

                Image(chapters[currentChapter].image)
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

                VStack {
                    header
                        .padding(.top, 12)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                storyPanel
                    .frame(maxWidth: 560)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .ignoresSafeArea()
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
            typingTask?.cancel()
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
                    .frame(width: 42, height: 42)
                    .background(darkWood.opacity(0.9))
                    .clipShape(Circle())
                    .overlay { Circle().stroke(gold.opacity(0.7), lineWidth: 1) }
            }
            .buttonStyle(.plain)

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

            Text("\\(currentChapter + 1)/\\(chapters.count)")
                .font(.system(size: 12, weight: .bold, design: .serif))
                .foregroundStyle(gold)
                .frame(width: 42, height: 42)
                .background(darkWood.opacity(0.9))
                .clipShape(Circle())
                .overlay { Circle().stroke(gold.opacity(0.7), lineWidth: 1) }
        }
        .padding(.horizontal, 20)
    }

    private var storyPanel: some View {
        VStack(spacing: 13) {
            Text("CAPITOLO \\(currentChapter + 1)")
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
                                    ? "INIZIA LA TUA AVVENTURA DI FRONTIERA 1827" : "PROSEGUI")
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
        typingTask?.cancel()
        displayedText = ""
        isTyping = true
        let text = chapters[currentChapter].text

        for character in text {
            if Task.isCancelled { return }
            displayedText.append(character)
            do {
                try await Task.sleep(for: .milliseconds(60))
            } catch {
                return
            }
        }

        isTyping = false
    }

    private func showCompleteText() {
        typingTask?.cancel()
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
        typingTask?.cancel()
        onClose()
    }
}
