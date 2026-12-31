import SwiftUI

struct JourneyView<Portrait: View>: View {
    let playerPortrait: Portrait
    let isFemale: Bool
    @State private var book: Journey
    @State private var status: TrailStatus
    let advance: (Int, JourneyStep) throws -> (Journey, TrailStatus)
    let pause: (JourneyResumePoint) throws -> Void
    let stop: () -> Void
    let enter: ((String) -> Void)?
    let onRunningChange: (Bool) -> Void

    init(playerPortrait: Portrait, isFemale: Bool, book: Journey, status: TrailStatus, advance: @escaping (Int, JourneyStep) throws -> (Journey, TrailStatus),
         pause: @escaping (JourneyResumePoint) throws -> Void,
         stop: @escaping () -> Void, enter: ((String) -> Void)?,
         onRunningChange: @escaping (Bool) -> Void = { _ in }) {
        self.playerPortrait = playerPortrait
        self.isFemale = isFemale
        _book = State(initialValue: book)
        _status = State(initialValue: status)
        self.advance = advance
        self.pause = pause
        if let resumePoint = book.resumePoint, resumePoint.journeyID == book.id {
            _partialMinute = State(initialValue: resumePoint.partialMinute)
            _discovery = State(initialValue: resumePoint.discovery)
        }
        self.stop = stop
        self.enter = enter
        self.onRunningChange = onRunningChange
    }

    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(GameSettings.self) private var settings
    @State private var paused = false
    @State private var rapid = false
    @State private var reading = false
    @State private var showingDiary = false
    @State private var examining = false
    @State private var discovery = false
    @State private var partialMinute = 0.0
    @State private var problem: String?
    @State private var sounds = HuntingSounds()
    @State private var hoofbeats = TrailHoofbeats()
    private let paper = FrontierPalette.paper
    private let gold = FrontierPalette.gold

    private var running: Bool {
        phase == .active && status.travelStopReason == nil && !reading && !examining && !paused && !discovery && !book.finished && !book.waitingForChoice && problem == nil
    }

    private var progress: Double {
        min(1, (Double(book.elapsed) + partialMinute) / Double(book.minutes))
    }

    private var painting: TravelArtwork {
        if discovery, let id = book.lastDiscovery { return .finding(id) }
        if book.finished { return .place(book.goal) }
        return book.note(status: status).artwork
    }

    private var caption: String {
        if book.finished { return arrivalText }
        if discovery, let id = book.lastDiscovery { return TrailStory.story(id).discovery }
        return book.narrative(status: status)
    }

    private var illustrationID: Int? {
        discovery ? book.lastDiscovery : (book.waitingForChoice ? book.eventID(at: book.chapter) : nil)
    }

    private var displayStatus: TrailStatus {
        var projected = status
        projected.date = status.date?.addingTimeInterval(Double(Int(partialMinute)) * 60)
        return projected
    }

    private var remaining: Int { max(0, book.minutes - book.elapsed - Int(partialMinute)) }

    private struct RidingAudio: Equatable {
        let landscape: TrailLandscape?
        let rapid: Bool
        let volume: Double
    }

    private var ridingAudio: RidingAudio {
        RidingAudio(landscape: running && !book.aboardFerry ? book.landscape : nil,
                    rapid: rapid, volume: settings.soundEffectsEnabled ? settings.soundEffectsVolume : 0)
    }

    private var paceLabel: String {
        let untilStop = max(0, book.minutesToDecision - Int(partialMinute))
        let destination = book.nextEncounter == nil ? "Arrivo" : "Incontro"
        return destination + " fra " + TravelState.duration(untilStop) + " di gioco · " + Int(progress * 100).formatted() + "%"
    }

    private func saveProgress(leaving: Bool) {
        guard !paused, !book.finished, problem == nil else { return }
        rapid = false
        let whole = min(Int(partialMinute), book.minutesToBoundary)
        if whole > 0 && !book.waitingForChoice && !discovery && status.travelStopReason == nil {
            partialMinute -= Double(whole)
            commit(.advance(whole))
        }
        guard !book.finished, problem == nil else { return }
        do {
            try pause(JourneyResumePoint(journeyID: book.id, partialMinute: partialMinute, discovery: discovery))
            if leaving {
                paused = true
                stop()
            }
        } catch { problem = error.localizedDescription }
    }

    // La scoperta appartiene ancora alla tappa appena conclusa.
    private var ridingChapter: Int { discovery ? max(0, book.chapter - 1) : book.chapter }

    private var ridingLandscape: TrailLandscape {
        guard discovery else { return book.landscape }
        let fraction = (Double(ridingChapter) + 0.5) / Double(book.chapters)
        return TrailLandscape(at: CountyRoads.position(on: book.path, fraction: fraction))
    }

