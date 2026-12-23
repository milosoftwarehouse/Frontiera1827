import Foundation
import CoreGraphics

enum TrailLandscape: Int {
    case pass, forest, bridge, prairie, canyon, marsh

    init(at point: CGPoint) {
        let x = point.x * 1320, y = point.y * 932
        if y < 145 || (x > 982 && y < 300) || (x > 1050 && y < 415) {
            self = .pass
        } else if (x > 875 && y > 490) || (x > 395 && x < 547 && y > 635) {
            self = .canyon
        } else if (x < 270 && y > 586) || (x > 728 && x < 875 && y > 550 && y < 735)
                    || (x > 580 && x < 770 && y > 480 && y < 555) {
            self = .marsh
        } else if [CountyRoads.point(368,263), CountyRoads.point(341,370), CountyRoads.point(867,409),
                   CountyRoads.point(890,225), CountyRoads.point(367,659), CountyRoads.point(783,545)]
            .contains(where: { CountyRoads.distance(point, $0) < 3.5 }) {
            self = .bridge
        } else if y < 456 || (x > 880 && y < 500) {
            self = .forest
        } else {
            self = .prairie
        }
    }

    var title: String {
        switch self {
        case .pass: "Il respiro del passo"
        case .forest: "Tra i pini neri"
        case .bridge: "Le assi del ponte"
        case .prairie: "Il mare d’erba"
        case .canyon: "La pietra rossa"
        case .marsh: "L’acqua immobile"
        }
    }

