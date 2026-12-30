import SwiftUI

struct DepartureSequenceView: View {
    let isFemale: Bool
    let onFinish: () -> Void

    private let beats = [
        NarrativeChapter(
            title: "Sistema il foulard",
            text: "Stringe il nodo, raddrizza il tessuto sul petto e infila l’estremità sotto il colletto. L’aria del mattino è fresca: il foulard resterà al suo posto lungo la pista."
        ),
        NarrativeChapter(
            title: "Cerca il cappello",
            text: "Si porta al fianco del cavallo, apre una bisaccia e sposta la coperta arrotolata. Tra le cinghie trova il cappello, riparato dalla polvere della strada."
        ),
        NarrativeChapter(
            title: "Si prepara alla strada",
            text: "Calza il cappello e ne abbassa la tesa per fermarlo. Poi sistema la fascia con entrambe le mani e torna vicino alla sella."
        ),
        NarrativeChapter(
            title: "Accende una sigaretta",
            text: "Porta una sigaretta alle labbra e ripara il fiammifero dal vento con il palmo. Quando la punta si accende, lascia salire un filo di fumo nell’aria quieta."
        ),
        NarrativeChapter(
            title: "Estrae la Colt Navy",
            text: "Raggiunge la fondina e libera la Colt Navy. La tiene rivolta verso il basso, lontana dal cavallo, mentre controlla la presa sull’impugnatura."
        ),
        NarrativeChapter(
            title: "Controlla la sua arma",
            text: "Inclina la Colt alla luce dell’alba e ne osserva la canna e il tamburo. Per un momento resta in silenzio, assorto nei pensieri della giornata che lo aspetta."
        ),
        NarrativeChapter(
            title: "La rinfodera con un gun sling",
            text: "Con un gesto rapido e controllato fa roteare la Colt attorno alla mano. La riprende per l’impugnatura e la rimette nella fondina, senza sparare."
        ),
        NarrativeChapter(
            title: "Monta a cavallo",
            text: "Tiene ferme le redini, appoggia il piede alla staffa e si solleva in sella. Sistema il peso e accorcia le redini prima di chiedere al cavallo di muoversi."
        ),
        NarrativeChapter(
            title: "Lascia la radura",
            text: "Al primo cenno il cavallo imbocca la pista tra gli alberi. L’accampamento resta alle spalle e davanti si apre la strada verso la Frontiera."
        )
    ]

    var body: some View {
        NarrativeReader(sequence: "LA PARTENZA", chapters: beats, onClose: onFinish) { index in
            Image("Departure\(isFemale ? "Female" : "Male")\(index + 1)")
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .accessibilityLabel(beats[index].title)
        }
    }
}
