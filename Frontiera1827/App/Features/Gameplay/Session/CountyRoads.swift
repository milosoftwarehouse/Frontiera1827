import Foundation
import CoreGraphics

/// Tracciati rilevati su CountyMapGenerated ridotta a 1320 × 932.
/// I vertici condivisi sono gli unici incroci percorribili.
enum CountyRoads {
    static func point(_ x: Int, _ y: Int) -> CGPoint {
        CGPoint(x: Double(x) / 1320, y: Double(y) / 932)
    }

    static func distance(_ a: CGPoint, _ b: CGPoint) -> Double {
        hypot(Double(a.x - b.x) * 120 / 0.935, Double(a.y - b.y) * 104 / 0.967)
    }

    static func length(_ path: [CGPoint]) -> Double {
        zip(path, path.dropFirst()).reduce(0) { $0 + distance($1.0, $1.1) }
    }

    private struct Network {
        var points: [CGPoint] = []
        var neighbors: [[Int]] = []

        mutating func add(_ point: CGPoint) -> Int {
            if let index = points.firstIndex(of: point) { return index }
            points.append(point)
            neighbors.append([])
            return points.count - 1
        }

        mutating func connect(_ a: Int, _ b: Int) {
            guard a != b else { return }
            neighbors[a].append(b)
            neighbors[b].append(a)
        }

        // Una sosta può trovarsi fra due incroci. Ricollegala a entrambe le direzioni.
        mutating func insert(_ p: CGPoint) -> Int {
            if let index = points.firstIndex(of: p) { return index }
            var best = Double.infinity
            var edge = (0, 0)
            var foot = p
            for a in points.indices {
                for b in neighbors[a] where b > a {
                    let u = points[a], v = points[b]
                    let dx = v.x - u.x, dy = v.y - u.y
                    let t = min(1, max(0, ((p.x - u.x) * dx + (p.y - u.y) * dy) / (dx * dx + dy * dy)))
                    let projected = CGPoint(x: u.x + t * dx, y: u.y + t * dy)
                    let d = distance(p, projected)
                    if d < best {
                        best = d
                        edge = (a, b)
                        foot = projected
                    }
                }
            }
            let junction = add(best < 0.000001 ? p : foot)
            connect(junction, edge.0)
            connect(junction, edge.1)
            let start = add(p)
            connect(start, junction)
            return start
        }
    }

    private static let roads: Network = {
        var graph = Network()
        let paths: [[(Int, Int)]] = [
            // Valichi settentrionali e strada del forte
            [(310,176),(350,174),(405,154),(430,150),(467,137),(510,128),(555,142),(592,145),(618,122),(655,106),(686,81),(705,91),(724,120),(736,127)],
            [(430,150),(455,192),(477,209),(510,217),(536,210),(559,194),(575,169),(592,145)],
            [(592,145),(644,141),(691,145),(736,127),(744,153),(770,167),(789,175),(824,160),(860,145),(882,150),(910,134)],
            [(789,175),(807,133),(833,110),(874,93),(910,134),(924,163),(950,137),(971,107),(1007,122)],
            [(924,163),(921,207),(933,237),(948,264)],
            [(789,175),(794,195),(785,223),(754,255),(750,291),(757,314),(775,332),(784,361)],
            [(794,195),(836,212),(886,228),(915,234),(933,237)],
            [(948,264),(976,246),(993,211),(1019,176),(1007,149),(1007,122)],
            // Bassopiano di Red Creek e attraversamenti del fiume
            [(310,176),(339,187),(357,214),(368,263),(402,268),(442,259),(462,244),(497,259),(519,269),(537,282),(544,305),(570,334),(576,361)],
            [(368,263),(364,299),(348,326),(341,370),(374,363),(409,365),(455,387),(499,390),(542,370),(576,361),(621,373),(659,389),(692,387),(733,368),(784,361)],
            [(341,370),(310,376),(272,384),(235,380),(194,383),(158,382),(166,414),(172,444),(153,475),(149,509)],
            [(236,344),(216,356),(194,383)],
            [(172,444),(211,427),(245,394),(272,384)],
            [(341,370),(340,414),(335,453),(311,470),(305,509)],
            [(409,365),(426,330),(437,310),(421,268),(442,259)],
            [(462,244),(480,227),(510,217)],
            [(575,169),(559,194),(554,226),(565,246),(586,264),(588,299),(579,320),(576,361)],
            [(497,259),(532,256),(565,246)],
            [(586,264),(632,267),(676,271),(702,263),(754,255)],
            [(579,320),(613,310),(632,267)],
            [(702,263),(693,291),(715,319),(731,361),(733,368)],
            [(715,319),(750,327),(775,332)],
            [(784,361),(818,341),(851,327),(892,316),(918,301),(948,264),(1002,280),(1067,289),(1101,332)],
            [(892,316),(947,322),(964,342),(982,372),(1004,390),(1048,359),(1101,332),(1116,369),(1106,400),(1073,428)],
            [(784,361),(827,370),(854,385),(867,409),(897,435),(936,437),(965,408),(1004,390),(1031,414),(1073,428),(1091,441),(1106,498),(1126,543)],
            [(867,409),(879,383),(912,375),(941,384),(965,408)],
            [(936,437),(966,450),(1012,463),(1035,480),(1073,428)],
            [(1035,480),(1106,498)],
            // Laghi, praterie e strade meridionali
            [(576,361),(569,403),(577,428),(598,449),(608,504),(608,545),(601,562),(581,589),(577,611)],
            [(784,361),(777,391),(758,412),(749,435),(709,444),(672,469),(660,485),(608,504)],
            [(709,444),(700,409),(710,380),(733,368)],
            [(758,412),(798,428),(806,477),(843,492),(877,512),(899,483),(915,453),(897,435)],
            [(709,444),(746,454),(766,475),(753,499),(740,519),(783,545)],
            [(577,611),(623,617),(663,605),(691,601),(711,586),(741,557),(783,545),(824,538),(850,545),(878,588),(904,581)],
            [(783,545),(786,584),(801,608),(801,630),(804,662),(841,687)],
            [(850,545),(877,512),(901,540),(904,581),(932,596),(966,594),(982,565),(1021,550),(1035,480)],
            [(966,594),(950,635),(984,662),(1000,691),(976,717),(944,710)],
            [(1021,550),(1071,589),(1104,564),(1126,543)],
            [(1071,589),(1062,633),(1029,665),(984,662)],
            [(878,588),(905,620),(908,658),(882,677),(841,687),(818,721),(827,767),(864,794),(905,793),(944,710)],
            [(577,611),(545,607),(510,620),(467,640),(461,663)],
            [(467,640),(422,648),(367,659),(324,651),(283,646),(236,632),(210,609),(162,586),(149,551),(149,509)],
            [(367,659),(380,706),(379,737),(335,779)],
            [(380,706),(402,757),(473,767),(519,780),(553,798),(571,750),(590,721),(597,676),(577,611)],
            [(553,798),(573,779),(625,766),(659,727),(713,718),(748,706),(742,672),(698,650),(649,635),(623,617)],
            [(748,706),(768,736),(754,766),(775,805),(820,829),(864,794)],
            [(698,650),(715,623),(711,586)],
            [(149,509),(149,551),(162,586),(195,633),(209,649)],
            [(335,453),(376,466),(413,491),(445,519),(484,511),(508,566),(565,591),(577,611)],
            [(305,509),(353,532),(376,515),(376,466)],
            [(353,532),(342,566),(356,584)],
            [(353,532),(399,545),(448,554),(445,519),(464,453),(499,390)],
            [(448,554),(451,582),(421,605),(367,659)],
            [(484,511),(510,495),(560,485),(608,504)]
        ]
        for path in paths {
            var previous: Int?
            for (x, y) in path {
                let index = graph.add(point(x, y))
                if let previous { graph.connect(previous, index) }
                previous = index
            }
        }
        return graph
    }()