    var passages: [String] {
        switch self {
        case .pass: [
            "Allenti le redini. Il cavallo prova la roccia col ferro e sceglie da sé dove mettere il piede.",
            "Un sasso rotola giù dalla scarpata. Fai in tempo a contare fino a sette prima di sentirlo toccare il fondo.",
            "Dalla sella vedi due valli insieme. In una piove. Nell’altra, un filo di fumo sale diritto da un tetto.",
            "Tra i lastroni spunta un ciuffo di fiori minuscoli. Il vento li piega tutti verso casa.",
            "Il sentiero si sdoppia intorno a un masso. Sulla pista più larga trovi i segni di una slitta che ha fatto la salita a vuoto.",
            "Il cavallo si ferma a leccare il sale sulla roccia. Ti accorgi solo adesso di quanto ti dolgano le ginocchia.",
            "Fra due creste passa una nuvola bassa. Per qualche secondo hai la sensazione di stare attraversando un fiume in piedi.",
            "Trovi una staffa di ferro infissa nella parete. Più in alto ce n’è un’altra. Dalla sella non riesci a vedere la terza.",
            "Una marmotta lancia un fischio. Il cavallo drizza le orecchie e tu, per abitudine, ti sistemi il cappello come davanti a un saluto.",
            "Il ghiaccio vecchio si è ritirato in fondo a una fessura. Spezzi una scheggia e ci guardi attraverso. Il mondo si capovolge.",
            "La cinghia della bisaccia sfrega sulla pietra. Per passare devi portarti il bagaglio sulle ginocchia, come un bambino addormentato.",
            "Il vento ti restituisce una parola detta dal mulattiere due tornanti più sotto. Quando guardi di nuovo, la pista è vuota.",
            "Su un ripiano largo quanto una coperta trovi il posto di un vecchio bivacco. C’è ancora il fosso scavato per la pioggia.",
            "Un banco di quarzo corre dentro il granito. Lo segui finché la parete si piega e la vena sparisce nelle viscere del monte.",
            "Dall’alto le curve della pista si toccano quasi. Ti sembra di poter scendere in valle con tre passi. Sai che ci vorranno ore.",
            "Un paio di corvi si tuffa nel vuoto insieme. Aspetti il loro ritorno così a lungo che il cavallo riparte di sua iniziativa."
        ]
        case .forest: [
            "Il sentiero si stringe. Un ramo ti sfiora la guancia e lascia sulle dita l’odore appiccicoso della resina.",
            "Dal fitto arrivano tre colpi d’accetta. Aspetti il quarto. Un picchio ti risponde dall’altro lato del sentiero.",
            "Una cerva scavalca il tronco caduto. Tieni fermo il cavallo finché il piccolo trova il coraggio di seguirla.",
            "Per mezzo miglio segui le orme di un uomo scalzo. Finiscono ai piedi di un pino, accanto a due impronte di stivali.",
            "C’è un tratto di bosco in cui tutti gli alberi hanno la stessa età. Sotto gli aghi trovi carbone nero e capisci perché.",
            "Una ragnatela tesa fra due rami ti resta sul viso. La togli piano, cercando di capire da che parte sia rimasta la padrona.",
            "Il suolo cede con un sospiro. Sotto il muschio un tronco intero si è fatto polvere, conservando la forma dell’albero.",
            "Una ghianda colpisce la sella. In alto uno scoiattolo ti guarda con l’aria di chi ha appena mancato il bersaglio.",
            "I pini si aprono su un rettangolo d’erba. Quattro pietre agli angoli, un gradino nel mezzo. Qui una volta si entrava in casa.",
            "Il cavallo aggira una chiazza di felci. Fra i riccioli verdi dorme un cerbiatto, così vicino che vedi il fremito delle ciglia.",
            "Un filo di fumo sale dal terreno. Scavi con lo stivale finché la brace nascosta sotto gli aghi smette di respirare.",
            "Riconosci il punto dove un fulmine è sceso lungo la corteccia. La cicatrice continua perfino sulla radice.",
            "Sul fianco di una betulla qualcuno ha tracciato una freccia. Il tronco è caduto e adesso indica il cielo.",
            "Una fila di formiche attraversa la pista con pezzi di foglia. Per un tratto il cavallo procede accanto alla colonna senza calpestarla.",
            "La pista passa sotto una volta di rami intrecciati. Ti chini e per la prima volta senti quanto è calda la criniera.",
            "Il richiamo di un uccello si ripete a distanza regolare. Dopo il quinto ti accorgi che stai aspettando il sesto."
        ]
        case .bridge: [
            "Al primo colpo di zoccolo il ponte risponde come un tamburo. Sotto le assi corre un’acqua color di ferro.",
            "Una tavola chiara fra tante scure. Qualcuno è passato di qui con una sega e un pugno di chiodi.",
            "Ti chini sulla spalletta. Un ramo corre più veloce di te, gira su se stesso e sparisce sotto il ponte.",
            "Il cavallo abbassa il muso tra le assi. Aspetti che il rumore del fiume gli diventi familiare.",
            "Un pesce salta oltre l’ombra del parapetto. Ricade con un rumore piccolo, quasi educato, in mezzo al fracasso dell’acqua.",
            "La prima asse porta le iniziali del carpentiere. L’ultima quelle di un altro uomo, incise con lo stesso coltello.",
            "Un carretto viene dalla parte opposta. Fate a turno a indietreggiare, finché il carrettiere si mette a ridere e decide per entrambi.",
            "Fra i pali si è fermata una ghirlanda d’erba. Ogni volta che sale la corrente si alza come la tesa di un cappello.",
            "Un cane aspetta alla testata. Ti accompagna fino a metà del ponte e torna al suo posto senza chiedere niente.",
            "Il legno sotto gli zoccoli cambia voce a metà strada. Qui hanno finito il pino e hanno cominciato a usare la quercia.",
            "Dal parapetto distingui tre correnti diverse. Getti una foglia nella più lenta e la vedi arrivare per prima alla curva.",
            "Un filo di lana pende da una scheggia. A giudicare dalle impronte, il gregge che è passato qui doveva occupare tutto il ponte.",
            "Il ponte curva leggermente a monte. Devi arrivare al centro per vedere la riva da cui sei partito.",
            "La fune del parapetto è stata riparata con una cintura. La fibbia è ancora chiusa sull’ultimo buco.",
            "Un uomo sulla riva ti fa segno di fermarti. Aspetta che la trota abbocchi, poi ti concede il passaggio con un sorriso.",
            "L’acqua ha accumulato un intero inverno di rami contro il primo pilone. In cima al mucchio cresce una pianta di zucca."
        ]
        case .prairie: [
            "Il vento apre nell’erba un sentiero che dura un istante. Il cavallo ci entra proprio mentre si richiude.",
            "Una mandria lontana sembra una macchia d’inchiostro. Poi il terreno comincia a vibrare sotto gli stivali.",
            "Due solchi di carro ti fanno compagnia. A un bivio uno dei solchi diventa più profondo. Una ruota sta cedendo.",
            "Un falco resta fermo sopra la pista. Sotto di lui l’erba corre tutta nella stessa direzione.",
            "Una striscia di terra scura taglia l’erba. Segui per un po’ il solco di chi ha provato ad arare la prateria e ha cambiato idea.",
            "Un cane della prateria si alza per vederti meglio. Quando ti volti sono diventati undici, tutti nella stessa posizione.",
            "Ritrovi il segno di una ruota ferrata male. A ogni giro lascia una piccola mezzaluna nella polvere.",
            "L’odore della salvia sale sotto gli zoccoli. Ti basta chiudere gli occhi per rivedere la cucina di una casa lontana.",
            "Una lepre corre davanti al cavallo invece di scartare. Appena rallenti, rallenta anche lei.",
            "Su un rialzo trovi una sedia senza schienale. Qualcuno l’ha portata fin qui per guardare qualcosa, e ti fermi a cercarlo.",
            "La pista scompare sotto l’erba piegata. Affidi la strada al cavallo e lui la ritrova con una sicurezza che ti offende un poco.",
            "Una linea di polvere si muove all’orizzonte. La osservi a lungo prima di distinguere le corna di una mandria.",
            "Il vento ha riempito di semi le pieghe dei calzoni. Ne lasci cadere una manciata nel punto esatto in cui la pista si divide.",
            "Un pezzo di specchio piantato in cima a un palo manda lampi fra le colline. Un secondo lampo risponde da molto lontano.",
            "Conti i passi fra due vecchi pali. Sono cento esatti. Qualcuno ha misurato questa distesa prima di arrendersi.",
            "Un piccolo vortice di polvere si avvicina al sentiero. Lo attraversa, prende con sé una piuma e si scioglie nell’erba."
        ]
        case .canyon: [
            "La pista svolta sotto un muro di arenaria. Il cavallo sbuffa e dalla parete di fronte un altro cavallo gli risponde.",
            "La polvere rossa è entrata perfino nelle pieghe della carta. Passandoci il pollice disegni una strada nuova.",
            "Una vena bianca attraversa la rupe. La ritrovi dall’altra parte della gola, alla stessa altezza.",
            "La roccia conserva il calore. Una lucertola corre accanto allo zoccolo, poi sparisce in una fenditura.",
            "Le pareti si stringono sopra una lingua di sabbia. Scorgi l’impronta minuta di un topo e, subito dopo, il disegno perfetto di due ali.",
            "Un blocco di arenaria si è spezzato in due. Le metà sono così vicine che una lucertola le attraversa con un salto.",
            "Una fila di pietre nere indica il limite delle piene. La più alta ti arriva alla spalla mentre sei ancora in sella.",
            "Sotto uno sperone la polvere cambia colore. Basta un passo per passare dal rosso mattone al giallo del pane.",
            "Una pianta cresce a testa in giù da una fessura. Per raggiungere la luce ha fatto il giro completo della roccia.",
            "Ti fermi dove il sentiero fa gomito. Dal fondo arrivano zoccoli al galoppo. Sono i tuoi, tornati indietro con qualche istante di ritardo.",
            "Il vento ha scavato una nicchia all’altezza giusta per sedersi. Sul fondo è rimasta la cenere fredda di una pipa.",
            "Una colonna di pietra sembra un uomo col cappello. Il cavallo le tiene gli occhi addosso finché scompare dietro la curva.",
            "Le pietre rotolano sotto gli zoccoli e si fermano tutte nello stesso punto. Sotto il ghiaione senti scorrere l’acqua.",
            "In una pozza asciutta il fango si è diviso in piccole isole. In mezzo a una di esse è rimasta la traccia di una foglia.",
            "L’arenaria si sbriciola fra le dita. Ti pulisci sulla camicia e lasci il segno di una mano color ruggine.",
            "Due rondini entrano in una crepa della parete. Poco dopo ne escono così tante che perdi il conto."
        ]
        case .marsh: [
            "Un airone si alza dai giunchi. Per qualche battito d’ali il suo riflesso vola accanto a lui.",
            "Scendi di sella dove la pista cede. Con un ramo cerchi il fondo, un passo alla volta.",
            "Le rane tacciono al tuo passaggio. Quando riprendono, la prima voce arriva da molto più vicino di quanto pensassi.",
            "Tra le canne galleggia una piuma azzurra. Gira lenta nello stesso punto mentre la corrente le passa intorno.",
            "Le canne sono piegate in un arco basso. Sotto passa una piccola corrente che porta con sé fiori bianchi.",
            "Una tartaruga attraversa il sentiero. Il cavallo si ferma e la guarda raggiungere l’acqua con una pazienza che vorresti avere.",
            "Il terreno oscilla per un tratto. Cammini su radici intrecciate sopra uno specchio d’acqua di cui non vedi il fondo.",
            "Una rana salta sulla punta dello stivale. Resta lì per tre passi prima di rendersi conto che la riva si sta allontanando.",
            "C’è odore di menta selvatica. La trovi dove il fango arriva a metà dello zoccolo e le libellule si fermano a coppie.",
            "Sulla riva due impronte di stivali diventano due solchi paralleli. Qualcuno ha tirato una barca in secca da solo.",
            "Ogni tanto l’acqua fa una bolla grande come una moneta. Il cavallo la aspetta con le orecchie tese.",
            "Un nido galleggia fra le ninfee. È legato a una canna con un solo filo d’erba e tiene meglio di una barca all’ormeggio.",
            "La pista si divide in tre lingue di terra. Scegli quella che porta tracce di cervo e arrivi dall’altra parte con gli stivali asciutti.",
            "Una biscia disegna una S nell’acqua. Il riflesso delle canne impiega qualche istante a rimettersi diritto.",
            "Le anatre si lasciano portare dalla corrente fino a un tronco, poi tornano a nuoto nello stesso punto e ricominciano.",
            "Sotto una radice spuntano due occhi lucidi. Aspetti. Una lontra mette fuori la testa con un piccolo pesce fra i denti."
        ]
        }
    }

