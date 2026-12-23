import SwiftUI

struct JourneyView<Portrait: View>: View {
    let playerPortrait: Portrait
    @State private var book: Journey
    @State private var status: TrailStatus
    let advance: (Int, JourneyStep) throws -> (Journey, TrailStatus)
    let portrait: String
    let pause: (JourneyResumePoint) throws -> Void
    let stop: () -> Void
    let enter: ((String) -> Void)?

    init(playerPortrait: Portrait, book: Journey, status: TrailStatus, advance: @escaping (Int, JourneyStep) throws -> (Journey, TrailStatus),
         portrait: String, pause: @escaping (JourneyResumePoint) throws -> Void,
         stop: @escaping () -> Void, enter: ((String) -> Void)?) {
        self.playerPortrait = playerPortrait
        _book = State(initialValue: book)
        _status = State(initialValue: status)
        self.advance = advance
        self.portrait = portrait
        self.pause = pause
        if let resumePoint = book.resumePoint, resumePoint.journeyID == book.id {
            _partialMinute = State(initialValue: resumePoint.partialMinute)
            _discovery = State(initialValue: resumePoint.discovery)
        }
        self.stop = stop
        self.enter = enter
    }

    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(GameSettings.self) private var settings
    @State private var paused = false
    @State private var examining = false
    @State private var discovery = false
    @State private var partialMinute = 0.0
    @State private var problem: String?
    @State private var sounds = HuntingSounds()
    @State private var hoofbeats = TrailHoofbeats()
    private let paper = Color(red: 0.98, green: 0.89, blue: 0.71)
    private let gold = Color(red: 0.95, green: 0.72, blue: 0.39)

