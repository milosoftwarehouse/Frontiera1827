import Foundation

/// Varianti originali costruite da scene e dettagli distinti per estendere il viaggio
/// senza aggiungere riferimenti a celle artwork che non esistono.
enum TrailGeneratedStoryCatalog {
    private struct Variation {
        let title: String
        let opening: String
        let discovery: String
        let echo: String
    }

    private static let variations: [Variation] = [
        .init(title: "Un istante sospeso",
              opening: "Per qualche secondo il rumore della pista si attenua.",
              discovery: "Resti a osservare più a lungo e il particolare acquista un senso nuovo.",
              echo: "L’impressione ti accompagna mentre riprendi il cammino."),
        .init(title: "Il silenzio",
              opening: "Il silenzio ti permette di distinguere meglio i suoni vicini.",
              discovery: "Aspetti che il primo impulso passi prima di decidere.",
              echo: "Ritrovi quella calma anche più avanti."),
        .init(title: "A passo lento",
              opening: "Il cavallo rallenta e tu segui il suo ritmo.",
              discovery: "Senza fretta noti un particolare che prima ti era sfuggito.",
              echo: "Per il tratto successivo non hai fretta di arrivare."),
        .init(title: "La domanda",
              opening: "Ti fermi a chiederti chi sia passato di lì prima di te.",
              discovery: "La risposta non è immediata, ma il segno ora ti appare più chiaro.",
              echo: "La domanda ti torna in mente quando la strada si divide."),
        .init(title: "Una seconda occhiata",
              opening: "Guardando meglio, riconosci una forma che avevi quasi trascurato.",
              discovery: "Il dettaglio completa il quadro senza bisogno di spostare nulla.",
              echo: "Da quel momento osservi con più attenzione ciò che ti circonda."),
        .init(title: "Una scelta prudente",
              opening: "Prima di avvicinarti, controlli con calma il terreno.",
              discovery: "Scegli il gesto più semplice e lasci ogni cosa in ordine.",
              echo: "Ti fidi un poco di più del tuo giudizio."),
        .init(title: "Il tempo che passa",
              opening: "La sosta dura appena qualche minuto, ma il tempo sembra allungarsi.",
              discovery: "Quando ti muovi di nuovo, hai capito cosa rende speciale quel luogo.",
              echo: "Riparti senza voltarti subito."),
        .init(title: "Il ricordo",
              opening: "Quella scena ti ricorda un momento che credevi di aver dimenticato.",
              discovery: "Il particolare riporta alla mente una sensazione familiare.",
              echo: "La memoria resta con te anche dopo che la pista cambia.")
    ]

