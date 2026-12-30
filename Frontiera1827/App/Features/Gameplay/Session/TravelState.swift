import Foundation
import CoreGraphics

struct TravelMapMarker: Identifiable {
    let id: String
    let coordinate: CGPoint
    let isExpansionLocked: Bool

    init(id: String, coordinate: CGPoint, isExpansionLocked: Bool = false) {
        self.id = id
        self.coordinate = coordinate
        self.isExpansionLocked = isExpansionLocked
    }

    static let all: [TravelMapMarker] = [
        .init(id: "Mount Mercy", coordinate: CountyRoads.point(686, 81)),
        .init(id: "Silver Falls", coordinate: CountyRoads.point(910, 134)),
        .init(id: "Mirror Lake", coordinate: CountyRoads.point(1007, 122)),
        .init(id: "White Scar", coordinate: CountyRoads.point(592, 145)),
        .init(id: "Fort Mercy", coordinate: CountyRoads.point(736, 127)),
        .init(id: "Iron Gate Pass", coordinate: CountyRoads.point(310, 176)),
        .init(id: "Longhorn Ranch", coordinate: CountyRoads.point(477, 209)),
        .init(id: "Black Pine Forest", coordinate: CountyRoads.point(554, 226)),
        .init(id: "Whispering Pines", coordinate: CountyRoads.point(789, 175)),
        .init(id: "Silver Creek Mill", coordinate: CountyRoads.point(921, 207)),
        .init(id: "Eagle's Table", coordinate: CountyRoads.point(236, 344)),
        .init(id: "Ironwood Bridge", coordinate: CountyRoads.point(368, 263)),
        .init(id: "Dead Man's Pass", coordinate: CountyRoads.point(754, 255)),
        .init(id: "Pine Ridge", coordinate: CountyRoads.point(497, 259)),
        .init(id: "Skywatch Peak", coordinate: CountyRoads.point(588, 299)),
        .init(id: "Coyote Springs", coordinate: CountyRoads.point(693, 291)),
        .init(id: "Thunderfalls", coordinate: CountyRoads.point(948, 264)),
        .init(id: "Raven Bluff", coordinate: CountyRoads.point(1101, 332)),
        .init(id: "Northpass", coordinate: CountyRoads.point(158, 382)),
        .init(id: "Dry Crossing", coordinate: CountyRoads.point(341, 370)),
        .init(id: "Grandview Falls", coordinate: CountyRoads.point(455, 387)),
        .init(id: "Red Creek", coordinate: CountyRoads.point(576, 361)),
        .init(id: "Stoneford", coordinate: CountyRoads.point(784, 361)),
        .init(id: "Pine Creek Sawmill", coordinate: CountyRoads.point(867, 409)),
        .init(id: "Ash Creek", coordinate: CountyRoads.point(172, 444)),
        .init(id: "Crossroads Station", coordinate: CountyRoads.point(149, 509)),
        .init(id: "Buffalo Hollow", coordinate: CountyRoads.point(305, 509)),
        .init(id: "Lone Oak", coordinate: CountyRoads.point(413, 491)),
        .init(id: "Harvest Hill Farm", coordinate: CountyRoads.point(484, 511)),
        .init(id: "Widow's Lake", coordinate: CountyRoads.point(608, 504)),
        .init(id: "Saint Matthew Church", coordinate: CountyRoads.point(806, 477)),
        .init(id: "Broken Wheel Station", coordinate: CountyRoads.point(1035, 480)),
        .init(id: "Devil's Cut", coordinate: CountyRoads.point(1126, 543)),
        .init(id: "Blackwater Marsh", coordinate: CountyRoads.point(209, 649)),
        .init(id: "Buffalo Plains", coordinate: CountyRoads.point(356, 584)),
        .init(id: "Old Copper Mine", coordinate: CountyRoads.point(904, 581)),
        .init(id: "Dunston", coordinate: CountyRoads.point(577, 611)),
        .init(id: "Heron Marsh", coordinate: CountyRoads.point(801, 630)),
        .init(id: "Whisper Canyon", coordinate: CountyRoads.point(950, 635)),
        .init(id: "Camp Liberty", coordinate: CountyRoads.point(748, 706)),
        .init(id: "The Red Stones", coordinate: CountyRoads.point(461, 663)),
        .init(id: "Mustang Range", coordinate: CountyRoads.point(944, 710)),
        .init(id: "Terre Occidentali", coordinate: CountyRoads.point(99, 500), isExpansionLocked: true),
        .init(id: "Riverport Landing", coordinate: CountyRoads.point(335, 779)),
        .init(id: "The Last Mile", coordinate: CountyRoads.point(553, 798)),
        .init(id: "High Prairie Reserve", coordinate: CountyRoads.point(775, 805)),
        .init(id: "Radura del bosco", coordinate: CountyRoads.point(660, 485))
    ]
}

