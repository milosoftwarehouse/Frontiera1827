import SwiftUI

private struct HorseMemoryChapter: Identifiable {
    let index: Int
    let title: String
    let text: String

    var id: Int { index }
    var artwork: String { "HorseMemoryArt\(index + 1)" }

    static let all: [HorseMemoryChapter] = [
        .init(index: 0, title: "PRIMA DEL CAMMINO", text: "All’alba la prateria non chiedeva nulla. Bastava sellare, controllare le bisacce e ascoltare il respiro quieto del cavallo."),
        .init(index: 1, title: "IL PRIMO SGUARDO", text: "All’inizio eri soltanto una voce e un odore nuovo. Lui ti osservò da lontano, senza fretta, lasciandoti il tempo di avvicinarti."),
        .init(index: 2, title: "IMPARARE A FIDARSI", text: "Un giorno abbassò il muso sulla tua mano. Non fu un gesto grande. Fu una promessa piccola, e per questo vera."),
        .init(index: 3, title: "LA STRADA", text: "Poi vennero piste senza nome, erba alta e polvere sulle redini. A ogni miglio imparaste a riconoscere il passo dell’altro."),
        .init(index: 4, title: "L’ACQUA FRESCA", text: "Quando il sole diventava duro, trovavi un ruscello e gli toglievi la sella. Lui beveva; tu aspettavi. Nessuno dei due aveva bisogno di parlare."),
        .init(index: 5, title: "SOTTO LA PIOGGIA", text: "Una tempesta vi sorprese lontano da ogni riparo. Il cavallo rimase saldo mentre il vento strappava via ogni certezza. Tu restasti al suo fianco."),
        .init(index: 6, title: "ATTRAVERSARE", text: "Il fiume era freddo e veloce. Sentisti l’acqua salire agli stivali, ma sotto di te il passo non esitò. Vi portò sull’altra riva."),
        .init(index: 7, title: "IL FUOCO BASSO", text: "Di notte, vicino alle braci, il cavallo riposava poco distante. Quel respiro regolare era la casa più sicura che avessi trovato."),
        .init(index: 8, title: "I SEGNI DEL TEMPO", text: "Le cicatrici non raccontavano soltanto il dolore. Dicevano che eravate sopravvissuti, insieme, a giornate che sembravano non finire."),
        .init(index: 9, title: "QUEL CHE RESTA", text: "Ogni luogo lasciava qualcosa: una pista, una pioggia, una sosta troppo breve. E in ogni ricordo c’erano zoccoli che continuavano ad avanzare."),
        .init(index: 10, title: "IL RITORNO", text: "Quando la luce calava, il cavallo riconosceva il profilo del campo prima ancora che tu vedessi la lanterna. Tornare aveva il suono dei suoi passi."),
        .init(index: 11, title: "SEMPRE INSIEME", text: "La strada non prometteva una fine. Solo un altro mattino, una sella da stringere e una presenza fedele accanto a te. Per ora, era abbastanza.")
    ]
}

private struct HorseMemorySequence: Identifiable {
    let id: String
    let title: String
    let description: String
    let trackName: String
    let trackResourceName: String
    let duration: TimeInterval
    enum Artwork {
        case horse
        case byProtagonist(String)
        case shared(String)
    }

    let artwork: Artwork
    let chapters: [HorseMemoryChapter]