    private var rider: TravelArtwork {
        // La stessa tappa conserva la vignetta anche dopo una sosta.
        let seed = Int(book.id.uuid.0) + ridingChapter
        let sheet: Int
        if status.night {
            sheet = 3
        } else if seed.isMultiple(of: 3) {
            sheet = 0
        } else {
            switch ridingLandscape {
            case .forest, .bridge, .marsh: sheet = 1
            case .pass, .prairie, .canyon: sheet = 2
            }
        }
        let mounted = isFemale ? [1, 2, 3, 4, 7, 8, 9, 11, 12, 13, 15] : [1, 2, 3, 4, 7, 8, 9, 11, 13, 14]
        let index = sheet == 0 ? mounted[seed % mounted.count] : seed % 16
        return TravelArtwork((isFemale ? "TrailRiderFemale" : "TrailRiderMale") + String(sheet), index)
    }

    private var routePanel: some View {
        GeometryReader { proxy in
            HStack(spacing: 6) {
                JourneyMap(path: book.path, progress: reduceMotion ? book.progress : progress)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if book.ferryStage(at: ridingChapter) == nil {
                    let side = min(proxy.size.height, proxy.size.width * 0.43)
                    TravelPainting(art: rider)
                        .frame(width: side, height: side)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                        .id(rider.sheet + String(rider.index))
                        .transition(.opacity)
                        .inspectPainting(rider, caption: ridingLandscape.title) { examining = $0 }
                }
            }
        }
    }