struct TravelState: Codable, Equatable {
    private(set) var position = CountyRoads.point(660, 485)
    private(set) var destinationID: String?
    private(set) var locationID: String? = "Radura del bosco"
    private(set) var journal: Journey?
    private(set) var recentStories: [Int]?
    private(set) var pastJourneys: [Journey]?
    private(set) var unlockedMarkerIDs: [String]?

    var books: [Journey] {
        let current = [journal].compactMap { $0 }.filter { $0.chapter > 0 }
        return current + (pastJourneys ?? []).reversed()
    }

    private mutating func archive() {
        guard let journal, journal.chapter > 0 else { return }
        pastJourneys = Array(((pastJourneys ?? []) + [journal]).suffix(20))
    }

    private mutating func revealNextMarker(after markerID: String) {
        let revealed = unlockedMarkerIDs ?? ["Radura del bosco", "Widow's Lake"]
        guard let source = TravelMapMarker.all.first(where: { $0.id == markerID }) else { return }
        let knownIDs = Set(revealed)
        let next = TravelMapMarker.all
            .filter { !$0.isExpansionLocked && !knownIDs.contains($0.id) }
            .min { lhs, rhs in
                let leftX = lhs.coordinate.x - source.coordinate.x
                let leftY = lhs.coordinate.y - source.coordinate.y
                let rightX = rhs.coordinate.x - source.coordinate.x
                let rightY = rhs.coordinate.y - source.coordinate.y
                return leftX * leftX + leftY * leftY < rightX * rightX + rightY * rightY
            }
        unlockedMarkerIDs = next.map { revealed + [$0.id] } ?? revealed
    }

    static let kilometersPerHour = 8.0

    static func openingJourney() -> TravelState {
        var state = TravelState()
        state.position = CountyRoads.point(640, 450)
        state.locationID = nil
        state.unlockedMarkerIDs = ["Radura del bosco"]
        state.plan("Radura del bosco")
        return state
    }

    mutating func unlockOpeningQuestDestinations() {
        var markers = unlockedMarkerIDs ?? visibleMarkers.filter { !$0.isExpansionLocked }.map(\.id)
        for id in ["Pine Ridge", "Dunston"] where !markers.contains(id) {
            markers.append(id)
        }
        unlockedMarkerIDs = markers
    }

    mutating func finishMapTutorial() {
        let clearing = "Radura del bosco"
        if locationID == clearing {
            // La meta di prova non deve restare attiva quando siamo già sul posto.
            plan(nil)
        } else {
            var unlocked = unlockedMarkerIDs ?? visibleMarkers.filter { !$0.isExpansionLocked }.map(\.id)
            if !unlocked.contains(clearing) { unlocked.append(clearing) }
            unlockedMarkerIDs = unlocked
            plan(clearing)
        }
    }

    var visibleMarkers: [TravelMapMarker] {
        let unlocked = Set(unlockedMarkerIDs ?? ["Radura del bosco", "Widow's Lake"])
        return TravelMapMarker.all.filter { unlocked.contains($0.id) || $0.isExpansionLocked }
    }

