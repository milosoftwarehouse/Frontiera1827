import Foundation

/// Rappresenta le fasi della battuta di caccia, dalle tracce al riepilogo.
struct HuntingExpedition {
    enum Phase { case loading, lodge, preparation, tracking, approach, aim, result }
    enum Habitat: String, CaseIterable, Identifiable {
        case meadow = "Radura"
        case ridge = "Crinale"
        case marsh = "Palude"

        var id: String { rawValue }
        var bonus: Int {
            switch self {
            case .meadow: 100
            case .ridge: 175
            case .marsh: 225
            }
        }
    }

    enum Challenge: String, CaseIterable {
        case stealth = "Arriva a 25 m con allerta sotto il 25%"
        case distance = "Colpisci da almeno 50 m"
        case focus = "Colpisci senza trattenere il fiato"
        case bullseye = "Ottieni un centro perfetto"

        func achieved(in hunt: HuntingExpedition, accuracy: Double) -> Bool {
            switch self {
            case .stealth: hunt.approach >= 1 && hunt.alarm < 0.25
            case .distance: hunt.distance >= 50
            case .focus: !hunt.usedBreath
            case .bullseye: accuracy > 0.7
            }
        }
    }

    var challenge = Challenge.stealth
    var challengesWon = 0
    var distance: Int { Int(70 - approach * 45) }
    var fired = false
    var phase = Phase.loading
    var habitat = Habitat.meadow
    var prepared = false
    var kit = HuntingKit()
    var trail = DeerTrail()
    var trailFound = false
    var quarry = Quarry.deer

    enum Quarry { case deer, hare }

    var attempts: Int { quarry == .hare ? 3 : 1 }
    var outOfRounds = false
    var finished: Bool { phase == .result && (outOfRounds || completed >= attempts) }

    mutating func prepare() {
        guard phase == .lodge, !prepared else { return }
        kit = HuntingKit()
        phase = .preparation
    }

    mutating func pack(_ item: HuntingKit.Item) {
        guard phase == .preparation else { return }
        kit.pack(item)
        if kit.complete {
            prepared = true
            phase = .lodge
        }
    }

    mutating func depart(for animal: Quarry) {
        guard phase == .lodge, prepared else { return }
        quarry = animal
        if animal == .deer {
            phase = .tracking
        } else {
            begin(.ridge)
        }
    }

    mutating func follow(_ choice: String, roll: Int = .random(in: 0..<100)) {
        guard phase == .tracking, trail.answer(choice), trail.complete else { return }
        if roll < trail.chance {
            trailFound = true
            begin(Bool.random() ? .meadow : .marsh)
        } else {
            resolve(hit: false, note: "La pista si interrompe nel bosco. Indizi corretti: \(trail.score) su 3.")
            outcome = "Nessun avvistamento"
        }
    }

    mutating func nextHare() {
        guard phase == .result, quarry == .hare, !finished else { return }
        begin(.ridge)
    }
    var completed = 0
    var hits = 0
    var meat = 0
    var points = 0
    var streak = 0
    var bestStreak = 0
    var time = 0.0
    var motion = 0.0
    var approach = 0.0
    var alarm = 0.0
    var breath = 0.0
    var usedBreath = false
    var cursor = CGPoint(x: 0.5, y: 0.43)
    var outcome = ""
    var explanation = ""
    var gained = 0
    var offset = 0.0
    var direction = 1.0
    var cycle = 4.4
    var rabbit: Bool { quarry == .hare }
    var animal: String { rabbit ? "Lepre" : "Cervo" }
    var difficulty: Double { min(1, Double(completed) / 5) }
    var active: Bool { phase == .approach || phase == .aim }
    var watchTime: Double { time.truncatingRemainder(dividingBy: cycle) }
    var wary: Bool { watchTime > cycle * 0.61 }
    var warning: Bool { !wary && watchTime > cycle * 0.61 - 0.55 }
    var remaining: Double { max(0, (phase == .approach ? 23 : 14) - 3 * difficulty - time) }
    var wind: Double {
        let strength = habitat == .marsh ? 22.0 : rabbit ? 9.0 : 6.0
        return strength * (0.65 * sin(motion * 1.3 + offset) + direction * 0.35)
    }

    private mutating func begin(_ choice: Habitat) {
        if completed > 0 {
            challenge = Challenge.allCases.filter { $0 != challenge }.randomElement() ?? .stealth
        }
        fired = false
        habitat = choice
        phase = .approach
        time = 0
        motion = 0
        approach = 0
        alarm = 0
        breath = 0
        usedBreath = false
        cursor = CGPoint(x: 0.5, y: 0.43)
        offset = .random(in: 0...6.28)
        direction = Bool.random() ? 1 : -1
        cycle = Double.random(in: 3.6...4.8) - difficulty * 0.5
    }

