import Foundation

/// Distingue stati, amministrazioni e territori indigeni dell’America meridionale.
enum SouthAmericanOriginCatalog {

    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [

        // GRAN COLOMBIA

        HistoricalOrigin(
            id: "venezuela",
            name: "Dipartimento del Venezuela",
            region: .southAmerica,
            politicalStatus: .federation,
            historicalDescription:
                "Il Venezuela faceva parte della Repubblica di Colombia, comunemente conosciuta come Gran Colombia, fondata nel 1819. Il territorio corrispondeva in larga parte all'antica Capitaneria Generale del Venezuela. Caracas era uno dei principali centri politici e commerciali della regione.",
            playerDescription:
                "Sei originario di una terra di pianure, montagne e coste caraibiche. La popolazione comprende allevatori, commercianti, agricoltori, militari e comunità di origine diversa. Le conseguenze delle guerre d'indipendenza sono ancora profondamente presenti nella società.",
            sovereigntyDescription:
                "Dipartimento della Repubblica di Colombia, detta Gran Colombia. Non era uno Stato indipendente separato.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "new_granada",
            name: "Dipartimento di Cundinamarca",
            region: .southAmerica,
            politicalStatus: .federation,
            historicalDescription:
                "Il dipartimento di Cundinamarca faceva parte della Repubblica di Colombia. Il suo territorio comprendeva Bogotá, capitale della repubblica, e importanti aree dell'antico Vicereame della Nuova Granada.",
            playerDescription:
                "Sei nato nell'area degli altopiani andini, tra città coloniali, villaggi agricoli e importanti centri amministrativi. La regione conserva una forte eredità spagnola e una società attraversata dai cambiamenti politici successivi all'indipendenza.",
            sovereigntyDescription: "Dipartimento della Repubblica di Colombia, all'interno della Gran Colombia.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "ecuador",
            name: "Dipartimento dell'Ecuador",
            region: .southAmerica,
            politicalStatus: .federation,
            historicalDescription:
                "Il territorio dell'attuale Ecuador era organizzato nel dipartimento dell'Ecuador, appartenente alla Repubblica di Colombia. Comprendeva l'antica Audiencia di Quito e territori della regione andina e costiera.",
            playerDescription:
                "Sei originario di una terra di montagne vulcaniche, altopiani, foreste e città coloniali. Le comunità indigene, i proprietari terrieri e i centri commerciali costituiscono elementi importanti della società.",
            sovereigntyDescription:
                "Dipartimento della Repubblica di Colombia. L'Ecuador non era ancora una repubblica indipendente: la separazione dalla Gran Colombia avvenne nel 1830.",
            verificationStatus: .partial
        ),

        // STATI INDIPENDENTI

        HistoricalOrigin(
            id: "peru",
            name: "Repubblica del Perù",
            region: .southAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "Il Perù aveva proclamato la propria indipendenza nel 1821 e aveva consolidato la propria emancipazione dal dominio spagnolo dopo la battaglia di Ayacucho del 1824. Nel 1827 era una repubblica indipendente, attraversata da difficoltà politiche e militari.",
            playerDescription:
                "Sei nato in una terra dalla lunga storia, dove le antiche culture andine convivono con le istituzioni coloniali ereditate dalla dominazione spagnola. Le città, le comunità agricole e i commerci sono ancora segnati dalle conseguenze della guerra d'indipendenza.",
            sovereigntyDescription: "Repubblica indipendente e sovrana.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "bolivia",
            name: "Repubblica di Bolivia",
            region: .southAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "La Bolivia proclamò la propria indipendenza nel 1825, dopo la conclusione delle guerre d'indipendenza nell'Alto Perù. Il nuovo Stato nacque dai territori dell'antica Audiencia di Charcas e prese il nome da Simón Bolívar.",
            playerDescription:
                "Sei originario di una regione andina caratterizzata da altopiani, montagne, miniere e comunità indigene. L'economia è fortemente legata all'attività mineraria e alle tradizioni agricole locali.",
            sovereigntyDescription: "Repubblica indipendente dal 1825.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "brazil",
            name: "Impero del Brasile",
            region: .southAmerica,
            politicalStatus: .empire,
            historicalDescription:
                "Il Brasile dichiarò la propria indipendenza dal Portogallo nel 1822 e divenne un impero sotto Pedro I. Nel 1827 era uno Stato monarchico indipendente, con un territorio vastissimo e un'economia fortemente legata all'agricoltura, alle esportazioni e alla schiavitù.",
            playerDescription:
                "Sei nato in un territorio immenso, caratterizzato da città portuali, piantagioni, foreste tropicali, allevamenti e comunità di diversa origine. Le profonde disuguaglianze sociali e il sistema schiavista condizionano la vita quotidiana.",
            sovereigntyDescription: "Impero indipendente del Brasile, governato dall'imperatore Pedro I.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "paraguay",
            name: "Repubblica del Paraguay",
            region: .southAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "Il Paraguay aveva avviato il proprio processo d'indipendenza nel 1811, separandosi dall'autorità spagnola e rifiutando il controllo politico di Buenos Aires. Nel 1827 era governato da José Gaspar Rodríguez de Francia, che esercitava un potere fortemente centralizzato.",
            playerDescription:
                "Sei originario di una terra interna, lontana dalle principali rotte oceaniche, dove agricoltura, allevamento e navigazione fluviale sono fondamentali. La società è caratterizzata da un forte controllo politico e da rapporti commerciali limitati con l'estero.",
            sovereigntyDescription:
                "Repubblica indipendente de facto, con governo autonomo e senza riconoscimento diplomatico internazionale generalizzato nel periodo.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "chile",
            name: "Repubblica del Cile",
            region: .southAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "Il Cile aveva conquistato l'indipendenza dalla Spagna attraverso le guerre iniziate nel 1810 e consolidate con la vittoria patriota di Maipú nel 1818. Nel 1827 era una repubblica indipendente, con un territorio organizzato lungo la costa pacifica e la cordigliera delle Ande.",
            playerDescription:
                "Sei nato in una terra di valli agricole, città portuali, montagne e territori meridionali. La società comprende proprietari terrieri, allevatori, commercianti, marinai e comunità indigene.",
            sovereigntyDescription: "Repubblica indipendente.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "united_provinces_rio_de_la_plata",
            name: "Province Unite del Río de la Plata",
            region: .southAmerica,
            politicalStatus: .confederation,
            historicalDescription:
                "Le Province Unite del Río de la Plata erano nate dal processo rivoluzionario iniziato nel 1810 e avevano dichiarato formalmente l'indipendenza nel 1816. Nel 1827 il territorio era attraversato da forti divisioni politiche tra le province e da conflitti sull'organizzazione dello Stato.",
            playerDescription:
                "Sei originario delle regioni del Río de la Plata, dove grandi estancias, città commerciali, porti fluviali e campagne aperte caratterizzano la vita quotidiana. I gauchos, gli allevatori, i commercianti e i militari hanno un ruolo importante nella società.",
            sovereigntyDescription:
                "Entità politica indipendente derivata dalle Province Unite del Sud America. Nel 1827 l'organizzazione confederale era instabile e le province conservavano ampie autonomie.",
            verificationStatus: .partial
        ),

        // TERRITORI CONTESI E AMMINISTRAZIONI PROVINCIALI

        HistoricalOrigin(
            id: "cisplatina",
            name: "Provincia Cisplatina",
            region: .southAmerica,
            politicalStatus: .disputed,
            historicalDescription:
                "La Provincia Cisplatina era stata incorporata al Regno Unito di Portogallo, Brasile e Algarve nel 1821 e successivamente era entrata a far parte dell'Impero del Brasile. Nel 1825 iniziò un movimento rivoluzionario che mirava a separare il territorio dal dominio brasiliano e a unirlo alle Province Unite del Río de la Plata. Nel 1827 la guerra era ancora in corso.",
            playerDescription:
                "Sei originario di una terra di pascoli, grandi estancias, fiumi e insediamenti portuali. La regione è attraversata da conflitti politici e militari che coinvolgono brasiliani, rivoluzionari orientali e forze delle Province Unite.",
            sovereigntyDescription:
                "Provincia dell'Impero del Brasile, contestata dalle forze rivoluzionarie e dalle Province Unite del Río de la Plata. Non era ancora uno Stato indipendente.",
            verificationStatus: .partial
        ),

        // GUIANE

        HistoricalOrigin(
            id: "british_guiana",
            name: "Guiana Britannica",
            region: .southAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "La Guiana Britannica comprendeva territori coloniali sotto controllo britannico, in particolare gli insediamenti di Demerara, Essequibo e Berbice. Nel 1827 queste aree erano caratterizzate da piantagioni, commercio fluviale e un'economia basata anche sul lavoro degli schiavi.",
            playerDescription:
                "Sei nato in una regione tropicale attraversata da grandi fiumi, foreste e piantagioni. La società è caratterizzata dalla presenza di amministratori coloniali, proprietari terrieri, commercianti, lavoratori liberi e persone ridotte in schiavitù.",
            sovereigntyDescription:
                "Territori sotto amministrazione britannica. La colonia unificata della Guiana Britannica fu costituita soltanto nel 1831.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "dutch_guiana",
            name: "Guiana Olandese",
            region: .southAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "La Guiana Olandese, corrispondente in larga parte all'attuale Suriname, era una colonia dei Paesi Bassi. La sua economia si basava sulle piantagioni agricole, sul commercio e sul lavoro degli schiavi.",
            playerDescription:
                "Sei originario di una terra tropicale di foreste, fiumi e piantagioni. Paramaribo rappresenta il principale centro urbano e commerciale, mentre nelle campagne la società è profondamente condizionata dal sistema coloniale.",
            sovereigntyDescription: "Colonia sotto sovranità dei Paesi Bassi.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "french_guiana",
            name: "Guiana Francese",
            region: .southAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "La Guiana Francese era un territorio coloniale amministrato dalla Francia, con Cayenna come principale centro urbano. La regione aveva una popolazione ridotta rispetto alle grandi aree del continente e un'economia legata alle attività agricole, commerciali e amministrative.",
            playerDescription:
                "Sei nato in un territorio tropicale affacciato sull'Atlantico, tra foreste, fiumi e piccoli insediamenti. La presenza delle istituzioni francesi e il sistema coloniale influenzano la vita della popolazione.",
            sovereigntyDescription: "Colonia francese sotto sovranità della Francia.",
            verificationStatus: .partial
        ),

        // TERRITORI INDIGENI

        HistoricalOrigin(
            id: "araucania_mapuche",
            name: "Territori Mapuche e Araucania",
            region: .southAmerica,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "I territori mapuche si estendevano a sud delle aree effettivamente amministrate dal governo cileno, comprendendo vaste regioni dell'Araucania. Le comunità mapuche mantenevano strutture politiche, sociali e militari autonome, resistendo all'espansione degli Stati sorti dopo l'indipendenza.",
            playerDescription:
                "Sei nato in una terra di foreste, fiumi, montagne e comunità legate alla propria autonomia. Le relazioni familiari, le autorità locali, l'allevamento e la difesa del territorio hanno un'importanza centrale nella vita quotidiana.",
            sovereigntyDescription:
                "Territori abitati da comunità mapuche autonome, non pienamente sottoposte alla sovranità effettiva della Repubblica del Cile.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "patagonia_indigenous",
            name: "Patagonia indigena",
            region: .southAmerica,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "La Patagonia era abitata da numerose popolazioni indigene, tra cui comunità mapuche, tehuelche, pampa e altre società locali. Nel 1827 vaste aree della regione non erano sottoposte a un controllo statale effettivo e conservavano organizzazioni territoriali e sociali autonome.",
            playerDescription:
                "Sei originario di una regione immensa e scarsamente popolata da insediamenti europei, caratterizzata da pianure, montagne, coste e territori di caccia. La conoscenza dell'ambiente e i rapporti tra comunità sono fondamentali per la sopravvivenza.",
            sovereigntyDescription:
                "Territori indigeni con differenti autorità e organizzazioni locali. Non costituivano un unico Stato nazionale.",
            verificationStatus: .partial
        )

    ]

    static func origins(in region: HistoricalRegion) -> [HistoricalOrigin] {
        all.filter { $0.region == region }
    }

    static func origin(withID id: String) -> HistoricalOrigin? {
        all.first { $0.id == id }
    }
}