    var destination: TravelMapMarker? {
        visibleMarkers.first { $0.id == destinationID && !$0.isExpansionLocked }
    }

    var arrival: String? {
        guard destinationID == nil, let journal, journal.finished, journal.goal == locationID else { return nil }
        return locationID
    }

    func route(to point: CGPoint) -> [CGPoint] {
        if let journal, !journal.finished, journal.goal == destinationID, journal.path.last == point {
            // Una rotta già in corso conserva i tempi e il tracciato scelti alla partenza.
            return CountyRoads.route(from: position, to: point, ferry: CountyRoads.usesFerry(journal.path))
        }
        return CountyRoads.route(from: position, to: point)
    }

    func kilometers(to point: CGPoint) -> Double {
        CountyRoads.length(route(to: point))
    }

    func minutes(to point: CGPoint) -> Int {
        if let journal, !journal.finished, journal.path.last == point {
            return journal.minutes - journal.elapsed
        }
        return Int(ceil(kilometers(to: point) * 60 / Self.kilometersPerHour))
    }

    static func duration(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes) min" }
        let remainder = minutes % 60
        return "\(minutes / 60) h" + (remainder == 0 ? "" : " \(remainder) min")
    }

    mutating func plan(_ id: String?) {
        guard let id else {
            archive()
            destinationID = nil
            journal = nil
            return
        }
        guard let marker = visibleMarkers.first(where: { $0.id == id }),
            !marker.isExpansionLocked, marker.coordinate != position else { return }
        if destinationID == id, journal != nil { return }
        let path = route(to: marker.coordinate)
        guard path.count > 1 else { return }
        archive()
        journal = Journey(goal: id, path: path, recent: recentStories ?? [])
        destinationID = id
    }

    /// Recupera anche una meta pianificata prima dell’introduzione del diario.
    mutating func restoreRoute() {
        if let locationID, let marker = TravelMapMarker.all.first(where: { $0.id == locationID }) {
            position = marker.coordinate
        }
        if unlockedMarkerIDs == nil {
            var restored = ["Widow's Lake"]
            if let locationID, TravelMapMarker.all.contains(where: { $0.id == locationID && !$0.isExpansionLocked }) {
                restored.append(locationID)
            }
            if let destinationID, journal != nil,
                TravelMapMarker.all.contains(where: { $0.id == destinationID && !$0.isExpansionLocked }) {
                restored.append(destinationID)
            }
            unlockedMarkerIDs = Array(Set(restored))
        }
        if var book = journal {
            var seen = Set(recentStories ?? [])
            var currentEncounter: [Int: Int] = [:]
            if book.waitingForChoice, let id = book.eventID(at: book.chapter) {
                seen.insert(id)
                if book.events == nil { currentEncounter[book.chapter] = id }
            }
            if book.events == nil {
                book.scheduleUnseenEvents(avoiding: seen, keeping: currentEncounter)
                journal = book
            }
            recentStories = Array(seen)
        }
        if journal == nil, let destinationID {
            self.destinationID = nil
            plan(destinationID)
        }
    }

    private mutating func rememberStory(_ id: Int) {
        var seen = recentStories ?? []
        guard !seen.contains(id) else { return }
        seen.append(id)
        recentStories = seen
    }

    mutating func appendPage(_ page: String, illustration: TravelArtwork) {
        let index = journal?.pages?.count ?? 0
        if journal?.illustrations == nil { journal?.illustrations = [:] }
        journal?.illustrations?[index] = illustration
        if journal?.pages == nil { journal?.pages = [] }
        journal?.pages?.append(page)
    }

    mutating func pause(at point: JourneyResumePoint) throws {
        guard journal?.id == point.journeyID, journal?.finished == false else {
            throw CampWorldInteractionError.objectNotAvailable
        }
        journal?.resumePoint = point
    }

    func advancing(chapter: Int, step: JourneyStep) -> (state: TravelState, minutes: Int)? {
        guard var book = journal, !book.finished, book.chapter == chapter, destination?.id == book.goal else { return nil }
        book.resumePoint = nil
        var next = self
        let previous = book.elapsed
        let linger: Bool
        switch step {
        case .advance(let count):
            guard !book.waitingForChoice, count > 0 else { return nil }
            // Anche il viaggio rapido si ferma prima di ogni scelta.
            let delta = min(count, book.chapterEnd - book.elapsed)
            book.minutesInChapter = (book.minutesInChapter ?? 0) + delta
            if book.elapsed < book.chapterEnd || book.isEncounter {
                if book.waitingForChoice, let id = book.eventID(at: book.chapter) {
                    next.rememberStory(id)
                }
                next.journal = book
                next.position = CountyRoads.position(on: book.path, fraction: book.progress)
                next.locationID = nil
                return (next, delta)
            }
            linger = false
        case .choice(let explore):
            guard book.waitingForChoice else { return nil }
            linger = explore
        }
        book.minutesInChapter = nil
        if book.isEncounter {
            let id = book.storyID
            next.rememberStory(id)
            book.lingered = linger || book.lingered == true
            if linger {
                book.followed = (book.followed ?? []) + [id]
            }
        }
        book.chapter += 1
        next.journal = book
        next.position = CountyRoads.position(on: book.path, fraction: book.progress)
        next.locationID = book.finished ? book.goal : nil
        if book.finished {
            next.position = book.path.last ?? next.position
            next.destinationID = nil
            next.revealNextMarker(after: book.goal)
        }
        return (next, book.elapsed - previous + (linger && journal?.isEncounter == true ? 15 : 0))
    }
}

