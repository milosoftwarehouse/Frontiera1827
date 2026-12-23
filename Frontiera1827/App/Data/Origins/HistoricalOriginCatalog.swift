import Foundation

/// Riunisce i cataloghi regionali e consente di cercare una singola origine.
enum HistoricalOriginCatalog {
    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [
        HistoricalOrigin(
            id: "united_states",
            name: "Stati Uniti d'America",
            region: .northAmerica,
            politicalStatus: .federation,
            historicalDescription:
                "Nel 1827 gli Stati Uniti sono una repubblica federale composta da 24 Stati. Il territorio nazionale si estende verso ovest, mentre nuove regioni vengono organizzate come territori federali.",
            playerDescription:
                "Nascere negli Stati Uniti significa crescere in una giovane nazione in espansione, dove le comunità della costa atlantica convivono con insediamenti sempre più lontani verso occidente.",
            sovereigntyDescription:
                "Repubblica federale indipendente. Il governo federale convive con i governi dei singoli Stati e delle amministrazioni territoriali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "haiti",
            name: "Repubblica di Haiti",
            region: .northAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "Haiti è una repubblica indipendente nata dalla rivoluzione haitiana. Nel 1827 è governata dal presidente Jean-Pierre Boyer e comprende la parte occidentale dell'isola di Hispaniola.",
            playerDescription:
                "Nascere ad Haiti significa appartenere a una nazione nata da una rivoluzione, impegnata a difendere la propria indipendenza e a costruire il proprio futuro.",
            sovereigntyDescription: "Repubblica indipendente sotto il governo del presidente Jean-Pierre Boyer.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "upper_canada",
            name: "Alto Canada",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "L'Alto Canada è una colonia britannica situata principalmente nell'area degli attuali Ontario meridionali. Possiede istituzioni legislative coloniali e una popolazione composta da comunità di diversa provenienza.",
            playerDescription:
                "Nascere nell'Alto Canada significa crescere tra foreste, insediamenti agricoli e comunità di coloni, in una regione ancora legata alla Corona britannica.",
            sovereigntyDescription: "Colonia britannica amministrata separatamente dal Basso Canada.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "lower_canada",
            name: "Basso Canada",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "Il Basso Canada comprende gran parte dell'attuale Québec meridionale e territori del Labrador secondo le delimitazioni amministrative del periodo. La sua popolazione comprende una forte presenza francofona.",
            playerDescription:
                "Nascere nel Basso Canada significa crescere in una terra dove lingua e tradizioni francesi convivono con le istituzioni britanniche e con le comunità lungo il San Lorenzo.",
            sovereigntyDescription: "Colonia britannica dotata di proprie istituzioni legislative.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "nova_scotia",
            name: "Nuova Scozia",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "La Nuova Scozia è una colonia britannica marittima dell'Atlantico settentrionale. Comprende anche l'isola di Cape Breton, riunita amministrativamente alla colonia nel 1820.",
            playerDescription:
                "Nascere in Nuova Scozia significa crescere in una regione di porti, pesca, navigazione e comunità legate al mare.",
            sovereigntyDescription:
                "Colonia britannica. Cape Breton è nuovamente amministrata insieme alla Nuova Scozia dal 1820.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "new_brunswick",
            name: "Nuovo Brunswick",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "Il Nuovo Brunswick è una colonia britannica autonoma sul piano amministrativo dal 1784, separata dalla Nuova Scozia. Le sue comunità sono distribuite tra insediamenti costieri e territori interni.",
            playerDescription:
                "Nascere nel Nuovo Brunswick significa crescere in una terra di foreste, fiumi e insediamenti coloniali, dove il commercio e la vita di frontiera hanno un ruolo importante.",
            sovereigntyDescription: "Colonia britannica distinta dalla Nuova Scozia.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "prince_edward_island",
            name: "Isola del Principe Edoardo",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "L'Isola del Principe Edoardo, precedentemente chiamata Isola di San Giovanni, è una colonia britannica separata amministrativamente dalla Nuova Scozia nel 1769.",
            playerDescription:
                "Nascere sull'isola significa crescere in una comunità insulare, tra agricoltura, pesca, piccoli porti e rotte marittime dell'Atlantico.",
            sovereigntyDescription: "Colonia britannica con amministrazione distinta.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "newfoundland",
            name: "Terranova e costa del Labrador",
            region: .northAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "Terranova è una colonia britannica che comprende l'isola e, dal trasferimento amministrativo del 1809, la costa del Labrador. Nel 1827 non dispone ancora di un'assemblea rappresentativa.",
            playerDescription:
                "Nascere a Terranova o lungo la costa del Labrador significa crescere in una regione aspra, dove pesca, navigazione e condizioni climatiche influenzano profondamente la vita quotidiana.",
            sovereigntyDescription:
                "Colonia britannica. La costa del Labrador è amministrativamente associata a Terranova dal 1809.",
            verificationStatus: .verified
        ),
        HistoricalOrigin(
            id: "ruperts_land",
            name: "Terra di Rupert",
            region: .northAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "La Terra di Rupert è un vastissimo territorio del bacino idrografico della Baia di Hudson, concesso alla Hudson's Bay Company. Non è una colonia britannica amministrata come le province costiere.",
            playerDescription:
                "Nascere nella Terra di Rupert significa crescere in un territorio immenso, segnato da fiumi, foreste, commerci di pellicce e relazioni con le popolazioni indigene.",
            sovereigntyDescription:
                "Territorio sotto la sovranità britannica e amministrato dalla Hudson's Bay Company in virtù della concessione reale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "northwest_territories_british",
            name: "Territori del Nord-Ovest britannici",
            region: .northAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "La denominazione indica i vasti possedimenti britannici a nord e a ovest delle colonie canadesi, distinti dalla Terra di Rupert e caratterizzati da una presenza europea limitata e da numerose popolazioni indigene.",
            playerDescription:
                "Nascere in questi territori significa appartenere a una terra remota, dove le grandi distanze, i corsi d'acqua e le conoscenze delle comunità locali determinano gli spostamenti e la sopravvivenza.",
            sovereigntyDescription:
                "Possedimenti britannici. I confini e le competenze amministrative non corrispondono ai moderni Territori del Nord-Ovest.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "oregon_country",
            name: "Oregon Country",
            region: .northAmerica,
            politicalStatus: .disputed,
            historicalDescription:
                "L'Oregon Country è una vasta regione a ovest delle Montagne Rocciose rivendicata da Stati Uniti e Gran Bretagna. La convenzione del 1818 ne aveva stabilito l'occupazione congiunta. La nuova convenzione firmata nel 1827 non era ancora entrata in vigore alla fine di quell'anno.",
            playerDescription:
                "Nascere nell'Oregon Country significa crescere in una terra lontana dai principali centri di potere, dove le rivendicazioni internazionali si intrecciano con la presenza delle popolazioni native e dei commercianti.",
            sovereigntyDescription:
                "Territorio oggetto di rivendicazioni britanniche e statunitensi, con regime di occupazione congiunta previsto dalla convenzione del 1818.",
            verificationStatus: .verified
        )
    ]

    static func origins(in region: HistoricalRegion) -> [HistoricalOrigin] {
        all.filter { $0.region == region }
    }

    static func origin(withID id: String) -> HistoricalOrigin? {
        all.first { $0.id == id }
    }
}