    mutating func advance(_ dt: Double, walking: Bool) {
        guard active else { return }
        time += dt
        motion += dt * (breath > 0 ? 0.32 : 1)
        breath = max(0, breath - dt)
        if remaining <= 0 {
            resolve(hit: false, note: "Hai perso la pista. Prova a muoverti prima.")
        } else if phase == .approach {
            if walking {
                alarm = min(1, alarm + dt * (wary ? 1.05 + difficulty * 0.35 : 0.025))
                approach = min(1, approach + dt / (4.5 + difficulty * 1.5))
            } else {
                alarm = max(0, alarm - dt * 0.19)
            }
            if alarm >= 1 {
                resolve(hit: false, note: "Ti ha sentito. Fermati appena alza la testa.")
            } else if approach >= 1 {
                takeAim()
            }
        }
    }

    mutating func takeAim() {
        guard phase == .approach else { return }
        phase = .aim
        time = 0
    }

    mutating func steady() {
        guard phase == .aim, !usedBreath else { return }
        usedBreath = true
        breath = 3
    }

    var targetDirection: Double {
        let pace = motion * (rabbit ? 1.05 : 0.64) * (1 + difficulty * 0.38) + offset
        return cos(pace + (rabbit ? 0.38 : 0.21) * sin(pace * 2)) * direction < 0 ? -1 : 1
    }

    func target(in size: CGSize) -> CGPoint {
        let pace = motion * (rabbit ? 1.05 : 0.64) * (1 + difficulty * 0.38) + offset
        let travel = pace + (rabbit ? 0.38 : 0.21) * sin(pace * 2)
        let hop = rabbit ? max(0, sin(pace * 5)) * 0.046 : 0
        return CGPoint(
            x: size.width * (0.5 + direction * 0.29 * sin(travel)),
            y: size.height * (0.62 + 0.035 * cos(pace * 1.6) - hop))
    }

    func radius(in size: CGSize) -> Double {
        let scale = min(1.35, min(size.width / 365, size.height / 290))
        return (rabbit ? 17 : 26) * (0.68 + approach * 0.55) * scale
    }

    func sight(in size: CGSize) -> CGPoint {
        let sway = breath > 0 ? 0.12 : 1.0
        return CGPoint(
            x: cursor.x * size.width + (wind + 5 * sin(time * 2.8)) * sway,
            y: cursor.y * size.height + 8 * cos(time * 2.3) * sway)
    }

    func shotDistance(in size: CGSize) -> Double {
        guard size.width > 0, size.height > 0 else { return .infinity }
        let aim = sight(in: size)
        let prey = target(in: size)
        return hypot(aim.x - prey.x, (aim.y - prey.y) * 1.4) / radius(in: size)
    }

    mutating func fire(in size: CGSize) {
        guard phase == .aim, size.width > 0, size.height > 0 else { return }
        fired = true
        let aim = sight(in: size)
        let prey = target(in: size)
        let dx = aim.x - prey.x
        let dy = aim.y - prey.y
        let distance = shotDistance(in: size)
        let miss =
            abs(dx) > abs(dy)
            ? (dx > 0 ? "Troppo a destra" : "Troppo a sinistra")
            : (dy > 0 ? "Troppo in basso" : "Troppo in alto")
        resolve(hit: distance <= 1, note: distance <= 1 ? "Centro" : miss, accuracy: max(0, 1 - distance))
    }

    private mutating func resolve(hit: Bool, note: String, accuracy: Double = 0) {
        completed += 1
        phase = .result
        gained = 0
        if hit {
            hits += 1
            streak += 1
            bestStreak = max(streak, bestStreak)
            let yield = rabbit ? 1 : 3
            meat += yield
            let precision = Int(accuracy * 100)
            gained = habitat.bonus + precision + Int((1 - approach) * 80) + min(5, streak - 1) * 25
            let bonus = challenge.achieved(in: self, accuracy: accuracy)
            if bonus {
                gained += 125
                challengesWon += 1
            }
            points += gained
            outcome = accuracy > 0.7 ? "Centro perfetto" : "Preda presa"
            explanation = "Precisione +\(precision) · Serie ×\(streak)" + " · Carne +\(yield)"
            if bonus { explanation += "\nSfida completata · +125 punti" }
        } else {
            streak = 0
            outcome = "Preda fuggita"
            explanation = note
        }
    }
}