struct JourneyResumePoint: Codable, Equatable {
    let journeyID: UUID
    let partialMinute: Double
    let discovery: Bool
}

struct Journey: Codable, Equatable, Identifiable {
    var id = UUID()
    let goal: String
    let path: [CGPoint]
    let minutes: Int
    let chapters: Int
    var chapter = 0
    var minutesInChapter: Int?
    var resumePoint: JourneyResumePoint?
    var lingered: Bool?
    var pages: [String]?
    var illustrations: [Int: TravelArtwork]?

    var events: [Int: Int]?
    var followed: [Int]?

    init(goal: String, path: [CGPoint], recent: [Int] = []) {
        self.goal = goal
        self.path = path
        minutes = max(1, Int(ceil(CountyRoads.length(path) * 60 / TravelState.kilometersPerHour)))
        chapters = min(minutes, max(1, (minutes + 29) / 30))
        var history = Set(recent)
        var schedule: [Int: Int] = [:]
        if chapters >= 3 {
            let count = min(4, max(1, (minutes + 119) / 120))
            for segment in 0..<count {
                let lower = max(1, segment * chapters / count + 1)
                let upper = min(chapters - 2, (segment + 1) * chapters / count - 1)
                let crossing = CountyRoads.crossing(on: path)
                let total = chapters
                let candidates = (lower...max(lower, upper)).filter { i in
                    crossing?.contains((Double(i) + 0.5) / Double(total)) != true
                        && crossing?.contains(Double(i + 1) / Double(total)) != true
                }
                let options = candidates.compactMap { index -> (Int, Int)? in
                    let point = CountyRoads.position(on: path, fraction: Double(index + 1) / Double(chapters))
                    let terrain = TrailLandscape(at: point)
                    let base = terrain.rawValue * 6
                    let pool = Array(base..<(base + 6)) + terrain.additionalStories
                    guard let storyID = pool.filter({ !history.contains($0) }).randomElement() else { return nil }
                    return (index, storyID)
                }
                guard let (index, selected) = options.randomElement() else { continue }
                schedule[index] = selected
                history.insert(selected)
            }
        }
        events = schedule
    }

