import Foundation

/// La sequenza cambia a ogni uscita. Un errore permette di ripassare lo stesso ordine.
struct HuntingKit {
    enum Item: String, CaseIterable, Identifiable {
        case flask = "Otre"
        case rope = "Corda"
        case map = "Mappa"
        case knife = "Coltello"

        var id: String { rawValue }
        var symbol: String {
            switch self {
            case .flask: "drop.fill"
            case .rope: "lasso"
            case .map: "map.fill"
            case .knife: "fork.knife"
            }
        }
    }

    let order = Item.allCases.shuffled()
    var studying = true
    var packed = 0
    var mistake = false
    var complete: Bool { packed == order.count }

    mutating func pack(_ item: Item) {
        guard !studying, !complete else { return }
        if item == order[packed] {
            packed += 1
        } else {
            packed = 0
            mistake = true
            studying = true
        }
    }
}

/// Tre indizi scelti a ogni uscita. Anche una pista ben letta può interrompersi.
struct DeerTrail {
    struct Clue {
        let question: String
        let correct: String
        let options: [String]
        let artwork: String

        init(_ artwork: String, _ question: String, _ correct: String, _ other: String, _ last: String) {
            self.artwork = artwork
            self.question = question
            self.correct = correct
            options = [correct, other, last].shuffled()
        }
    }

    let clues = Array([
        Clue("HuntMarsh", "Ha appena smesso di piovere. Quale pista è la più recente?",
             "Zoccoli dai bordi netti nel fango", "Orme piene d’acqua", "Segni coperti di foglie"),
        Clue("HuntMeadow", "Un bramito arriva da nord. Dove cerchi il passaggio del cervo?",
             "Al margine nord della radura", "Lungo il torrente a sud", "Sulla pietraia a est"),
        Clue("HuntRidge", "Il vento viene da ovest. Da quale lato ti avvicini per non farti fiutare?",
             "Da est, con il vento in faccia", "Da ovest, col vento alle spalle", "Dal crinale sopravento"),
        Clue("HuntingScene", "Tre piste si incrociano sotto gli abeti. Quale segui?",
             "Due impronte affusolate e accostate", "Quattro dita e segni di artigli", "Una fila di grandi zampe palmate"),
        Clue("HuntMeadow", "Un ramo si spezza dietro i cespugli. Come controlli il passaggio?",
             "Mi fermo e ascolto al riparo", "Corro verso il rumore", "Attraverso la radura allo scoperto"),
        Clue("HuntMarsh", "La pista scompare nel guado. Dove riprendi la ricerca?",
             "Nel limo sulla riva opposta", "Sui massi al centro del guado", "Sotto la superficie dell’acqua")
    ].shuffled().prefix(3))

    private(set) var index = 0
    private(set) var score = 0
    var complete: Bool { index == clues.count }
    var current: Clue? { complete ? nil : clues[index] }
    var chance: Int { [0, 10, 35, 75][score] }

    mutating func answer(_ choice: String) -> Bool {
        guard let current, current.options.contains(choice) else { return false }
        if choice == current.correct { score += 1 }
        index += 1
        return true
    }
}