    private static let frames: [[TrailStory]] = [
        [
            TrailStory("La pietra che fischia", "Una fessura nella roccia emette un fischio sottile a ogni folata.", "Avvicina l’orecchio", "Dentro la fessura trovi un filo d’erba che vibra come una corda.", "Il vento ti accompagna con una nota sola."),
            TrailStory("Il sentiero delle tacche", "Una fila di tacche sale lungo una parete e scompare dietro il crinale.", "Conta le incisioni", "Le tacche indicano i passi sicuri dove il ghiaccio copre la roccia.", "Conservi quella misura nella memoria."),
            TrailStory("La coperta sul masso", "Una coperta asciutta è piegata sopra un masso lontano da ogni riparo.", "Controlla sotto la piega", "Un biglietto ringrazia chi l’ha lasciata per il prossimo viaggiatore.", "Ripieghi la coperta con più cura di prima."),
            TrailStory("Il corvo messaggero", "Un corvo lascia cadere una striscia di cuoio ai piedi del cavallo.", "Esamina il cuoio", "Sul retro è inciso un segno di strada che indica una sorgente vicina.", "Alzi gli occhi ai corvi quando la pista si divide."),
            TrailStory("La sorgente gelata", "Una sorgente gela in superficie ma continua a scorrere sotto il ghiaccio.", "Rompi il bordo sottile", "L’acqua limpida riempie la borraccia senza spezzare il ghiaccio centrale.", "Ti ricordi di cercare il movimento sotto la crosta."),
            TrailStory("L’ometto spostato", "Un mucchio di pietre è stato spostato dal vento e punta verso il vuoto.", "Ricostruisci il segnale", "Dietro la pietra più alta trovi il sentiero che aggira una parete franata.", "La pista sembra meno severa dopo quella deviazione."),
            TrailStory("La campana di rame", "Una piccola campana di rame è appesa a un ramo sopra la pista.", "Dalle un colpo leggero", "Il suono avverte un mulattiere oltre la curva e vi permette di passare a turno.", "Il rame tintinna ancora nella tua memoria."),
            TrailStory("La piuma sul crinale", "Una piuma scura è bloccata fra due lastre di pietra.", "Guarda verso l’alto", "Un rapace riprende il volo dalla parete e porta via il resto del nido.", "Per qualche miglio osservi il cielo.")
        ],
        [
            TrailStory("Il tronco cavo", "Dal tronco cavo arriva un rumore di passi, troppo regolare per essere un animale.", "Bussa sulla corteccia", "Un picchio risponde dall’interno e vola via con una ghianda nel becco.", "Il bosco riprende il suo ritmo consueto."),
            TrailStory("La cesta di funghi", "Una cesta di funghi è appesa a un ramo basso, protetta da una foglia larga.", "Cerca il proprietario", "Una raccoglitrice spunta dal folto e ti insegna a distinguere due specie simili.", "Da allora osservi i colori ai margini del sentiero."),
            TrailStory("Il nastro fra i pini", "Un nastro rosso passa da un pino all’altro e finisce contro un cespuglio.", "Segui il nastro", "La pista porta a un cane smarrito che torna di corsa alla capanna quando sente il fischio della padrona.", "Il rosso scompare fra gli alberi, ma non dalla tua memoria."),
            TrailStory("Le orme nella cenere", "Piccole orme attraversano una chiazza di cenere ormai fredda.", "Segui la fila", "Un tasso ha trascinato via un ramo fumante e liberato la tana dal calore.", "Tieni il fuoco sotto controllo alla prossima sosta."),
            TrailStory("La ghianda incisa", "Una ghianda porta un’incisione sottile e una freccia verso valle.", "Segui la freccia", "Sotto una radice trovi una scatola di semi preparata per la primavera.", "Ti chiedi chi tornerà a piantarli."),
            TrailStory("La tela fra i rami", "Un quadrato di tela è teso fra gli alberi, senza pali e senza nodo visibile.", "Cerca il punto d’appoggio", "Un campeggiatore ha nascosto il nodo centrale per tenere asciutto il terreno sotto la tenda.", "Ripensi a quel trucco quando monti il campo."),
            TrailStory("Il gufo diurno", "Un gufo ti guarda da una cavità illuminata dal sole e non batte ciglio.", "Aspetta in silenzio", "Un pulcino si affaccia accanto a lui e richiama la madre con un verso rauco.", "Lasci il bosco senza fare altro rumore."),
            TrailStory("La radice sul sentiero", "Una radice solleva la pista e trattiene un piccolo ferro di cavallo.", "Libera il ferro", "Il ferro appartiene a un pony della fattoria vicina; le impronte conducono alla staccionata.", "Il proprietario ti saluta dalla porta.")
        ],
        [
            TrailStory("La tavola mobile", "Una tavola del ponte si muove anche quando nessuno la calpesta.", "Fissa il bordo", "Un ramo incastrato sotto l’asse la faceva oscillare contro la corrente.", "Gli zoccoli attraversano il ponte con un suono uniforme."),
            TrailStory("Il pescatore paziente", "Un pescatore tiene la lenza ferma e guarda l’acqua senza battere ciglio.", "Chiedi cosa aspetta", "Non aspetta un pesce: osserva il livello del fiume per avvisare chi arriva dal guado.", "Al prossimo ponte guardi prima la corrente."),
            TrailStory("La boa di vetro", "Una boa di vetro verde urta piano contro il pilone del ponte.", "Recupera il galleggiante", "Un biglietto dentro il vetro segnala una secca che cambia posizione dopo la piena.", "Tieni a mente la secca mentre riprendi il cammino."),
            TrailStory("Il remo capovolto", "Un remo è legato al parapetto con la pala rivolta verso il cielo.", "Raddrizza il remo", "Sul manico c’è scritto il nome di una barca ormeggiata poco più a valle.", "Il remo sparisce dietro una curva d’acqua."),
            TrailStory("Il nodo del ponte", "Una corda è annodata al parapetto con un nodo che non riconosci.", "Prova ad allentarlo", "Il nodo si apre tirando un solo capo e libera una rete rimasta impigliata.", "Ripeti quel gesto sui lacci della bisaccia."),
            TrailStory("La moneta sul pilone", "Una moneta è incastrata nella malta del pilone più vicino alla riva.", "Osserva il bordo", "Il bordo porta una data e una piccola tacca: qualcuno conta da quanto il ponte resiste.", "Ti domandi chi aggiungerà la prossima data."),
            TrailStory("Il cane traghettatore", "Un cane corre lungo la riva e abbaia ogni volta che una barca si avvicina.", "Aspetta il barcaiolo", "Il barcaiolo lo chiama per nome e gli affida la cima mentre scarica un sacco.", "Il cane ti segue con lo sguardo fino all’altra sponda."),
            TrailStory("L’asse chiara", "Un’asse nuova interrompe la fila del legno scuro del ponte.", "Controlla i chiodi", "I chiodi sono freschi e il carpentiere ti indica dove passerà il prossimo restauro.", "Riconosci il punto riparato quando ti allontani.")
        ],
        [
            TrailStory("Il barattolo del vento", "Un barattolo vuoto rotola nell’erba e si ferma sempre con l’apertura rivolta a nord.", "Controlla il fondo", "Una piccola bussola fissata dentro spiega il suo percorso imprevedibile.", "Ti orienti guardando l’erba invece della polvere."),
            TrailStory("La ruota senza carro", "Una ruota ferrata è appoggiata a un palo, lontana da qualunque strada.", "Esamina il mozzo", "Il mozzo porta il marchio di una fattoria e una freccia verso una rimessa.", "Il marchio ti torna familiare al prossimo incrocio."),
            TrailStory("Il nido nella staccionata", "Una cavità della staccionata è piena di paglia fresca e piume.", "Avvisa il mandriano", "Il mandriano sposta il passaggio dei vitelli per lasciare tranquillo il nido.", "Le bestie attraversano senza disturbare gli uccelli."),
            TrailStory("Il cappello sul palo", "Un cappello è fissato in cima a un palo e guarda la strada.", "Scendi a prenderlo", "Dentro trovi una mappa piegata da un ragazzo che ha perso la via per il pozzo.", "Consegni la mappa alla prima casa sul crinale."),
            TrailStory("Le campanelle del recinto", "Le campanelle di un recinto suonano tutte insieme, ma il bestiame è lontano.", "Cerca la causa", "Il vento passa attraverso una fessura e muove il filo a cui sono appese.", "Il suono si spegne mentre cambia la direzione del vento."),
            TrailStory("Il solco di semina", "Un solco attraversa l’erba senza raggiungere alcun campo coltivato.", "Segui il tracciato", "Un contadino ha seminato fiori selvatici per segnare il confine della sua terra.", "Qualche bocciolo spunta già fra le zolle."),
            TrailStory("La tanica lucida", "Una tanica riflette il sole da una collinetta e lampeggia a intervalli regolari.", "Rispondi al segnale", "Un mandriano ti indica una pozza sicura e ti avvisa che il guado è asciutto.", "Il lampo si allontana dietro il recinto."),
            TrailStory("Il piccolo mulino", "Un mulino di latta gira sopra un palo, anche se il vento sembra fermo.", "Avvicinati al palo", "Un filo nascosto lo collega a una banderuola dietro la collina.", "Ti volti a guardare il mulino un’ultima volta.")
        ],
        [
            TrailStory("La parete color miele", "Una parete di arenaria brilla come miele anche se il sole è coperto.", "Cerca una fessura", "Una vena di quarzo riflette la luce da una cavità profonda e asciutta.", "Il colore resta vivido nella memoria anche dopo la curva."),
            TrailStory("Il sasso che rotola", "Un sasso rotola da solo lungo il pendio e si ferma contro lo zoccolo del cavallo.", "Segui il percorso", "Il sasso è stato spinto da una lucertola che scappa dal caldo verso un’ombra stretta.", "Lasci che il cavallo scelga il lato più fresco."),
            TrailStory("La borraccia nella nicchia", "Una borraccia è appoggiata in una nicchia scavata nella roccia.", "Controlla il tappo", "È vuota, ma un messaggio indica una sorgente raggiungibile prima del tramonto.", "Conservi l’indicazione per il viaggiatore successivo."),
            TrailStory("Il cappello di pietra", "Una colonna naturale porta una cima piatta come un cappello.", "Guarda oltre la colonna", "Dal punto più alto vedi una seconda colonna e una pista che evita il ghiaione.", "La pista nuova compare sulla carta che aggiorni."),
            TrailStory("La goccia nel canyon", "Una goccia cade dalla parete a intervalli regolari su una foglia secca.", "Aspetta il ritmo", "Le gocce seguono una crepa che porta a un rivolo nascosto dietro la roccia.", "Bevi lentamente e lasci il posto pulito."),
            TrailStory("Il disegno nella sabbia", "La sabbia forma spirali attorno a un’impronta quadrata.", "Spiana un angolo", "Sotto la sabbia c’è un pezzo di legno intagliato con la pianta di un vecchio accampamento.", "Rimetti la sabbia al suo posto prima di partire."),
            TrailStory("Il richiamo della gola", "La gola ripete il rumore dei tuoi zoccoli con un secondo di ritardo.", "Batti le mani", "Una parete laterale rimanda l’eco verso una cengia nascosta e libera da detriti.", "Il tuo ultimo battito ritorna una sola volta."),
            TrailStory("La lucertola blu", "Una lucertola blu attraversa il sentiero e si ferma all’ombra della sella.", "Aspetta che riparta", "Raggiunge una pozza minuscola fra le rocce e beve prima di sparire in una crepa.", "Ti ricordi che anche qui l’acqua lascia tracce.")
        ],
        [
            TrailStory("Il galleggiante di canna", "Un galleggiante fatto di canna resta fermo mentre l’acqua gli scorre intorno.", "Segui la corda", "La corda conduce a una nassa vuota fissata con un nodo semplice.", "Il galleggiante riprende a muoversi quando la corrente gira."),
            TrailStory("La foglia con le gocce", "Una foglia larga trattiene tre gocce d’acqua senza piegarsi.", "Tocca il bordo", "Sotto la foglia trovi una rana minuscola che aspetta che il sole scaldi la riva.", "Ti allontani lasciando intatta la piccola ombra."),
            TrailStory("Il sentiero delle anatre", "Una fila di impronte d’anatra attraversa il fango e termina su una zattera.", "Guarda sulla zattera", "Le anatre hanno lasciato un guscio vuoto al riparo dall’acqua alta.", "Il richiamo del branco arriva dal canneto."),
            TrailStory("La barca incagliata", "Una barca di legno è ferma nella melma con la prua rivolta verso il canale.", "Libera la prua", "La barca scivola in acqua e mostra un nome inciso da una mano infantile.", "La corrente la porta lentamente fuori vista."),
            TrailStory("Il riflesso spezzato", "Il riflesso della luna si divide in piccoli frammenti anche se la superficie è calma.", "Osserva le canne", "Un filo sottile attraversa l’acqua e muove una sola ninfea a ogni folata.", "Quando il filo si ferma, il riflesso torna intero."),
            TrailStory("Il richiamo sotto le radici", "Da sotto una radice arriva un verso breve e rauco.", "Aspetta senza avvicinarti", "Una lontra emerge con un pesce, ti guarda e scompare nella corrente.", "Senti il verso una seconda volta molto più lontano."),
            TrailStory("La nassa capovolta", "Una nassa è capovolta sulla riva e porta ancora alghe fresche.", "Rimettila in acqua", "Un pescatore torna a recuperarla e ti mostra una zona sicura per attraversare.", "Le alghe lasciano sulle dita l’odore del fiume."),
            TrailStory("La canna con il nastro", "Un nastro bianco è legato a una canna che cresce in mezzo al canale.", "Tira il nastro verso riva", "Il nastro indica una trappola abbandonata; la liberi prima che un animale ci resti impigliato.", "Il bianco resta visibile finché il canneto si chiude.")
        ]
    ]