    mutating func scheduleUnseenEvents(avoiding previous: Set<Int>, keeping existing: [Int: Int] = [:]) {
        var seen = previous
        var schedule = existing
        for id in existing.values { seen.insert(id) }
        guard chapters >= 3 else {
            events = schedule
            return
        }

        let count = min(4, max(1, (minutes + 119) / 120))
        for segment in 0..<count {
            let lower = max(chapter, max(1, segment * chapters / count + 1))
            let upper = min(chapters - 2, (segment + 1) * chapters / count - 1)
            guard lower <= upper else { continue }
            let crossing = CountyRoads.crossing(on: path)
            let candidates = (lower...upper).filter { index in
                schedule[index] == nil
                    && crossing?.contains((Double(index) + 0.5) / Double(chapters)) != true
                    && crossing?.contains(Double(index + 1) / Double(chapters)) != true
            }
            let options = candidates.compactMap { index -> (Int, Int)? in
                let point = CountyRoads.position(on: path, fraction: Double(index + 1) / Double(chapters))
                let terrain = TrailLandscape(at: point)
                let pool = Array((terrain.rawValue * 6)..<(terrain.rawValue * 6 + 6)) + terrain.additionalStories
                guard let storyID = pool.filter({ !seen.contains($0) }).randomElement() else { return nil }
                return (index, storyID)
            }
            guard let (index, selected) = options.randomElement() else { continue }
            schedule[index] = selected
            seen.insert(selected)
        }
        events = schedule
    }

    var minutesToBoundary: Int { finished ? 0 : max(0, chapterEnd - elapsed) }

    var nextEncounter: Int? {
        guard !finished else { return nil }
        return (chapter..<chapters).first { eventID(at: $0) != nil }
    }

    var minutesToDecision: Int {
        let end = nextEncounter.map { minutes * ($0 + 1) / chapters } ?? minutes
        return max(0, end - elapsed)
    }

    // Ogni tappa dura sette secondi reali; distanze e ore di gioco restano invariate.
    var minutesPerSecond: Double {
        max(0.1, Double(chapterEnd - minutes * chapter / chapters) / 7)
    }

    var finished: Bool { chapter >= chapters }
    var progress: Double { Double(elapsed) / Double(minutes) }
    var elapsed: Int { minutes * chapter / chapters + (minutesInChapter ?? 0) }
    var chapterEnd: Int { minutes * (chapter + 1) / chapters }
    var waitingForChoice: Bool { isEncounter && elapsed >= chapterEnd }
    func ferryStage(at index: Int) -> Int? {
        guard index < chapters, let crossing = CountyRoads.crossing(on: path) else { return nil }
        let midpoint = (Double(index) + 0.5) / Double(chapters)
        guard crossing.contains(midpoint) else { return nil }
        return min(4, Int(5 * (midpoint - crossing.lowerBound) / (crossing.upperBound - crossing.lowerBound)))
    }

    var travelMode: String { CountyRoads.usesFerry(path) ? "a cavallo e in traghetto" : "a cavallo" }

    var aboardFerry: Bool { ferryStage(at: chapter) != nil }

    func eventID(at index: Int) -> Int? {
        if ferryStage(at: index) != nil { return nil }
        if let events { return events[index] }
        guard chapters >= 3, index == chapters / 2 else { return nil }
        return TrailLandscape(at: encounterPoint).rawValue * 6
    }

    var isEncounter: Bool { eventID(at: chapter) != nil }
    var storyID: Int { eventID(at: chapter) ?? landscape.rawValue * 6 }
    var lastDiscovery: Int? { followed?.last ?? (lingered == true ? eventID(at: chapters / 2) : nil) }
    var extraMinutes: Int { (followed?.count ?? (lingered == true ? 1 : 0)) * 15 }
    var encounterPoint: CGPoint {
        CountyRoads.position(on: path, fraction: (Double(chapters / 2) + 0.5) / Double(chapters))
    }
    var landscape: TrailLandscape {
        TrailLandscape(at: CountyRoads.position(on: path, fraction: (Double(chapter) + 0.5) / Double(chapters)))
    }
}

enum JourneyStep {
    case advance(Int)
    case choice(Bool)
}

enum TravelAction {
    case plan(String?)
    case pause(JourneyResumePoint)
    case ride(Int, JourneyStep)
    case rest
    case drink
}
