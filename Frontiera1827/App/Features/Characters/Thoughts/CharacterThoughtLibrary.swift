import Foundation

/// Riserva di pensieri contestuali: 10 famiglie × 10 aperture × 10 sviluppi = 1.000 battute.
enum CharacterThoughtLibrary {
    private struct Family {
        let openings: [String]
        let continuations: [String]
    }

    private static let families: [String: Family] = [
        "thirst": Family(
            openings: [
                "La gola è asciutta.",
                "Sento la sete farsi strada.",
                "La borraccia pesa meno del dovuto.",
                "Un sorso d'acqua mi rimetterebbe in sesto.",
                "Il caldo mi ha lasciato la bocca secca.",
                "Devo pensare a bere prima di ripartire.",
                "Le labbra cominciano a screpolarsi.",
                "Camminare così senza bere è una cattiva idea.",
                "L'acqua vale più dell'oro su questa strada.",
                "La sete mi distrae dal sentiero."
            ],
            continuations: [
                "Cercherò una fonte sicura appena possibile.",
                "Controllerò quanta acqua resta nell'otre.",
                "Al prossimo guado mi fermerò a riempire la borraccia.",
                "Non sprecherò un altro sorso senza motivo.",
                "Prima di ripartire farò una pausa per bere.",
                "Terrò d'occhio ruscelli e pozzi lungo la pista.",
                "Mi serve acqua pulita, non una pozza stagnante.",
                "Chiederò al campo se è rimasta una riserva.",
                "Rallenterò finché non avrò trovato da bere.",
                "Un sorso misurato mi farà guadagnare tempo."
            ]),
        "hunger": Family(
            openings: [
                "Lo stomaco comincia a brontolare.",
                "È passato troppo tempo dall'ultimo pasto.",
                "Le gambe chiedono qualcosa da mangiare.",
                "Un boccone mi aiuterebbe a concentrarmi.",
                "La fame si fa sentire più del silenzio.",
                "Le provviste non si consumeranno da sole, ma nemmeno io.",
                "Mi manca l'energia per tenere questo passo.",
                "L'odore della carne arrostita mi torna in mente.",
                "Dovrei controllare cosa resta nella bisaccia.",
                "A stomaco vuoto ogni miglio sembra doppio."
            ],
            continuations: [
                "Metterò da parte una razione per più tardi.",
                "Cercherò qualcosa che si conservi bene in viaggio.",
                "Un pasto semplice sarà meglio di niente.",
                "Controllerò le scorte prima che faccia buio.",
                "Se trovo selvaggina, potrò rimpinguare le provviste.",
                "La galletta e un po' d'acqua basteranno per ora.",
                "Non voglio consumare tutto in una volta.",
                "Mi fermerò al riparo per mangiare con calma.",
                "Dopo aver mangiato riprenderò il cammino con più forza.",
                "Devo ricordarmi di nutrire anche il cavallo."
            ]),
        "cold": Family(
            openings: [
                "L'aria punge le guance.",
                "Il freddo mi entra nelle maniche.",
                "Le dita stanno perdendo sensibilità.",
                "Il vento trova ogni fessura del cappotto.",
                "Stanotte la temperatura scenderà ancora.",
                "Mi si irrigidiscono le spalle.",
                "La brina copre l'erba ai margini del sentiero.",
                "Anche il respiro sembra pesare nell'aria gelida.",
                "Il mantello da solo non basterà a lungo.",
                "Devo smettere di ignorare questo freddo."
            ],
            continuations: [
                "Cercherò legna asciutta per il fuoco.",
                "Mi coprirò meglio prima che venga notte.",
                "Un riparo dal vento è la prima cosa da trovare.",
                "Terrò le mani vicino alle braci, senza scottarmi.",
                "La coperta di lana va tenuta a portata di mano.",
                "Farò un campo in un punto riparato.",
                "Muovermi con regolarità mi aiuterà a scaldarmi.",
                "Controllo che la tenda sia ben fissata.",
                "Non dormirò con gli abiti umidi addosso.",
                "Devo conservare combustibile per le ore più fredde."
            ]),
        "heat": Family(
            openings: [
                "Il sole picchia senza tregua.",
                "L'aria è ferma e pesante.",
                "Il sudore mi cola lungo la schiena.",
                "Questo caldo consuma le forze in fretta.",
                "La polvere si appiccica alla pelle.",
                "Mi conviene dosare ogni passo.",
                "Sotto il cappello la testa sembra in un forno.",
                "Il sentiero offre poca ombra.",
                "La borraccia si scalda al sole.",
                "Non è il momento di sprecare energie."
            ],
            continuations: [
                "Cercherò ombra nelle ore più dure.",
                "Berò a piccoli sorsi e terrò da parte una riserva.",
                "Rallenterò finché il sole non sarà più basso.",
                "Un panno bagnato sulla nuca potrebbe aiutare.",
                "Eviterò di caricare il cavallo oltre il necessario.",
                "Mi fermerò vicino a una fonte, se ne trovo una.",
                "Terrò il cappotto aperto mentre cammino.",
                "Non accenderò un fuoco più grande del necessario.",
                "Prima controllerò che l'acqua sia ancora potabile.",
                "La strada può aspettare che passi il caldo peggiore."
            ]),
        "fatigue": Family(
            openings: [
                "Le gambe si fanno pesanti.",
                "La stanchezza mi rallenta i pensieri.",
                "Ogni passo costa più del precedente.",
                "Mi bruciano le spalle sotto il carico.",
                "Un momento di riposo farebbe la differenza.",
                "Gli occhi vorrebbero chiudersi da soli.",
                "Ho bisogno di fermarmi prima di commettere un errore.",
                "Il corpo mi ricorda quanta strada ho fatto.",
                "Anche il cavallo merita una sosta.",
                "Non posso tirare avanti all'infinito."
            ],
            continuations: [
                "Cercherò un posto sicuro dove riposare.",
                "Mi concederò una pausa prima che cali il buio.",
                "Sistemerò il giaciglio e dormirò qualche ora.",
                "Un sorso e un pasto leggero mi aiuteranno a recuperare.",
                "Al campo controllerò prima il fuoco e poi mi fermerò.",
                "Non voglio addormentarmi in mezzo al sentiero.",
                "Ridurrei il passo invece di sprecare le ultime energie.",
                "La tenda può aspettare finché non ho scelto un terreno asciutto.",
                "Mi serve sonno vero, non un'altra sosta di pochi minuti.",
                "Ripartirò solo quando riuscirò a pensare con lucidità."
            ]),
        "weather": Family(
            openings: [
                "Il cielo cambia colore sopra le colline.",
                "Il vento porta odore di pioggia.",
                "Le nuvole si addensano a ovest.",
                "Il terreno è già fradicio sotto gli stivali.",
                "La pioggia batte sulla tela della tenda.",
                "La nebbia nasconde i riferimenti del sentiero.",
                "Un tuono rotola lontano tra i monti.",
                "La polvere nera va protetta dall'umidità.",
                "Il vento scuote i rami sopra il campo.",
                "Con questo tempo la strada sarà più lenta."
            ],
            continuations: [
                "Metterò al coperto le provviste e le munizioni.",
                "Cercherò un riparo prima che arrivi il temporale.",
                "Controllo i legacci della tenda.",
                "Aspetterò che la visibilità migliori prima di proseguire.",
                "Eviterò i guadi se l'acqua continua a salire.",
                "Terrò asciutti acciarino, esca e miccia.",
                "Scelgo un terreno alto, lontano dai ristagni.",
                "Non lascerò il cavallo esposto al vento.",
                "Segnerò mentalmente la direzione, nel caso cali la nebbia.",
                "Dopo la pioggia dovrò controllare il sentiero con attenzione."
            ]),
        "horse": Family(
            openings: [
                "Il cavallo abbassa il muso: forse ha sete.",
                "Devo controllare gli zoccoli prima di ripartire.",
                "La sella sembra essersi allentata.",
                "Il cavallo ha lavorato quanto me oggi.",
                "Le bisacce non devono sbilanciare il carico.",
                "Un cavallo stanco non può dirsi con le parole.",
                "La criniera è impolverata dalla strada.",
                "Il foraggio non durerà per sempre.",
                "Sella e briglia meritano un controllo.",
                "La tenda è legata alla sella: non devo dimenticarla."
            ],
            continuations: [
                "Gli darò acqua e un po' di foraggio.",
                "Lo lascerò riposare prima di chiedergli altro.",
                "Stringerò la cinghia senza serrarla troppo.",
                "Gli pulirò il pelo dove sfrega la sella.",
                "Distribuirò meglio il peso nelle bisacce.",
                "Controllerò che non abbia ferite o gonfiori.",
                "Terrò la tenda nella sella finché non monterò il campo.",
                "Gli parlerò con calma mentre sistemo l'attrezzatura.",
                "Verificherò gli zoccoli e toglierò eventuali sassi.",
                "Non partirò finché il carico non sarà stabile."
            ]),
        "supplies": Family(
            openings: [
                "È ora di fare l'inventario delle provviste.",
                "La bisaccia sembra più leggera.",
                "Devo sapere quanta polvere nera mi resta.",
                "Le razioni vanno contate con attenzione.",
                "Un oggetto fuori posto può costare caro.",
                "La borsa porta munizioni non va lasciata aperta.",
                "Gli attrezzi pesano: porterò solo quelli utili.",
                "L'acqua e il cibo devono restare separati dalle cose bagnate.",
                "La mappa è ancora al suo posto?",
                "Prima di ripartire controllerò ogni cinghia."
            ],
            continuations: [
                "Metterò ciò che serve a portata di mano.",
                "Sistemerò le cose pesanti in basso e vicino al centro.",
                "Terrò le munizioni asciutte e lontane dal fuoco.",
                "Conserverò una razione per un imprevisto.",
                "Rimetterò ogni attrezzo nel suo contenitore.",
                "Non caricherò il cavallo oltre il necessario.",
                "Controllerò la chiusura del baule e delle bisacce.",
                "Segnerò mentalmente quello che manca.",
                "Separare le scorte pulite da quelle sporche è buon senso.",
                "Meglio accorgersi adesso di una perdita che domani."
            ]),
        "night": Family(
            openings: [
                "Il sole è sceso dietro gli alberi.",
                "La notte rende ogni rumore più vicino.",
                "Il bosco cambia voce dopo il tramonto.",
                "Le ombre si allungano lungo il sentiero.",
                "Non voglio cercare un posto per dormire al buio.",
                "Una luce lontana potrebbe essere un altro accampamento.",
                "Il fuoco si vede da lontano: va tenuto sotto controllo.",
                "La temperatura calerà con il buio.",
                "È meglio sapere dove sono cavallo e provviste.",
                "Il silenzio notturno non mi fa abbassare la guardia."
            ],
            continuations: [
                "Sceglierò un campo difendibile e vicino all'acqua.",
                "Preparerò la tenda prima che sia troppo buio.",
                "Terrò una lanterna pronta ma schermata.",
                "Controllerò il perimetro prima di coricarmi.",
                "Farò attenzione a non lasciare braci senza sorveglianza.",
                "Le provviste resteranno chiuse e sollevate da terra.",
                "Le redini saranno a portata di mano.",
                "Cercherò di dormire qualche ora senza trascurare il campo.",
                "Domani ripartirò all'alba, se il tempo lo permette.",
                "Un fuoco piccolo basta per scaldarsi senza attirare troppa attenzione."
            ]),
        "camp": Family(
            openings: [
                "Il bosco sembra quieto, ma continuo ad ascoltare.",
                "Ho un momento per riordinare i pensieri.",
                "La strada davanti a me non promette nulla di facile.",
                "Un uomo deve sapere quando fermarsi.",
                "La fortuna aiuta chi tiene gli occhi aperti.",
                "Mi chiedo cosa ci sia oltre la prossima collina.",
                "Il silenzio mi lascia sentire ogni fruscio.",
                "Non tutto si risolve correndo.",
                "La polvere della pista racconta quanti sono passati di qui.",
                "Per ora il campo è in ordine."
            ],
            continuations: [
                "Procederò con prudenza e senza sprecare risorse.",
                "Prima di agire, controllerò bene ciò che mi circonda.",
                "Un piano semplice vale più di una decisione affrettata.",
                "Terrò la mente lucida e il passo regolare.",
                "Ogni attrezzo ha il suo posto e ogni posto la sua ragione.",
                "Mi fiderò dei segnali del corpo prima che diventino un problema.",
                "Il prossimo riparo potrebbe essere lontano.",
                "Farò ciò che serve, un compito alla volta.",
                "Il cavallo e il campo dipendono anche dalle mie scelte.",
                "Resterò pronto a cambiare rotta se qualcosa non torna."
            ])
    ]

    static var count: Int {
        families.values.reduce(0) { $0 + $1.openings.count * $1.continuations.count }
    }

    static func messages(for categoryID: String) -> [String] {
        let familyID: String
        switch categoryID {
        case "dehydration-critical", "thirst": familyID = "thirst"
        case "energy-critical", "hunger": familyID = "hunger"
        case "hypothermia", "cold-weather": familyID = "cold"
        case "overheating", "hot-weather": familyID = "heat"
        case "exhaustion-critical", "fatigue-high": familyID = "fatigue"
        case "precipitation", "tent", "fire-hotspot": familyID = "weather"
        case "horse-hotspot": familyID = "horse"
        case "supplies-hotspot", "cleanliness": familyID = "supplies"
        case "night": familyID = "night"
        default: familyID = "camp"
        }

        guard let family = families[familyID] else { return [] }
        return family.openings.flatMap { opening in
            family.continuations.map { "\(opening) \($0)" }
        }
    }
}
