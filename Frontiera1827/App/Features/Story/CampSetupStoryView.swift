import SwiftUI

struct CampSetupStoryView: View {
    let characterName: String
    let isFemaleCharacter: Bool
    let onClose: () -> Void

    private var chapters: [NarrativeChapter] {
        [
            NarrativeChapter(
                title: "Dove piantare la tenda",
                text: "Prima di sera serve un tetto. Dalla sella, \(characterName) passa in rassegna la radura. Vicino al torrente l’erba è scura e fradicia. Un po’ più in alto, al riparo degli alberi, il terreno sembra asciutto."
            ),
            NarrativeChapter(
                title: "Giù dalla sella",
                text: "\(characterName) smonta e scarica le bisacce, poi la tela e le coperte. Appena il carico tocca terra, il cavallo si volta a fiutare una delle sacche. «Lo so, vecchio mio. Prima tu.»"
            ),
            NarrativeChapter(
                title: "Un tratto d’erba fresca",
                text: "\(characterName) allenta i finimenti e lega il cavallo dove l’erba è ancora tenera. Gli lascia corda a sufficienza per brucare. Una carezza sul collo, poi è il momento di pensare alla tenda."
            ),
            NarrativeChapter(
                title: "Il primo picchetto",
                text: "Al primo colpo di martello il picchetto si inclina. Una radice. \(characterName) lo sfila, lo sposta di un palmo e riprova. Stavolta affonda diritto. Una corda alla volta, la tela si tende."
            ),
            NarrativeChapter(
                title: "Il focolare",
                text: "A qualche passo dalla tenda, \(characterName) sgombra il terreno dalle foglie e dispone le pietre in cerchio. Appoggia la pentola accanto al focolare. Per accendere il fuoco manca ancora la legna."
            ),
            NarrativeChapter(
                title: "La prima sera",
                text: "Al crepuscolo, \(characterName) fa qualche passo verso il bosco e si volta. Dal sentiero si vedono la tenda, le bisacce e il cavallo che bruca. Ecco cosa scrivere a casa. «Papà, ho trovato la radura. Per ora il tetto è di tela.»"
            )
        ]
    }

    var body: some View {
        NarrativeReader(sequence: "IL CAMPO", chapters: chapters, onClose: onClose) { index in
            Image("CampSetup\(isFemaleCharacter ? "Female" : "Male")\(index + 1)")
                .resizable()
                .scaledToFit()
        }
    }
}
