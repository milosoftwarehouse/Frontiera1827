import Foundation

enum WidowLakePoint: String, CaseIterable, Identifiable {
    case bell, door, post, fishing, reeds, bathing, trail
    case chair, lantern, register, window, exit

    var id: String { rawValue }

    var room: WidowLakeState.Room {
        switch self {
        case .bell, .door, .post, .fishing, .reeds, .bathing, .trail: .shore
        case .chair, .lantern, .register, .window, .exit: .house
        }
    }

    var marker: (title: String, icon: String, x: CGFloat, y: CGFloat) {
        switch self {
        case .bell: ("Campana", "bell.fill", 0.24, 0.30)
        case .door: ("Casa di guardia", "door.left.hand.open", 0.20, 0.49)
        case .post: ("Palo d’ormeggio", "link", 0.15, 0.71)
        case .fishing: ("Galleggiante", "fish.fill", 0.76, 0.77)
        case .reeds: ("Canneto", "leaf.fill", 0.64, 0.56)
        case .bathing: ("Acqua bassa", "water.waves", 0.91, 0.87)
        case .chair: ("Sedia", "chair.fill", 0.65, 0.84)
        case .lantern: ("Lanterna", "lamp.desk.fill", 0.83, 0.47)
        case .register: ("Registro", "book.fill", 0.23, 0.57)
        case .window: ("Finestra", "binoculars.fill", 0.58, 0.26)
        case .trail: ("Pista di ritorno", "arrow.uturn.left", 0.14, 0.91)
        case .exit: ("Porta sulla riva", "door.left.hand.open", 0.10, 0.52)
        }
    }

    func detail(_ state: WidowLakeState) -> String {
        switch self {
        case .bell: "La corda della campana arriva fino al galleggiante rosso."
        case .door: "La porta sul pontile dà accesso alla casa di guardia."
        case .post: state.secured == true ? "Il nodo tiene. La cima è ben stretta al palo." : "La cima si sta allentando attorno al palo."
        case .fishing: "Sotto l’ultima asse trovi una lenza. Per la trota servono 450 g e 450 ml liberi nella bisaccia indossata."
        case .reeds:
            if state.keepsakeRecorded == true {
                "Tra le canne resta una fibbia d’ottone incisa con il segno della casa di guardia. L’hai annotata nel diario."
            } else if state.scouted == true {
                "Le trote abboccano sul bordo del canneto. Hai più tempo per ferrare; tra le radici luccica qualcosa."
            } else {
                "Tra le canne affiorano piccoli cerchi d’acqua. Studia la corrente per capire dove cercare."
            }
        case .bathing: "L’acqua è bassa e la riva scende dolcemente. Qui puoi entrare e rinfrescarti."
        case .chair: "Qui puoi bere o riposare al riparo. Il tempo passa anche per il cavallo."
        case .lantern: state.lit ? "La luce della lanterna si vede anche dalla riva." : "Lo sportello copre la fiamma."
        case .register:
            state.registerRead == true
                ? "Hai letto le annotazioni: il livello sale quando il vento gira a nord. Una riga recente parla di una fibbia persa nel canneto."
                : "Il registro annota i livelli dell’acqua e le visite alla casa di guardia."
        case .window:
            state.lookoutRecorded == true
                ? "Hai controllato la riva dalla finestra. Il vento cala e il pontile è libero."
                : "Dalla finestra si controllano la riva, il canneto e il tempo che cambia sul lago."
        case .trail: "Il sentiero costeggia il lago e si ricongiunge alla pista. Da qui puoi riprendere il viaggio."
        case .exit: "La porta della casa di guardia si apre sul pontile e sulla riva."
        }
    }

    func actions(for state: WidowLakeState) -> [(title: String, event: WidowLakeAction)] {
        switch self {
        case .bell: [("Suona la campana", .ring)]
        case .door: [("Entra nella casa", .enter)]
        case .post: state.secured == true ? [] : [("Annoda la cima", .secure)]
        case .fishing: [("Pesca una trota", .checkLine)]
        case .reeds:
            if state.scouted == true {
                state.keepsakeRecorded == true ? [] : [("Cerca tra le radici", .searchReeds)]
            } else {
                [("Studia la corrente", .scout)]
            }
        case .bathing: [("Fai il bagno", .bath)]
        case .chair: [("Riposa un’ora", .rest), ("Bevi dall’otre", .drink)]
        case .lantern: [("Apri o chiudi lo sportello", .toggleLantern)]
        case .register: state.registerRead == true ? [] : [("Leggi il registro", .readRegister)]
        case .window: state.lookoutRecorded == true ? [] : [("Controlla la riva", .lookOut)]
        case .trail: [("Riprendi il viaggio", .leave)]
        case .exit: [("Esci sulla riva", .outside)]
        }
    }
}