    // Ogni cella segue l’ordine dei frame sopra: il soggetto dipinto deve corrispondere all’incontro.
    // Gli ID sono gli indici delle vignette nei fogli TrailEvent0...TrailEvent8.
    private static let artworkIDsByLandscape: [[Int]] = [
        // Passo: fessura nella roccia, tacche di pietra, coperta, corvo, sorgente, ometto, campana, piuma.
        [3, 0, 0, 5, 28, 49, 4, 5],
        // Bosco: tronco segnato, funghi, volpe, orme, semi, riparo di tela, gufo e cavallino.
        [6, 51, 9, 6, 0, 7, 56, 29],
        // Ponte: asse mobile, lenza, messaggio in bottiglia, canoa, corda, pilone, traghetto, asse riparata.
        [14, 12, 34, 31, 12, 14, 15, 14],
        // Prateria: bottiglia del vento, ruota, recinto, cappello, campanelle, aratro, secchio, girandola.
        [34, 38, 46, 46, 4, 55, 53, 22],
        // Canyon: favo, pietre azzurre, bottiglia, parete di pietra, sorgente, disegno, arco, creatura blu.
        [37, 27, 34, 27, 28, 0, 57, 47],
        // Palude: corda e canneto, ninfee, anatre, canoa, ninfee, animale d’acqua, rete, canne.
        [30, 59, 33, 31, 59, 41, 32, 30]
    ]