    private var storyPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(book.finished ? "A DESTINAZIONE" : discovery ? "SCOPERTA" : book.waitingForChoice ? "INCONTRO" : "TAPPA \(book.chapter + 1) DI \(book.chapters)")
                Spacer()
                Text(status.date == nil ? status.time : displayStatus.arrival(after: 0)).monospacedDigit()
            }
            .font(.caption.bold()).foregroundStyle(gold)
            HStack(spacing: 12) {
                TravelPainting(art: painting)
                    .frame(width: 92, height: 92)
                    .overlay(status.night ? Color.indigo.opacity(0.32) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .inspectPainting(painting, caption: caption) { examining = $0 }
                VStack(alignment: .leading, spacing: 5) {
                    Text(book.finished ? "Alle porte di \(book.goal)" : illustrationID.map { TrailStory.story($0).title } ?? book.chapterTitle)
                        .font(.headline)
                    Text(status.weather).font(.caption).foregroundStyle(gold)
                }
            }
            Text(caption).font(.callout).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(TrailPalette.panel, in: RoundedRectangle(cornerRadius: 12))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                playerPortrait.accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(book.finished ? "ARRIVO" : book.aboardFerry ? "IN TRAGHETTO" : "IN VIAGGIO")
                        .font(.caption2.bold()).tracking(2).foregroundStyle(gold)
                    Text(book.goal).font(.title3.bold())
                }
                Spacer()
                if !book.finished {
                    Button { saveProgress(leaving: true) } label: {
                        Label("Fai una sosta", systemImage: "tent.fill").font(.subheadline.bold()).frame(minHeight: 44)
                    }
                    .accessibilityLabel("Fai una sosta")
                }
            }
            .padding(.horizontal).padding(.vertical, 8)
            GeometryReader { proxy in
                let wide = proxy.size.width > proxy.size.height * 1.3
                let layout = wide ? AnyLayout(HStackLayout(spacing: 12)) : AnyLayout(VStackLayout(spacing: 8))
                layout {
                    if !book.finished {
                        routePanel
                            .frame(width: wide ? proxy.size.width * 0.4 : nil,
                                   height: wide ? nil : min(210, proxy.size.height * 0.32))
                    }
                    ScrollView {
                        VStack(spacing: 8) {
                            storyPanel
                            if let problem { Text(problem).foregroundStyle(gold) }
                            if !book.finished {
                                RouteMetrics(kilometers: CountyRoads.length(book.path) * (1 - progress),
                                             minutes: remaining, status: displayStatus)
                            }
                            TrailVitals(status: status)
                        }
                    }
                    .id(discovery ? -1 : book.waitingForChoice ? -2 : book.chapter)
                }
            }
            .frame(maxWidth: 960)
            .padding(.horizontal, 12)
            VStack(spacing: 8) {
                if problem != nil {
                    Button("Torna all’itinerario", action: stop)
                } else if book.finished {
                    if let enter {
                        Button("Entra a \(book.goal)") { enter(book.goal) }.buttonStyle(TrailCommandStyle(fill: gold))
                    }
                    HStack {
                        Button("Diario") { showingDiary = true }
                        Button("Fermati qui", action: stop)
                    }
                } else if let reason = status.travelStopReason {
                    Text(reason).font(.callout.bold()).multilineTextAlignment(.center)
                    Button("Fai una sosta") { saveProgress(leaving: true) }
                        .buttonStyle(TrailCommandStyle(fill: gold))
                } else if discovery {
                    Button("Riprendi il viaggio") {
                        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.32)) { discovery = false }
                    }.buttonStyle(TrailCommandStyle(fill: gold))
                } else if book.waitingForChoice {
                    Button("\(book.encounter.action) · +15 min") { commit(.choice(true)) }
                        .buttonStyle(TrailCommandStyle(fill: gold))
                    Button("Resta sulla pista · nessuna deviazione") { commit(.choice(false)) }
                } else {
                    ProgressView(value: progress).tint(gold)
                    HStack {
                        Button {
                            reading.toggle()
                            rapid = false
                        } label: {
                            Image(systemName: reading ? "play.fill" : "pause.fill").frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(reading ? "Riprendi" : "Pausa lettura")
                        Button {
                            reading = false
                            rapid.toggle()
                        } label: {
                            Label(rapid ? "Rallenta" : book.nextEncounter == nil ? "Vai alla meta" : "Al prossimo incontro",
                                  systemImage: rapid ? "backward.end.fill" : "forward.end.fill")
                        }
                        .buttonStyle(TrailCommandStyle(fill: gold))
                    }
                    Text(reading ? "Lettura in pausa" : paceLabel)
                        .font(.caption.monospacedDigit())
                }
            }
            .buttonStyle(TrailCommandStyle())
            .frame(maxWidth: 620).padding(.horizontal).padding(.vertical, 10)
            .background(TrailPalette.pine)
        }
        .background(TrailPalette.pine.ignoresSafeArea())
        .fullScreenCover(isPresented: $showingDiary) { IllustratedJournal(book: book) }
        .font(.system(.body, design: .serif))
        .foregroundStyle(paper)
        .tint(gold)
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
        .onChange(of: running, initial: true) { _, isRunning in
            onRunningChange(isRunning)
        }
        .onChange(of: ridingAudio, initial: true) { _, audio in
            hoofbeats.synchronize(on: audio.landscape, rapid: audio.rapid, volume: audio.volume)
        }
        .onChange(of: phase) { _, value in
            if value == .background { saveProgress(leaving: false) }
        }
        .onDisappear {
            onRunningChange(false)
            hoofbeats.stop()
        }
        .disabled(paused)
        .task(id: running) {
            guard running else { return }
            let clock = ContinuousClock()
            var lastTick = clock.now
            while running && !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(33)) } catch { return }
                guard running, !Task.isCancelled else { return }
                let now = clock.now
                let elapsed = lastTick.duration(to: now).components
                lastTick = now
                let seconds = Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18
                let boundary = book.minutesToBoundary
                let next = partialMinute + seconds * book.minutesPerSecond * (rapid ? 5 : 1)
                if next < Double(boundary) {
                    partialMinute = next
                    continue
                }
                partialMinute = 0
                commit(.advance(boundary))
                if !running { rapid = false }
                lastTick = clock.now
            }
        }
    }

    private var arrivalText: String {
        let total = TravelState.duration(book.minutes + book.extraMinutes)
        let memory = book.lastDiscovery.map { TrailStory.story($0).echo } ?? "Allenti la cinghia della sella. Per la prima volta da ore senti il silenzio fra due passi."
        let threshold = PlaceNote.all[book.goal]?.arrival ?? ""
        return "\(threshold)\n\n\(CountyRoads.length(book.path).formatted(.number.precision(.fractionLength(1)))) km · \(total) in viaggio. \(memory)"
    }

    private func commit(_ step: JourneyStep) {
        do {
            let (updated, current) = try advance(book.chapter, step)
            let previousChapter = book.chapter
            let cue = updated.waitingForChoice || updated.finished
            if cue { hoofbeats.stop() }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: rapid ? 0.16 : 0.32)) {
                book = updated
                status = current
                if case .choice(true) = step { discovery = true }
            }
            guard cue || discovery else { return }
            guard updated.chapter != previousChapter || updated.waitingForChoice else { return }
            sounds.play(.rustle, settings: settings)
            HapticManager.shared.buttonTap(settings: settings)
        } catch {
            problem = error.localizedDescription
        }
    }
}

private struct JourneyMap: View {
    let path: [CGPoint]
    let progress: Double