    static let fatherAndChildChapters: [HorseMemoryChapter] = [
        .init(index: 0, title: "IL CAPPELLO DI PAPÀ", text: "La mattina cominciava nella stalla. Papà ti appoggiava in testa il suo cappello, troppo largo e con la tesa che quasi ti copriva gli occhi. Tu lo raddrizzavi con entrambe le mani e annunciavi che, per quel giorno, saresti stato il cowboy più grande della famiglia. Lui sorrideva e ti lasciava credere che fosse proprio così."),
        .init(index: 1, title: "IL CAVALLO DEL CUORE", text: "Il cavallo aveva una stella bianca sulla fronte e un carattere paziente. Papà ti insegnava a spazzolarlo piano, seguendo il verso del pelo, e a controllare ogni fibbia prima di partire. Tu ripetevi ogni gesto con serietà, poi gli confidavi che il cavallo ascoltava più volentieri te. Papà annuiva: forse, diceva, avevi ragione."),
        .init(index: 2, title: "IL LASSO", text: "Nel cortile provavi a far girare il lazo come faceva lui. La corda si impigliava negli stivali, scappava di lato e una volta finiva sopra il fieno invece che intorno alla balla. Papà rideva con te, mai di te. Al tentativo successivo il cappello ti scese sugli occhi, ma tu dichiarasti comunque vittoria."),
        .init(index: 3, title: "PIÙ COWBOY DI PAPÀ", text: "Poi mettevi i piedi larghi, gonfiavi il petto e imitavi la sua posa davanti al recinto. Gli stivali erano grandi e il cappello ti ballava sulla fronte. «Oggi sono più cowboy di te», dicevi. Papà si portava una mano al cuore, finto sconfitto, e ti nominava capo della pista fino all’ora di cena."),
        .init(index: 4, title: "UNA MANO SULLA SPALLA", text: "Una caduta nel fieno lasciava polvere sulle ginocchia e un piccolo strappo nella tesa. Papà si chinava, sistemava il cappello con ago e filo e ti spolverava la spalla. Per un momento non c’erano gare da vincere. C’erano soltanto la sua mano gentile, il cavallo vicino e la certezza che lui sarebbe rimasto lì."),
        .init(index: 5, title: "LA PROMESSA DEL CAPPELLO", text: "Quando gli occhi si chiudevano, papà ti copriva con una coperta e lasciava il suo cappello accanto al letto. Da grande avresti capito che non cercava di essere battuto: voleva vederti partire senza paura. Ora, prima di dormire, quel ricordo torna insieme al passo del cavallo. E per un istante siete di nuovo lì, tutti e tre.")
    ]

    static let togetherChapters: [HorseMemoryChapter] = [
        .init(index: 0, title: "L’APPUNTAMENTO", text: "Di quell’estate, tanti anni fa, mi torna in mente un mattino preciso. Avevamo detto «al cancello, alle otto». Il campanile batté le sette mentre già ci sorridevamo dalle due parti della staccionata."),
        .init(index: 1, title: "FINO AL FIUME", text: "«Chi arriva per ultimo prepara il pranzo!» Partimmo al galoppo. A metà della discesa mi ricordai che avevamo portato soltanto un pezzo di pane e una mela. Risi tanto che persi la gara."),
        .init(index: 2, title: "SETTE RIMBALZI", text: "«Scommetti che faccio sette rimbalzi?» Il sasso disegnò un arco magnifico e affondò con un gran tonfo. Ci ritrovammo con le ginocchia fradice. Fra le risate, cominciammo a contare. «Uno.»"),
        .init(index: 3, title: "LA METÀ PIÙ GRANDE", text: "Sotto il salice ci passammo la metà più grande della mela almeno quattro volte. La volevamo lasciare entrambi all’altro. Alla fine la mettemmo in mezzo e la mangiammo un morso per uno."),
        .init(index: 4, title: "IL TEMPORALE", text: "La pioggia ci rincorse fino al vecchio fienile. Al riparo, col fiato corto, guardammo l’acqua cancellare le nostre orme. Avrei voluto che piovesse fino all’indomani."),
        .init(index: 5, title: "UN VALZER A MEMORIA", text: "Sul tetto le gocce battevano a tempo. Mi facesti un inchino così solenne che per poco non scoppiai a ridere. Poi mi prendesti la mano. Del valzer della festa ricordavamo appena tre passi. Ci bastarono."),
        .init(index: 6, title: "UNA MARGHERITA", text: "Fuori, ogni filo d’erba reggeva una goccia di sole. Ci fermammo per una margherita da infilare nella treccia. Un gesto da niente, eppure ci volle un’eternità. A nessuno dei due premeva finire."),
        .init(index: 7, title: "AL BIVIO", text: "Dalla collina si vedeva già il fumo dei camini. «Conosci una scorciatoia?» Ti voltasti verso il sentiero che scendeva dritto alle case. Poi mi guardasti negli occhi. «No.» E prendemmo la strada più lunga."),
        .init(index: 8, title: "IN PUNTA DI DITA", text: "Alla staccionata sopra il fiume ci fermammo a guardare il tramonto. Il tuo mignolo sfiorò il mio. Mossi la mano di un niente, quanto bastava perché le nostre dita si intrecciassero."),
        .init(index: 9, title: "IL PRIMO BACIO", text: "«Posso?» Un cenno, un sorriso. Ci venimmo incontro a metà strada. Fu un bacio leggero, il nostro primo bacio d’amore. Ricordo il profumo del fieno bagnato. E quanto piano riaprimmo gli occhi."),
        .init(index: 10, title: "ANCORA UNO", text: "Restammo fronte contro fronte finché uno dei cavalli sbuffò, impaziente. Ci mettemmo a ridere. «Quanto manca a casa?» «A piedi, un’ora.» «Allora andiamo piano.»"),
        .init(index: 11, title: "LA STRADA PIÙ LUNGA", text: "Quella sera rincasammo a piedi, mano nella mano. La nostra estate finì presto. Anni dopo, nella lettera da Pine Ridge, ho letto che conoscevi benissimo la scorciatoia. C’è una cosa che non ti ho mai detto. La conoscevo anch’io.")
    ]