    /// Dijkstra sulla rete della contea, con costi espressi in chilometri.
    private static let westLanding = point(608, 504)
    private static let eastLanding = point(711, 516)

    static func usesFerry(_ path: [CGPoint]) -> Bool {
        path.contains(eastLanding)
    }

    // L’intervallo è ordinato nel verso del viaggio, anche per il ritorno.
    static func crossing(on path: [CGPoint]) -> Range<Double>? {
        guard let east = path.firstIndex(of: eastLanding), let west = path.firstIndex(of: westLanding),
              abs(east - west) == 1 else { return nil }
        let total = length(path)
        let start = length(Array(path.prefix(min(east, west) + 1)))
        return (start / total)..<((start + distance(westLanding, eastLanding)) / total)
    }

    static func route(from start: CGPoint, to end: CGPoint, ferry: Bool = false) -> [CGPoint] {
        var graph = roads
        if ferry {
            let west = graph.add(westLanding)
            let east = graph.add(eastLanding)
            let road = graph.add(point(740, 519))
            graph.connect(west, east)
            graph.connect(east, road)
        }
        let goal = graph.insert(end)
        let source = graph.insert(start)
        var costs = Array(repeating: Double.infinity, count: graph.points.count)
        var previous = Array(repeating: -1, count: costs.count)
        var pending: Set<Int> = [source]
        costs[source] = 0
        while let a = pending.min(by: { costs[$0] == costs[$1] ? $0 < $1 : costs[$0] < costs[$1] }) {
            if a == goal { break }
            pending.remove(a)
            for b in graph.neighbors[a] {
                let cost = costs[a] + distance(graph.points[a], graph.points[b])
                if cost < costs[b] {
                    costs[b] = cost
                    previous[b] = a
                    pending.insert(b)
                }
            }
        }
        guard costs[goal].isFinite else { return [] }
        var index = goal
        var path: [CGPoint] = []
        while index >= 0 {
            path.append(graph.points[index])
            index = previous[index]
        }
        return path.reversed()
    }

    static func position(on path: [CGPoint], fraction: Double) -> CGPoint {
        var left = length(path) * max(0, min(1, fraction))
        for (a, b) in zip(path, path.dropFirst()) {
            let segment = distance(a, b)
            if segment > 0 && left < segment {
                let t = CGFloat(left / segment)
                return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
            }
            left -= segment
        }
        return path.last ?? .zero
    }
}
