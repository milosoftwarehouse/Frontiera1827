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
        .init(id: "High Prairie Reserve", coordinate: CountyRoads.point(775, 805))
    ]
}

struct TravelState: Codable, Equatable {
    private(set) var position = CGPoint(x: 0.50, y: 0.52)
    private(set) var destinationID: String?
    private(set) var locationID: String? = "Radura del bosco"
    private(set) var journal: Journey?
    private(set) var recentStories: [Int]?
    private(set) var pastJourneys: [Journey]?

    var books: [Journey] {
        let current = [journal].compactMap { $0 }.filter { $0.chapter > 0 }
        return current + (pastJourneys ?? []).reversed()
    }

    private mutating func archive() {
        guard let journal, journal.chapter > 0 else { return }
        pastJourneys = Array(((pastJourneys ?? []) + [journal]).suffix(20))
    }

    static let kilometersPerHour = 8.0

    var destination: TravelMapMarker? {
        TravelMapMarker.all.first { $0.id == destinationID && !$0.isExpansionLocked }
    }

    var arrival: String? {
        guard destinationID == nil, let journal, journal.finished, journal.goal == locationID else { return nil }
        return locationID
    }

    func kilometers(to point: CGPoint) -> Double {
        CountyRoads.length(CountyRoads.route(from: position, to: point))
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
        guard let marker = TravelMapMarker.all.first(where: { $0.id == id }),
            !marker.isExpansionLocked, marker.coordinate != position else { return }
        if destinationID == id, journal != nil { return }
        let path = CountyRoads.route(from: position, to: marker.coordinate)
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
        if journal == nil, let destinationID {
            self.destinationID = nil
            plan(destinationID)
        }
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
        case .minute:
            guard !book.waitingForChoice else { return nil }
            book.minutesInChapter = (book.minutesInChapter ?? 0) + 1
            if book.elapsed < book.chapterEnd || book.isEncounter {
                next.journal = book
                next.position = CountyRoads.position(on: book.path, fraction: book.progress)
                next.locationID = nil
                return (next, 1)
            }
            linger = false
        case .choice(let explore):
            guard book.waitingForChoice else { return nil }
            linger = explore
        }
        book.minutesInChapter = nil
        if book.isEncounter {
            let id = book.storyID
            next.recentStories = ((recentStories ?? []).filter { $0 != id }) + [id]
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
        chapters = min(minutes, max(3, (minutes + 14) / 15))
        var history = recent
        var schedule: [Int: Int] = [:]
        if chapters >= 3 {
            let count = max(1, chapters / 3)
            for segment in 0..<count {
                let lower = max(1, segment * chapters / count + 1)
                let upper = min(chapters - 2, (segment + 1) * chapters / count - 1)
                let index = Int.random(in: lower...max(lower, upper))
                let point = CountyRoads.position(on: path, fraction: (Double(index) + 0.5) / Double(chapters))
                let terrain = TrailLandscape(at: point)
                let base = terrain.rawValue * 6
                let pool = Array(base..<(base + 6)) + terrain.additionalStories
                let unseen = pool.filter { !history.contains($0) }
                let selected = unseen.randomElement() ?? history.first(where: { pool.contains($0) }) ?? base
                schedule[index] = selected
                history.removeAll { $0 == selected }
                history.append(selected)
            }
        }
        events = schedule
    }

    // La durata prevista a cavallo è proporzionale alla distanza iniziale.
    // Mantieni almeno 20 secondi di lettura per capitolo, salvo le tratte brevissime.
    var travelRate: Double {
        let distanceRate = WorldClock.standardRate + min(30, Double(minutes) / 12)
        let chapterMinutes = chapterEnd - minutes * chapter / chapters
        return min(distanceRate, max(WorldClock.standardRate, Double(chapterMinutes) * 3))
    }

    var finished: Bool { chapter >= chapters }
    var progress: Double { Double(elapsed) / Double(minutes) }
    var elapsed: Int { minutes * chapter / chapters + (minutesInChapter ?? 0) }
    var chapterEnd: Int { minutes * (chapter + 1) / chapters }
    var waitingForChoice: Bool { isEncounter && elapsed >= chapterEnd }
    func eventID(at index: Int) -> Int? {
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
    case minute
    case choice(Bool)
}

enum TravelAction {
    case plan(String?)
    case pause(JourneyResumePoint)
    case ride(Int, JourneyStep)
    case rest
    case drink
}
