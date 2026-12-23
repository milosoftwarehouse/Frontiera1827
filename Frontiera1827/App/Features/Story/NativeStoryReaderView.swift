import SwiftUI

/// Coordina testo progressivo, illustrazioni e narrazione della storia selezionata.
struct NativeStoryReaderView: View {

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

    private let chapters: [StoryChapter] = [

        StoryChapter(

            title: "DOVE L'ERBA INCONTRA IL CIELO",

            image: "NativeStory1Art1",

            text: """

                Prima che le strade attraversassero la prateria, prima che i confini fossero tracciati sulle mappe, esisteva una terra immensa, attraversata dal vento e dalle stagioni.

                A oriente, le foreste si diradavano lentamente. A occidente, le montagne si alzavano contro il cielo. Fra questi due mondi si estendevano le Grandi Pianure: un oceano d'erba che cambiava colore con il passare dei mesi.

                In primavera, la terra si copriva di germogli e fiori. In estate, il sole sembrava non abbandonare mai l'orizzonte. L'autunno portava erba dorata e cieli limpidi. L'inverno, invece, poteva trasformare la prateria in una distesa gelida.

                Questa non era una terra vuota.

                Era una terra abitata, conosciuta e attraversata da generazioni di popoli. Ogni fiume aveva un nome. Ogni collina poteva custodire un ricordo. Le piste collegavano luoghi di caccia, villaggi, accampamenti e territori di scambio.

                Le nazioni delle Grandi Pianure non erano tutte uguali. Alcune vivevano seguendo le grandi mandrie di bisonti; altre coltivavano la terra lungo i fiumi, costruivano villaggi e partecipavano a reti commerciali estese per centinaia di miglia.

                Per comprendere questo mondo bisogna ascoltare le diverse storie che si incontravano sotto lo stesso cielo.

                """

        ),

        StoryChapter(

            title: "UN MONDO DI MOLTE NAZIONI",

            image: "NativeStory1Art2",

            text: """

                Molto prima che il cavallo diventasse il simbolo più riconoscibile delle praterie, le rive dei grandi fiumi erano già sede di comunità organizzate, agricole e commerciali.

                Lungo il Missouri vivevano popoli come Mandan, Hidatsa e Arikara. I loro villaggi comprendevano abitazioni di terra, spazi comuni, aree coltivate e luoghi destinati agli scambi.

                Mais, fagioli e zucche erano importanti risorse alimentari. La caccia, la pesca e la raccolta completavano un'economia legata ai ritmi del territorio.

                Più a sud e a est vivevano Pawnee, Wichita e altre nazioni che avevano sviluppato proprie forme di agricoltura, organizzazione sociale e vita comunitaria.

                Questi villaggi non erano semplici soste lungo il cammino. Erano centri di vita, memoria e relazioni.

                Le persone coltivavano, costruivano, commerciavano e tramandavano conoscenze. Le reti di scambio collegavano comunità lontane: oggetti, materiali, alimenti e informazioni viaggiavano attraverso la prateria molto prima dell'arrivo dei mercanti europei.

                Non esisteva un solo modo di appartenere alle Grandi Pianure.

                """

        ),

        StoryChapter(

            title: "L'ARRIVO DEL CAVALLO",

            image: "NativeStory1Art3",

            text: """

                Il cavallo era stato introdotto dagli Spagnoli nei territori del Sud-Ovest nel XVI secolo. Da lì, attraverso scambi, spostamenti e razzie, si diffuse progressivamente fra le popolazioni indigene.

                Non fu un cambiamento improvviso e uguale per tutti. Ogni nazione adottò il cavallo secondo le proprie necessità, possibilità e tradizioni.

                Per alcune comunità significò poter percorrere distanze maggiori, trasportare più facilmente le proprie cose e seguire le mandrie con una mobilità prima difficile da raggiungere.

                Per altre, invece, la vita nei villaggi agricoli continuò a mantenere un ruolo centrale.

                Il cavallo modificò anche i rapporti di forza. La capacità di spostare rapidamente persone e risorse poteva influenzare il commercio, la caccia, la diplomazia e la guerra.

                Le Grandi Pianure non stavano diventando un mondo nuovo: erano le nazioni che le abitavano a trasformarsi, adattandosi a nuove possibilità e a nuove sfide.

                """

        ),

        StoryChapter(

            title: "IL POPOLO DELLE GRANDI PIANURE",

            image: "NativeStory1Art4",

            text: """

                Fra le nazioni che avrebbero acquisito una presenza importante nelle pianure settentrionali vi erano i Lakota.

                I Lakota appartenevano al più ampio insieme dei popoli Dakota e Nakota, legati da una storia linguistica e culturale comune, ma distinti per comunità, territori e percorsi storici.

                Le comunità Lakota si spostarono progressivamente verso ovest, dalle regioni boscose e dalle praterie del Minnesota verso il Missouri e le pianure più occidentali.

                L'incontro con il cavallo contribuì a trasformare profondamente la loro vita.

                La mobilità consentiva di raggiungere nuovi territori di caccia, mantenere contatti più ampi e trasportare accampamenti e provviste.

                Ma il loro mondo non era fatto soltanto di caccia e cavalli. Era fatto di famiglie, parentela, responsabilità condivise, alleanze, conoscenze del territorio e rapporti spirituali con il mondo naturale.

                La comunità era il centro della vita sociale.

                """

        ),

        StoryChapter(

            title: "LA VITA INTORNO AL CAMPO",

            image: "NativeStory1Art5",

            text: """

                Un accampamento non era un insieme casuale di tende.

                Era uno spazio organizzato, nel quale le famiglie occupavano posti riconosciuti e le relazioni fra le persone contribuivano a definire la vita quotidiana.

                Il tipi, costruito con pali e coperture di pelle, era adatto a una vita mobile: poteva essere smontato, trasportato e ricostruito.

                Le donne avevano un ruolo fondamentale nella gestione dell'abitazione, nella lavorazione delle pelli, nella preparazione dei materiali e nell'organizzazione della vita domestica.

                Gli uomini partecipavano alla caccia, alla difesa e alle attività diplomatiche e politiche, secondo responsabilità che variavano fra le comunità.

                I bambini crescevano osservando e apprendendo. Gli anziani custodivano conoscenze, racconti e memorie.

                Le tradizioni venivano trasmesse attraverso la parola, l'esperienza, la famiglia e la comunità.

                Non era un mondo immobile. Era una società complessa, capace di cambiare senza perdere il legame con la propria identità.

                """

        ),

        StoryChapter(

            title: "I CHEYENNE, UN POPOLO IN CAMMINO",

            image: "NativeStory1Art6",

            text: """

                A nord e a est delle terre meridionali, un'altra nazione stava attraversando una profonda trasformazione: i Cheyenne.

                Il loro nome nella propria lingua è Tsétsêhéstâhese, spesso tradotto come «il popolo».

                Le loro origini storiche sono legate alle regioni dei Grandi Laghi e all'area dell'alto Mississippi. In epoche precedenti, diverse comunità Cheyenne avevano praticato l'agricoltura e vissuto in insediamenti relativamente stabili.

                Nel corso del tempo si spostarono verso ovest, attraversando territori diversi e adattandosi a nuove condizioni ambientali.

                Il cavallo contribuì a rendere possibile una nuova organizzazione della vita. La caccia al bisonte assunse un'importanza crescente e i rapporti con le altre nazioni delle pianure divennero sempre più determinanti.

                I Cheyenne non erano un popolo isolato. Intrattenevano rapporti di alleanza, commercio e conflitto con numerose comunità vicine.

                """

        ),

        StoryChapter(

            title: "LE ALLEANZE E LA DIPLOMAZIA",

            image: "NativeStory1Art7",

            text: """

                La storia delle Grandi Pianure non può essere raccontata soltanto attraverso le guerre.

                Le nazioni stringevano alleanze, negoziavano accordi, stabilivano rapporti commerciali e cercavano di proteggere i propri territori.

                Nel corso del XIX secolo i Cheyenne svilupparono importanti rapporti con gli Arapaho e con gruppi Lakota. Queste relazioni contribuirono a definire gli equilibri politici e militari delle pianure centrali.

                Le alleanze, tuttavia, non cancellavano le differenze. Ogni nazione conservava la propria identità, i propri interessi e le proprie autorità.

                Nel 1825, rappresentanti degli Stati Uniti incontrarono delegazioni Cheyenne e di altre nazioni lungo il Missouri.

                Gli Stati Uniti stavano cercando di estendere la propria influenza verso ovest. Le nazioni indigene, dal canto loro, continuavano a difendere le proprie terre e la propria autonomia.

                Era soltanto l'inizio di una lunga e difficile storia di trattati, negoziazioni e controversie.

                """

        ),

        StoryChapter(

            title: "I COMANCHE E LE PIANURE MERIDIONALI",

            image: "NativeStory1Art8",

            text: """

                Più a sud si estendeva il mondo dei Comanche.

                Nella loro lingua si identificano con il nome Nʉmʉnʉʉ, generalmente tradotto come «il popolo».

                Le loro origini erano legate ai popoli Shoshone delle regioni occidentali. La diffusione del cavallo contribuì alla loro migrazione verso le pianure meridionali e alla formazione di una società profondamente legata all'equitazione.

                Nel XVIII e all'inizio del XIX secolo, i Comanche divennero una delle principali potenze politiche e militari delle pianure meridionali.

                Il territorio conosciuto come Comanchería comprendeva vaste aree delle attuali regioni del Texas, del Nuovo Messico, dell'Oklahoma e degli Stati limitrofi.

                Non si trattava di un regno con confini tracciati secondo il modello europeo. Era un territorio attraversato da gruppi e comunità Comanche, con relazioni politiche, economiche e militari che potevano cambiare nel tempo.

                La loro storia non può essere ridotta alla figura del guerriero a cavallo. Erano anche allevatori, commercianti, diplomatici e membri di comunità familiari articolate.

                """

        ),

        StoryChapter(

            title: "IL CAVALLO E IL COMMERCIO",

            image: "NativeStory1Art9",

            text: """

                Il cavallo era molto più di un mezzo di trasporto.

                Permetteva di cacciare, spostarsi, commerciare e mantenere relazioni con comunità lontane.

                I Comanche svilupparono una notevole capacità di allevamento, addestramento e gestione dei cavalli. Gli animali rappresentavano una risorsa economica e politica, oltre che uno strumento essenziale nella vita quotidiana.

                Il commercio aveva un'importanza enorme.

                Pelli, carne essiccata, grasso e cavalli potevano essere scambiati con prodotti agricoli, tessuti, utensili metallici e altri beni provenienti dalle comunità vicine e dagli insediamenti coloniali.

                Gli scambi non erano sempre pacifici: il commercio si intrecciava con la diplomazia, le rivalità territoriali e le razzie.

                I Comanche intrattenevano rapporti con gli insediamenti spagnoli e messicani, con i Pueblo, con i mercanti del Nuovo Messico e con numerose nazioni indigene.

                La potenza Comanche derivava dalla capacità di combinare queste diverse dimensioni della propria società.

                """

        ),

        StoryChapter(

            title: "IL BISONTE, CUORE DELLA PRATERIA",

            image: "NativeStory1Art10",

            text: """

                Quando si parla delle Grandi Pianure, è impossibile ignorare il bisonte americano.

                Le sue mandrie attraversavano territori immensi, seguendo i ritmi delle stagioni e la disponibilità dei pascoli.

                Per molte nazioni delle pianure, il bisonte rappresentava una risorsa essenziale.

                La carne costituiva un alimento fondamentale. Le pelli venivano lavorate per ottenere coperture, indumenti e altri manufatti. Ossa e corna potevano essere trasformate in strumenti e oggetti d'uso.

                La caccia richiedeva conoscenza, preparazione e coordinamento. Bisognava comprendere il comportamento delle mandrie, riconoscere le piste, osservare il vento e scegliere il momento opportuno.

                Il rapporto con il bisonte non era soltanto economico. Le mandrie facevano parte di un ambiente complesso, nel quale acqua, erba, animali e clima erano strettamente collegati.

                Il declino delle mandrie, avvenuto soprattutto nella seconda metà del XIX secolo, avrebbe avuto conseguenze devastanti per molte nazioni delle pianure.

                """

        ),

        StoryChapter(

            title: "IL MONDO DEL 1827",

            image: "NativeStory1Art11",

            text: """

                Siamo arrivati al 1827.

                In quell'anno, le Grandi Pianure erano ancora dominate dalle nazioni che le abitavano da generazioni.

                Non esisteva ancora la grande rete di insediamenti statunitensi che avrebbe trasformato radicalmente il territorio nei decenni successivi.

                Tuttavia, il cambiamento era già cominciato.

                A sud, il Messico aveva conquistato l'indipendenza dalla Spagna nel 1821. Le autorità messicane cercavano di consolidare il proprio controllo sui territori settentrionali, dove le comunità indigene mantenevano una notevole autonomia.

                A nord e a est, gli Stati Uniti guardavano sempre più verso occidente.

                I mercanti percorrevano le piste commerciali. Il commercio lungo il Santa Fe Trail, aperto nel 1821, collegava il Missouri ai territori del Nuovo Messico.

                Per le nazioni indigene, questi contatti potevano offrire nuove opportunità economiche, ma anche introdurre pressioni e conflitti.

                """

        ),

        StoryChapter(

            title: "LE NUOVE PISTE COMMERCIALI",

            image: "NativeStory1Art12",

            text: """

                Le mappe europee e americane cominciavano a disegnare linee, territori e confini.

                Ma la vita delle nazioni indigene non si adattava facilmente a quelle rappresentazioni.

                Le piste di caccia attraversavano grandi distanze. Le famiglie mantenevano rapporti con comunità lontane. Le alleanze potevano unire popoli separati da centinaia di miglia.

                I mercanti portavano nuovi prodotti, nuove opportunità e nuove pressioni. Gli scambi potevano favorire rapporti di collaborazione, ma anche generare rivalità e dipendenze.

                Un confine tracciato su una carta non cancellava una storia, una lingua o un legame con la terra.

                Per comprendere il 1827 bisogna ricordare che le Grandi Pianure non erano una frontiera in attesa di essere conquistata.

                Erano già il centro di un mondo, con le proprie autorità, le proprie regole, le proprie economie e le proprie forme di diplomazia.

                """

        ),

        StoryChapter(

            title: "UNA STORIA CHE CONTINUA",

            image: "NativeStory1Art13",

            text: """

                La storia delle Grandi Pianure non finisce nel 1827.

                Nei decenni successivi, l'espansione degli Stati Uniti avrebbe provocato profonde trasformazioni. Trattati violati, perdita di territori, guerre, deportazioni, confinamento nelle riserve e distruzione delle mandrie di bisonti avrebbero colpito duramente le nazioni indigene.

                Le guerre e le politiche di trasferimento forzato modificarono profondamente la geografia umana delle pianure.

                Ma una cosa non scomparve: i popoli.

                Lakota, Cheyenne, Comanche e le altre nazioni continuarono a esistere. Le loro comunità attraversarono periodi difficili, conservarono lingue e tradizioni, difesero i propri diritti e costruirono nuove forme di organizzazione.

                Oggi le nazioni indigene delle Grandi Pianure hanno governi, istituzioni, scuole, programmi culturali e comunità vive.

                Le loro storie non appartengono soltanto ai musei o ai libri di storia. Le lingue vengono insegnate. Le tradizioni vengono custodite e reinterpretate. Le nuove generazioni continuano a confrontarsi con il passato e a costruire il futuro delle proprie nazioni.

                """

        ),

        StoryChapter(

            title: "LA TERRA RICORDA",

            image: "NativeStory1Art14",

            text: """

                Il sole scende lentamente dietro le montagne.

                L'erba si muove sotto il vento. In lontananza, un bisonte attraversa la prateria.

                Le piste sono ancora lì, anche quando nessuno riesce più a distinguerle.

                Per chi arrivava da lontano, le Grandi Pianure potevano sembrare una distesa senza fine, una terra selvaggia da attraversare o conquistare.

                Per chi le conosceva da generazioni, ogni luogo aveva una storia.

                Una valle poteva ricordare un incontro. Un fiume poteva indicare una via di ritorno. Una montagna poteva custodire il ricordo degli antenati.

                Le nazioni della prateria non erano personaggi di una leggenda lontana. Erano comunità reali, con speranze, contraddizioni, ambizioni e responsabilità.

                Avevano commerciato, costruito alleanze, combattuto, amato e tramandato conoscenze.

                E continuano a farlo.

                Perché la storia dei popoli delle Grandi Pianure non è soltanto la storia di ciò che è stato perduto. È anche la storia di ciò che è sopravvissuto.

                La terra ricorda. E le sue voci non hanno mai smesso di parlare.

                """

        )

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
                    colors: [
                        .black.opacity(0.18),
                        .clear,
                        .black.opacity(0.12),
                        .black.opacity(0.30)
                    ],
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
            Button("ASCOLTA COMUNQUE") {
                narration.speak(pendingNarrationText)
            }
            Button("HO CAPITO", role: .cancel) {}
        } message: {
            Text(
                "Per una narrazione più naturale, puoi installare una voce italiana di qualità superiore. Apri Impostazioni > Accessibilità > Contenuto letto ad alta voce > Voci > Italiano e verifica se è disponibile una voce Enhanced o Premium. Dopo averla scaricata, torna qui: FRONTIERA 1827 la selezionerà automaticamente. Puoi anche continuare subito con la voce attualmente disponibile."
            )
        }
        .onAppear {
            AudioManager.shared.beginNativeStory(settings: settings)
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

            Button {

                closeReader()

            } label: {

                Image(systemName: "xmark")

                    .font(.system(size: 15, weight: .bold))

                    .foregroundStyle(gold)

                    .frame(width: 42, height: 42)

                    .background(darkWood.opacity(0.9))

                    .clipShape(Circle())

                    .overlay {

                        Circle().stroke(gold.opacity(0.7), lineWidth: 1)

                    }

            }

            .buttonStyle(.plain)

            Spacer()

            VStack(spacing: 5) {

                Text("FRONTIERA 1827")

                    .font(.system(size: 18, weight: .bold, design: .serif))

                    .tracking(2)

                    .foregroundStyle(gold)

                Text("LA MEMORIA DEI POPOLI")

                    .font(.system(size: 9, weight: .bold, design: .serif))

                    .tracking(1.5)

                    .foregroundStyle(.white.opacity(0.85))

            }

            Spacer()

            Text("\(currentChapter + 1)/\(chapters.count)")

                .font(.system(size: 12, weight: .bold, design: .serif))

                .foregroundStyle(gold)

                .frame(width: 42, height: 42)

                .background(darkWood.opacity(0.9))

                .clipShape(Circle())

                .overlay {

                    Circle().stroke(gold.opacity(0.7), lineWidth: 1)

                }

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

                    Capsule()

                        .fill(.white.opacity(0.2))

                    Capsule()

                        .fill(gold)

                        .frame(width: proxy.size.width * CGFloat(currentChapter + 1) / CGFloat(chapters.count))

                }

            }

            .frame(height: 3)

            HStack {

                Button {

                    if isTyping {

                        showCompleteText()

                    } else if currentChapter > 0 {

                        currentChapter -= 1

                    }

                } label: {

                    Text(isTyping ? "MOSTRA TUTTO" : "INDIETRO")

                        .font(.system(size: 11, weight: .bold, design: .serif))

                        .tracking(1)

                        .foregroundStyle(gold)

                }

                .buttonStyle(.plain)

                Spacer()

                Button {

                    advanceStory()

                } label: {

                    HStack(spacing: 8) {

                        Text(isTyping ? "AVANTI" : currentChapter == chapters.count - 1 ? "CONCLUDI" : "PROSEGUI")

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
                                colors: [
                                    Color.black.opacity(0.10),
                                    Color.black.opacity(0.22)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.30),
                                    gold.opacity(0.55),
                                    Color.white.opacity(0.12)
                                ],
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

            return

        }

        if currentChapter < chapters.count - 1 {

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