    // Sui tragitti lunghi la camera segue il cavaliere solo vicino ai margini.
    private func mapOffset(_ center: CGFloat, _ position: CGFloat, _ extent: CGFloat, _ viewport: CGFloat) -> CGFloat {
        let margin = min(20, viewport / 3)
        let ideal = viewport / 2 - center * extent
        let visible = max(margin - position * extent, min(ideal, viewport - margin - position * extent))
        return min(0, max(viewport - extent, visible))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // Mantieni il percorso in vista e lascia spazio al segnalino ai bordi.
            let current = CountyRoads.position(on: path, fraction: progress)
            let bounds = path.reduce(CGRect(origin: current, size: .zero)) {
                $0.union(CGRect(origin: $1, size: .zero))
            }
            let aspect = 1320.0 / 932.0
            let minimumWidth = max(size.width, size.height * aspect)
            let fitWidth = min((size.width - 28) / max(bounds.width, 0.001),
                               (size.height - 28) * aspect / max(bounds.height, 0.001))
            let width = max(minimumWidth, min(fitWidth, minimumWidth * 4))
            let height = width / aspect
            let x = mapOffset(bounds.midX, current.x, width, size.width)
            let y = mapOffset(bounds.midY, current.y, height, size.height)
            ZStack(alignment: .topLeading) {
                Image("CountyMapGenerated").resizable().frame(width: width, height: height)
                Path { line in
                    line.addLines(path.map { CGPoint(x: $0.x * width, y: $0.y * height) })
                }
                .stroke(Color(red: 0.65, green: 0.06, blue: 0.02), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                Circle().fill(TrailPalette.gold).frame(width: 16, height: 16)
                    .overlay(Circle().stroke(TrailPalette.pine, lineWidth: 3))
                    .shadow(color: .black.opacity(0.6), radius: 3)
                    .position(x: current.x * width, y: current.y * height)
            }
            .offset(x: x, y: y)
        }
        .clipShape(RoundedRectangle(cornerRadius: 9))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

extension Journey {
    var chapterTitle: String { aboardFerry ? "Il traghetto" : landscape.title }

    func narrative(status: TrailStatus) -> String { note(status: status).text }

    func note(status: TrailStatus) -> TrailNote {
        if let stage = ferryStage(at: chapter) {
            let lines = [
                "La traghettatrice abbassa la passerella. «Il cavallo per primo», dice.",
                "Le assi cedono appena sotto gli zoccoli. Accarezzi il collo del cavallo mentre la riva si allontana.",
                "Fra i due pini spunta appena la punta di uno scoglio.",
                "La traghettatrice tira il cavo a bracciate. Sul fondo della barca una manciata di foglie gira nell’acqua.",
                "La chiglia raschia la ghiaia. Sulla sponda ti aspetta il sentiero che aggira il canneto."
            ]
            return TrailNote(text: lines[stage], artwork: TravelArtwork("WidowCrossing", 0, columns: 1, rows: 1))
        }
        if waitingForChoice { return TrailNote(text: encounter.opening, artwork: .event(storyID)) }
        let cell: Int
        let note: String
        if status.hydration < 25 {
            cell = status.water > 0 ? 0 : 1
            note = status.water > 0 ? "Hai le labbra secche. A ogni passo senti l’acqua battere contro il cuoio dell’otre." : "Passi la lingua sulle labbra screpolate. Dell’acqua non resta un sorso."
        } else if status.fatigue > 75 || status.energy < 20 {
            cell = 2
            note = "Ti accorgi di aver chiuso gli occhi per qualche passo. Stringi le ginocchia contro la sella."
        } else if status.horse.water < 20 {
            cell = 3
            note = "Il cavallo cerca l’odore dell’acqua a ogni folata di vento."
        } else if status.night {
            cell = 4
            note = "Nel buio riconosci il sentiero dal rumore che fanno gli zoccoli."
        } else {
            switch status.sky {
            case .rain, .drizzle, .heavyRain, .thunderstorm:
                cell = 5
                note = "L’acqua corre lungo le redini. Avvolgi la carta nel panno prima che l’inchiostro si sciolga."
            case .snow, .heavySnow, .sleet, .hail:
                cell = 6
                note = "I fiocchi si fermano sulla criniera. Dietro di te la pista si cancella."
            case .fog, .freezingFog:
                cell = 7
                note = "La nebbia si chiude alle tue spalle prima che tu possa voltarti."
            case .sandstorm, .dust:
                cell = 8
                note = "Ti copri la bocca con il fazzoletto. La polvere scricchiola fra i denti."
            default: return TrailNote(text: passage, artwork: .passage(landscape, passageIndex))
            }
        }
        if pages?.last?.contains(note) == true {
            return TrailNote(text: passage, artwork: .passage(landscape, passageIndex))
        }
        let prefix = chapter == 0 ? "Prendi la via di \(goal). " : ""
        let suffix = chapter == chapters - 1 ? " La prossima sosta sarà a \(goal)." : ""
        return TrailNote(text: prefix + note + suffix, artwork: .moment(cell))
    }

    func page(status: TrailStatus, linger: Bool) -> String {
        let response = isEncounter ? (linger ? "\n" + encounter.discovery : "\nTieni le redini corte e prosegui.") : ""
        return "\(status.time) · \(isEncounter ? encounter.title : chapterTitle)\n\(narrative(status: status))\(response)"
    }
}