    static let available: [HorseMemorySequence] = [
        .init(
            id: "the-road-together",
            title: "Il cammino insieme",
            description: "Dodici scene sulla strada condivisa con il tuo cavallo.",
            trackName: "Dean Martin · My Rifle, My Pony and Me",
            trackResourceName: "DeanMartin-MyRifleMyPonyAndMe",
            duration: 168.515917,
            artwork: .horse,
            chapters: HorseMemoryChapter.all
        ),
        .init(
            id: "more-cowboy-than-dad",
            title: "Più cowboy di papà",
            description: "Sei ricordi d’infanzia tra un cappello troppo grande, il cavallo di famiglia e le risate di tuo padre.",
            trackName: "The Brudi Brothers · Me More Cowboy Than You",
            trackResourceName: "TheBrudiBrothers-MeMoreCowboyThanYou",
            duration: 164.362417,
            artwork: .byProtagonist("FatherMemory"),
            chapters: fatherAndChildChapters
        ),
        .init(
            id: "noi-insieme",
            title: "Noi insieme",
            description: "Un’estate lontana, il nostro primo bacio e quella strada che sembrava sempre troppo corta.",
            trackName: "The Brudi Brothers · Moon Over Montana",
            trackResourceName: "TheBrudiBrothers-MoonOverMontana",
            duration: 241.8155,
            artwork: .shared("NoiInsieme"),
            chapters: togetherChapters
        )
    ]
}

struct HorseMemoriesView: View {
    let portrait: String
    let isFemale: Bool
    let close: () -> Void

    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedSequenceID: String?
    @State private var elapsed: TimeInterval = 0
    @State private var duration: TimeInterval = 168.515917
    @State private var isPlaying = false
    @State private var wantsPlayback = false
    @State private var playbackStarted = false
    @State private var completed = false

    private let gold = FrontierPalette.gold
    private let paper = FrontierPalette.paper
    private let ink = FrontierPalette.ink

    private var sequence: HorseMemorySequence? {
        HorseMemorySequence.available.first { $0.id == selectedSequenceID }
    }