    var encounter: (opening: String, action: String, discovery: String, echo: String) {
        switch self {
        case .pass: ("Da un mucchio di pietre sporge un lembo di carta cerata. Il vento lo solleva a ogni raffica.",
                     "Ricostruisci l’ometto", "Sotto la carta trovi un elenco di nomi. L’ultimo è scritto a matita, con la stessa grafia del primo, vent’anni dopo.",
                     "Sul margine della tua carta disegni un mucchietto di pietre. Forse un giorno tornerai anche tu.")
        case .forest: ("Qualcuno ha inciso una scala di tacche nella corteccia. Accanto alla più bassa c’è una piccola mano impressa nella resina.",
                       "Segui le incisioni", "Sul retro del tronco trovi l’ultima tacca, alta quanto te. Una freccia punta a una capanna ormai inghiottita dai pini.",
                       "Prima di scendere di sella guardi il bordo del bosco. Ti chiedi quanto fosse alto quel bambino l’ultima estate.")
        case .bridge: ("Una lenza vibra sotto il parapetto. Il nodo è stretto attorno a un chiodo e tira ancora.",
                       "Recupera la lenza", "All’altro capo c’è una barchetta di corteccia. La rimetti in acqua oltre i pali e la guardi prendere il largo.",
                       "Pensi alla barchetta. A quest’ora potrebbe essere già oltre la prossima ansa.")
        case .prairie: ("In mezzo alla pista giace una ruota di carro. Da dietro il mozzo arriva un raspare sommesso.",
                        "Solleva la ruota", "Una lepre si libera e corre verso l’erba. Dopo pochi passi si volta, come se avesse dimenticato qualcosa.",
                        "Una macchia chiara balza fra le stoppie. Per un momento sei certo di riconoscerla.")
        case .canyon: ("Dal fondo di una spaccatura arrivano due note di flauto. Sempre le stesse, a intervalli irregolari.",
                       "Cerca il suonatore", "Trovi due canne infilate in una crepa. Il vento suona per chi percorre la gola. Ne raddrizzi una e l’accordo cambia.",
                       "All’arrivo ti sorprendi a fischiettare le due note della gola.")
        case .marsh: ("Una corda tesa fra i giunchi si muove a scatti. Sull’acqua si allargano cerchi sempre più piccoli.",
                      "Sciogli la corda", "Un airone ha una zampa presa nel cappio. Lo liberi. Ti resta accanto per un lungo istante, poi si alza in volo.",
                      "Sopra la pista passa un airone. Questa volta guardi come tiene le zampe.")
        }
    }
}

extension Journey {
    var encounter: TrailStory { TrailStory.story(storyID) }

    var passageIndex: Int {
        let seed = Int(id.uuid.0) + landscape.rawValue * 3
        return (seed + chapter) % landscape.passages.count
    }

    var passage: String {
        let line = landscape.passages[passageIndex]
        if chapter == 0 { return "Stringi il sottopancia e prendi la via di \(goal). " + line }
        if isEncounter { return encounter.opening }
        if chapter == chapters - 1 { return line + " Oltre la curva, la pista scende verso \(goal)." }
        return line
    }
}