    private var running: Bool {
        phase == .active && !examining && !paused && !discovery && !book.finished && !book.waitingForChoice && problem == nil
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
        discovery ? book.lastDiscovery : book.eventID(at: book.chapter)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    playerPortrait.accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 5) {
                        Text("FRONTIERA   ·   1827").tracking(3).font(.caption2.bold()).foregroundStyle(gold)
                        Text(book.goal).font(.title2.bold())
                    }
                    Spacer()
                }
                if !book.finished && problem == nil {
                    Button {
                        do {
                            // Salva subito la sosta anche se l’app viene chiusa durante la discesa.
                            try pause(JourneyResumePoint(journeyID: book.id, partialMinute: partialMinute, discovery: discovery))
                            paused = true
                        } catch {
                            problem = error.localizedDescription
                        }
                    } label: {
                        Label("Fai una sosta", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                TravelPainting(art: painting, ratio: illustrationID == nil ? 1.38 : 1)
                    .frame(maxWidth: 450)
                    .overlay(status.night ? Color.indigo.opacity(0.42) : .clear)
                    .id(discovery ? -1 : book.chapter)
                    .transition(.opacity)
                    .overlay(alignment: .bottomLeading) {
                        Text(status.weather).font(.caption.bold()).padding(8)
                            .background(.black.opacity(0.7), in: Capsule()).padding(10)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold.opacity(0.8)))
                    .inspectPainting(painting, caption: caption) { examining = $0 }
                HStack {
                    Text(book.finished ? "ARRIVO" : discovery ? "SCOPERTA" : "CAPITOLO  \(book.chapter + 1) / \(book.chapters)")
                    Spacer()
                    Text(status.time).monospacedDigit()
                }
                .font(.caption.bold()).foregroundStyle(gold)
                VStack(alignment: .leading, spacing: 10) {
                    Text(book.finished ? "Alle porte di \(book.goal)" : illustrationID.map { TrailStory.story($0).title } ?? book.landscape.title)
                        .font(.title3.bold())
                    Text(caption)
                        .lineSpacing(5).fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if book.finished {
                    let memory = book.lastDiscovery.map { TravelArtwork.finding($0) } ?? .moment(14)
                    TravelPainting(art: memory, ratio: 2)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .inspectPainting(memory, caption: book.lastDiscovery.map { TrailStory.story($0).echo } ?? "Allenti la cinghia della sella.")
                }
                JourneyMap(path: book.path, progress: reduceMotion ? book.progress : progress)
                    .frame(height: 126)
                ProgressView(value: progress).tint(gold)
                HStack {
                    Text("\(CountyRoads.length(book.path) * (1 - progress), specifier: "%.1f") km alla meta")
                    Spacer()
                    Text(TravelState.duration(Int(ceil(Double(book.minutes) * (1 - progress)))))
                }
                .font(.caption.monospacedDigit())
                if let problem {
                    Text(problem).foregroundStyle(gold)
                } else if book.finished {
                    if let enter {
                        Button("Entra a \(book.goal)") { enter(book.goal) }
                            .buttonStyle(.borderedProminent)
                    } else {
                        Text("Sei a destinazione. Puoi rileggere il diario o fermarti qui per preparare la prossima partenza.")
                            .font(.footnote)
                    }
                } else if discovery {
                    Button("Riprendi il sentiero") { discovery = false }.buttonStyle(.borderedProminent)
                } else if book.waitingForChoice {
                    Button("\(book.encounter.action) · +15 min") { commit(.choice(true)) }.buttonStyle(.borderedProminent)
                    Button("Resta sulla pista") { commit(.choice(false)) }.frame(minHeight: 44)
                }
                if book.finished, let pages = book.pages, !pages.isEmpty {
                    DisclosureGroup("Diario di viaggio · \(pages.count) pagine") {
                        IllustratedJournal(book: book)
                    }
                }
                if book.finished {
                    Button("Fermati a \(book.goal)", action: stop).frame(minHeight: 44)
                } else if problem != nil {
                    Button("Torna all’itinerario", action: stop).frame(minHeight: 44)
                }
            }
            .padding(18).frame(maxWidth: 620).frame(maxWidth: .infinity)
        }
        .background(LinearGradient(colors: [Color(red: 0.22, green: 0.13, blue: 0.07), .black],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
        .font(.system(.body, design: .serif))
        .foregroundStyle(paper)
        .tint(gold)
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled()
        .onChange(of: running, initial: true) { _, moving in
            if moving { hoofbeats.play(on: book.landscape, settings: settings) }
            else { hoofbeats.stop() }
        }
        .onChange(of: book.landscape) { _, landscape in
            if running { hoofbeats.play(on: landscape, settings: settings) }
        }
        .onDisappear { hoofbeats.stop() }
        .disabled(paused)
        .accessibilityHidden(paused)
        .overlay {
            if paused {
                SessionActivityOverlay(
                    artworkName: "TrailDismount" + portrait,
                    activityTitle: "SOSTA SUL SENTIERO",
                    detail: "Scendi da cavallo e raccogli le redini…"
                )
                .task {
                    do { try await Task.sleep(for: .seconds(5)) } catch { return }
                    stop()
                }
            }
        }
        .task(id: running) {
            guard running else { return }
            var anchor = ContinuousClock.now
            while running && !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                guard running, !Task.isCancelled else { return }
                let now = ContinuousClock.now
                let interval = anchor.duration(to: now).components
                anchor = now
                let seconds = Double(interval.seconds) + Double(interval.attoseconds) / 1e18
                partialMinute += seconds * book.travelRate / 60
                while partialMinute >= 1 && running {
                    partialMinute -= 1
                    commit(.minute)
                }
                if book.waitingForChoice || book.finished { partialMinute = 0 }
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
            if updated.chapter == book.chapter {
                book = updated
                status = current
                if updated.waitingForChoice { HapticManager.shared.buttonTap(settings: settings) }
                return
            }
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.55)) {
                book = updated
                status = current
                if case .choice(true) = step { discovery = true }
            }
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

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let width = max(size.width, size.height * 1320 / 932) * 2.8
            let height = width * 932 / 1320
            let current = CountyRoads.position(on: path, fraction: progress)
            let x = min(0, max(size.width - width, size.width / 2 - current.x * width))
            let y = min(0, max(size.height - height, size.height / 2 - current.y * height))
            ZStack(alignment: .topLeading) {
                Image("CountyMapGenerated").resizable().frame(width: width, height: height)
                Path { line in
                    line.addLines(path.map { CGPoint(x: $0.x * width, y: $0.y * height) })
                }
                .stroke(Color(red: 0.65, green: 0.06, blue: 0.02), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
                Circle().fill(.white).frame(width: 14, height: 14)
                    .overlay(Circle().stroke(.black, lineWidth: 3))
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
    func narrative(status: TrailStatus) -> String { note(status: status).text }

    func note(status: TrailStatus) -> TrailNote {
        if isEncounter { return TrailNote(text: encounter.opening, artwork: .event(storyID)) }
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
        return "\(status.time) · \(isEncounter ? encounter.title : landscape.title)\n\(narrative(status: status))\(response)"
    }
}
