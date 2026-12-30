import SwiftUI

struct OpeningMessengerStoryView: View {
    let onLetterDelivered: () -> Void
    let characterName: String
    let isFemaleCharacter: Bool

    private var sender: String { isFemaleCharacter ? "Ector Douglas" : "Jessie Cooper" }
    private var chapters: [(title: String, text: String)] {
        [
            ("TRE GIORNI IN SELLA",
             "Un cavaliere impolverato raggiunge \(characterName) proprio mentre finisce di prepararsi per partire. Fra gli alberi della radura risuona il battito degli zoccoli. L’uomo tira le redini. «Cerco \(characterName).» Al cenno di risposta si toglie il cappello e si asciuga la fronte. «Sia ringraziato il cielo. Sono tre giorni che chiedo di voi. Ho una lettera da Pine Ridge.»"),
            ("UNA GRAFIA FAMILIARE",
             "\(characterName) prende la busta e ringrazia il messaggero. Basta un’occhiata a quelle lettere inclinate per riconoscere la mano di \(sender). Per un’estate, anni prima, ogni pretesto era buono per fare insieme la strada più lunga verso casa."),
            ("L’INVITO A PINE RIDGE",
             "La carta scricchiola fra le dita. «Vorrei rivederti. Vieni a Pine Ridge e fermati da me. C’è un posto per te vicino al fuoco.» \(characterName) rilegge la prima frase. Poi, prima di ripiegare la lettera, la legge ancora una volta.")
        ]
    }

    var body: some View {
        NarrativeReader(sequence: "IL MESSAGGERO", chapters: chapters.map { NarrativeChapter(title: $0.title, text: $0.text) }, onClose: onLetterDelivered) { index in
            Image("Messenger\(isFemaleCharacter ? "Female" : "Male")\(index + 1)")
                .resizable()
                .scaledToFit()
        }
    }
}
