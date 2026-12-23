import Foundation

/// La raccolta e la spaccatura hanno progressi separati. Solo il risultato finale modifica la catasta.
struct WoodcuttingGame {
    enum Mode { case forest, camp }
    enum Phase { case loading, search, trim, split, reward, summary }
    enum Find: String, CaseIterable, Identifiable {
        case branch, left, right, bottom
        var id: String { rawValue }
    }

    let mode: Mode
    private(set) var phase: Phase = .loading
    private(set) var found: Set<Find> = []
    private(set) var hits = 0
    private(set) var misses = 0
    private(set) var feedback = ""
    private(set) var aim: Double?
    private(set) var target = Double.random(in: 0.41...0.59)

    var leaves: Int { found.subtracting([.branch]).count }
    var ready: Bool { found.count == Find.allCases.count }
    var fromLeft: Bool { hits.isMultiple(of: 2) }
    var required: Int { mode == .forest ? 4 : 3 }
    var tolerance: Double { min(0.23, 0.105 + Double(misses) * 0.025) }
    var powerTarget: Double { [0.57, 0.74, 0.63][min(hits, 2)] }

    mutating func start() {
        guard phase == .loading else { return }
        phase = mode == .forest ? .search : .split
    }

    mutating func collect(_ item: Find) {
        guard phase == .search, found.insert(item).inserted else { return }
        feedback = item == .branch ? "Il ramo è asciutto e adatto al taglio." : "Foglie asciutte raccolte · \(leaves)/3"
    }

    mutating func startCutting() {
        guard phase == .search, ready else { return }
        phase = .trim
        feedback = ""
    }

    // Le coordinate normalizzate rendono il gesto indipendente dalle dimensioni dello schermo.
    mutating func trim(from start: CGPoint, to end: CGPoint) {
        guard phase == .trim else { return }
        let dx = end.x - start.x
        let dy = end.y - start.y
        guard dy > 0.15, start.y < 0.48, end.y > 0.52, (fromLeft ? dx : -dx) > 0.09 else {
            miss("Segui la freccia con un gesto diagonale verso il basso.")
            return
        }
        let crossing = start.x + dx * (0.5 - start.y) / dy
        guard abs(crossing - 0.5) <= tolerance + 0.06 else {
            miss("Passa per il centro della tacca.")
            return
        }
        hit()
    }

    mutating func align(at position: Double) {
        guard phase == .split, aim == nil else { return }
        guard abs(position - target) <= tolerance else {
            miss("Fuori vena. Tocca quando la linea entra nella fascia dorata.")
            return
        }
        aim = position
        feedback = "Mira fissata. Ora dosa la forza."
    }

    mutating func strike(power: Double) {
        guard phase == .split, aim != nil else { return }
        guard abs(power - powerTarget) <= tolerance else {
            miss(power < powerTarget ? "Colpo debole. Riprova con più forza." : "Troppa forza. Anticipa il colpo.")
            return
        }
        aim = nil
        hit()
    }

    private mutating func miss(_ text: String) {
        misses += 1
        feedback = text
    }

    private mutating func hit() {
        hits += 1
        feedback = mode == .forest ? "La tacca si approfondisce." : "La fenditura si allunga."
        if hits == required { phase = .reward }
    }

    mutating func confirmReward() {
        guard phase == .reward else { return }
        phase = .summary
    }
}