    private var chapter: HorseMemoryChapter? {
        guard let sequence, !sequence.chapters.isEmpty else { return nil }
        let fraction = min(0.999_999, max(0, elapsed / max(duration, 0.1)))
        let index = min(sequence.chapters.count - 1, Int(fraction * Double(sequence.chapters.count)))
        return sequence.chapters[index]
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.08, green: 0.07, blue: 0.055), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if sequence == nil {
                    selectionScreen(width: geometry.size.width)
                } else {
                    playbackScreen(width: geometry.size.width)
                }
            }
        }
        .font(.system(.body, design: .serif))
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .task(id: isPlaying) {
            guard isPlaying else { return }
            var previous = Date.now
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
                guard isPlaying, !completed else { return }
                let now = Date.now
                if settings.musicEnabled && AudioManager.shared.hasHorseMemoryPlayer {
                    elapsed = max(elapsed, AudioManager.shared.horseMemoryPlaybackTime)
                } else {
                    elapsed += now.timeIntervalSince(previous)
                }
                previous = now
                guard elapsed < duration else {
                    elapsed = duration
                    isPlaying = false
                    wantsPlayback = false
                    completed = true
                    return
                }
            }
        }
        .onChange(of: settings.musicEnabled) { _, enabled in
            guard playbackStarted, !completed else { return }
            if enabled && wantsPlayback {
                AudioManager.shared.resumeHorseMemory(at: elapsed)
                isPlaying = true
            } else if !enabled && isPlaying {
                AudioManager.shared.pauseHorseMemory()
                isPlaying = false
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase != .active && isPlaying {
                AudioManager.shared.pauseHorseMemory()
                isPlaying = false
            } else if newPhase == .active && wantsPlayback && playbackStarted && !completed {
                AudioManager.shared.resumeHorseMemory(at: elapsed)
                isPlaying = true
            }
        }
        .onDisappear {
            if playbackStarted {
                AudioManager.shared.endHorseMemory(settings: settings)
                playbackStarted = false
            }
        }
    }

    private func selectionScreen(width: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                header
                VStack(spacing: 10) {
                    Text("RICORDI DELLA FRONTIERA")
                        .font(.system(.caption, design: .serif).bold())
                        .tracking(2.2)
                        .foregroundStyle(gold)
                    Text("Scegli una sequenza")
                        .font(.system(.title2, design: .serif).bold())
                        .foregroundStyle(.white)
                    Text("Le immagini scorrono da sole mentre la musica accompagna il ricordo.")
                        .font(.callout)
                        .foregroundStyle(paper.opacity(0.82))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 22)

                ForEach(HorseMemorySequence.available) { item in
                    Button {
                        start(item)
                    } label: {
                        VStack(alignment: .leading, spacing: 0) {
                            Image(item.chapters.first.map { artwork(for: $0, in: item) } ?? "HorseMemoryArt1")
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                                .background(.black.opacity(0.28))
                            VStack(alignment: .leading, spacing: 10) {
                                Text(item.title)
                                    .font(.system(.title3, design: .serif).bold())
                                    .foregroundStyle(ink)
                                Text(item.description)
                                    .font(.subheadline)
                                    .foregroundStyle(ink.opacity(0.85))
                                Label(item.trackName, systemImage: "music.note")
                                    .font(.caption.bold())
                                    .foregroundStyle(ink)
                                HStack {
                                    Label("\(item.chapters.count) scene", systemImage: "photo.stack")
                                    Spacer()
                                    Label(timeLabel(item.duration), systemImage: "clock")
                                }
                                .font(.caption.bold())
                                .foregroundStyle(ink.opacity(0.78))
                                Label("GUARDA IL RICORDO", systemImage: "play.fill")
                                    .font(.caption.bold())
                                    .tracking(0.8)
                                    .frame(maxWidth: .infinity, minHeight: 46)
                                    .foregroundStyle(paper)
                                    .background(ink, in: RoundedRectangle(cornerRadius: 9))
                            }
                            .padding(16)
                            .background(
                                LinearGradient(colors: [paper, Color(red: 0.86, green: 0.77, blue: 0.60)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 18)
                }
                Text(settings.musicEnabled ? "La sequenza dura quanto il brano." : "La musica è disattivata nelle impostazioni; la sequenza mantiene la durata del brano.")
                    .font(.caption)
                    .foregroundStyle(paper.opacity(0.72))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
                    .padding(.bottom, 20)
            }
            .frame(maxWidth: min(680, width - 18))
            .frame(maxWidth: .infinity)
            .padding(.top, 14)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func playbackScreen(width: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                if let sequence, let chapter {
                    Image(artwork(for: chapter, in: sequence))
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                        .background(.black.opacity(0.3))
                        .accessibilityLabel("Illustrazione del ricordo: \(chapter.title.lowercased())")
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(gold.opacity(0.7)))
                    .padding(.horizontal, 14)
                    .id(chapter.id)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.6), value: chapter.id)

                    VStack(spacing: 10) {
                        Text(sequence.title.uppercased())
                            .font(.caption.bold())
                            .tracking(1.7)
                            .foregroundStyle(gold)
                        Text(chapter.title)
                            .font(.system(.title2, design: .serif).bold())
                            .foregroundStyle(gold)
                            .multilineTextAlignment(.center)
                        Text(chapter.text)
                            .font(.system(.body, design: .serif))
                            .foregroundStyle(ink)
                            .multilineTextAlignment(.center)
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(16)
                            .frame(maxWidth: 620)
                            .background(paper, in: RoundedRectangle(cornerRadius: 14))
                        VStack(spacing: 7) {
                            ProgressView(value: min(1, elapsed / max(duration, 0.1)))
                                .tint(gold)
                            HStack {
                                Text(timeLabel(elapsed))
                                Spacer()
                                Text(timeLabel(duration))
                            }
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(paper.opacity(0.8))
                            HStack {
                                Label("SCENA \((chapter.index) + 1) DI \(sequence.chapters.count)", systemImage: "photo")
                                Spacer()
                                Label(sequence.trackName, systemImage: "music.note")
                            }
                            .font(.caption2.bold())
                            .foregroundStyle(gold)
                        }
                        .padding(.horizontal, 18)

                        if completed {
                            Label("Il ricordo è arrivato alla fine.", systemImage: "checkmark.seal.fill")
                                .font(.callout.bold())
                                .foregroundStyle(gold)
                            actionButton("RIPRODUCI DI NUOVO", symbol: "arrow.clockwise") {
                                start(sequence)
                            }
                            actionButton("SCEGLI UN ALTRO RICORDO", symbol: "square.grid.2x2") {
                                returnToSelection()
                            }
                        } else {
                            actionButton(isPlaying ? "METTI IN PAUSA" : "RIPRENDI IL RICORDO",
                                         symbol: isPlaying ? "pause.fill" : "play.fill") {
                                togglePlayback()
                            }
                            actionButton("TORNA ALLA SCELTA", symbol: "chevron.left") {
                                returnToSelection()
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 22)
                }
            }
            .frame(maxWidth: min(680, width - 18))
            .frame(maxWidth: .infinity)
            .padding(.top, 14)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var header: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("FRONTIERA · 1827")
                    .font(.system(size: 10, weight: .bold, design: .serif))
                    .tracking(2.4)
                    .foregroundStyle(gold.opacity(0.82))
                Text("Pensieri prima del riposo")
                    .font(.system(.title3, design: .serif).bold())
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 4)
            Button(action: closeView) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(paper)
                    .frame(width: 42, height: 42)
                    .background(.white.opacity(0.09), in: Circle())
                    .overlay(Circle().stroke(gold.opacity(0.45), lineWidth: 1))
            }
            .accessibilityLabel("Torna alle azioni della tenda")
        }
        .padding(.horizontal, 20)
    }

    private func actionButton(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.system(.caption, design: .serif).bold())
                .tracking(0.6)
                .frame(maxWidth: .infinity, minHeight: 48)
                .foregroundStyle(ink)
                .background(gold, in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func timeLabel(_ time: TimeInterval) -> String {
        let seconds = max(0, Int(time))
        return "\(seconds / 60):" + String(format: "%02d", seconds % 60)
    }

    private func artwork(for chapter: HorseMemoryChapter, in sequence: HorseMemorySequence) -> String {
        switch sequence.artwork {
        case .horse:
            chapter.artwork
        case .byProtagonist(let prefix):
            "\(prefix)\(isFemale ? "Female" : "Male")\(chapter.index + 1)"
        case .shared(let prefix):
            "\(prefix)\(chapter.index + 1)"
        }
    }

    private func start(_ sequence: HorseMemorySequence) {
        duration = max(0.1, AudioManager.shared.beginMemorySequence(
            named: sequence.trackResourceName,
            settings: settings,
            fallbackDuration: sequence.duration,
            onFinish: {
                elapsed = duration
                isPlaying = false
                wantsPlayback = false
                completed = true
            }
        ))
        selectedSequenceID = sequence.id
        elapsed = 0
        completed = false
        playbackStarted = true
        wantsPlayback = true
        isPlaying = true
    }

    private func togglePlayback() {
        guard !completed else { return }
        if isPlaying {
            AudioManager.shared.pauseHorseMemory()
            wantsPlayback = false
            isPlaying = false
        } else {
            AudioManager.shared.resumeHorseMemory(at: elapsed)
            wantsPlayback = true
            isPlaying = true
        }
    }

    private func returnToSelection() {
        if playbackStarted {
            AudioManager.shared.stopHorseMemoryForSelection()
            playbackStarted = false
        }
        selectedSequenceID = nil
        elapsed = 0
        completed = false
        isPlaying = false
        wantsPlayback = false
    }

    private func closeView() {
        if playbackStarted {
            AudioManager.shared.endHorseMemory(settings: settings)
            playbackStarted = false
        }
        close()
    }
}