    static let firstID = 108
    static let eventsPerLandscape = 64
    static let count = frames.count * eventsPerLandscape

    static func artworkID(for id: Int) -> Int? {
        let landscapeIndex: Int
        let frameIndex: Int
        if (60..<108).contains(id) {
            let offset = id - 60
            landscapeIndex = offset / 8
            frameIndex = offset % 8
        } else {
            let offset = id - firstID
            guard offset >= 0, offset < count else { return nil }
            landscapeIndex = offset / eventsPerLandscape
            frameIndex = (offset % eventsPerLandscape) % 8
        }
        return artworkIDsByLandscape[landscapeIndex][frameIndex]
    }

    static func story(_ id: Int) -> TrailStory? {
        let offset = id - firstID
        guard offset >= 0, offset < count else { return nil }
        let landscapeIndex = offset / eventsPerLandscape
        let localIndex = offset % eventsPerLandscape
        let frame = frames[landscapeIndex][localIndex % frames[landscapeIndex].count]
        let variation = variations[localIndex / frames[landscapeIndex].count]
        return TrailStory(
            "\(frame.title) · \(variation.title)",
            "\(frame.opening) \(variation.opening)",
            frame.action,
            "\(frame.discovery) \(variation.discovery)",
            "\(frame.echo) \(variation.echo)"
        )
    }
}
