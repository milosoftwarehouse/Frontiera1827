import Foundation

/// Raccoglie le origini del Medio Oriente disponibili per il personaggio.
enum MiddleEasternOriginCatalog {
    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [
        HistoricalOrigin(
            id: "ottoman_empire_middle_east",
            name: "Impero ottomano",
            region: .middleEast,
            politicalStatus: .empire,
            historicalDescription:
                "L'Impero ottomano è una delle principali potenze del mondo. Nel 1827 controlla vasti territori del Medio Oriente, comprendenti l'Anatolia, la Siria, la Palestina, la Mesopotamia e il territorio dell'Hejaz, sebbene il livello di controllo effettivo vari considerevolmente da una regione all'altra.",
            playerDescription:
                "Provieni dai territori sottoposti all'autorità del sultano ottomano. La tua terra è attraversata da mercanti, soldati, funzionari, pellegrini e comunità di numerose culture.",
            sovereigntyDescription:
                "Impero sovrano guidato dalla dinastia ottomana. Le province mediorientali sono amministrate attraverso governatori e autorità locali, con differenti livelli di autonomia.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "egypt_muhammad_ali",
            name: "Egitto di Muhammad Ali",
            region: .middleEast,
            politicalStatus: .territory,
            historicalDescription:
                "L'Egitto è formalmente una provincia dell'Impero ottomano, ma sotto Muhammad Ali Pascià ha sviluppato una notevole autonomia politica e militare. Il governo conduce importanti riforme amministrative, militari ed economiche e mantiene ambizioni espansionistiche nella regione.",
            playerDescription:
                "Provieni dall'Egitto governato da Muhammad Ali. Una terra attraversata dal Nilo, caratterizzata da città antiche, commerci, attività agricole e un potere politico in trasformazione.",
            sovereigntyDescription:
                "Formalmente soggetto alla sovranità ottomana, ma governato autonomamente da Muhammad Ali Pascià. Non è uno Stato indipendente riconosciuto.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "qajar_persia",
            name: "Persia dei Qajar",
            region: .middleEast,
            politicalStatus: .kingdom,
            historicalDescription:
                "La Persia è governata dalla dinastia Qajar. Sotto Fath-Ali Shah, il regno affronta le conseguenze delle guerre contro l'Impero russo e cerca di consolidare il proprio controllo sui territori interni e sulle province periferiche.",
            playerDescription:
                "Provieni dal Regno di Persia, una terra di antiche città, grandi tradizioni commerciali, cultura raffinata e territori che si estendono dagli altopiani alle regioni desertiche.",
            sovereigntyDescription:
                "Monarchia sovrana governata dalla dinastia Qajar. La Persia mantiene una propria indipendenza politica.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "second_saudi_state",
            name: "Emirato del Najd",
            region: .middleEast,
            politicalStatus: .territory,
            historicalDescription:
                "Dopo la caduta del primo Stato saudita nel 1818, Turki ibn Abdullah ricostituisce il potere saudita nel Najd a partire dal 1824, stabilendo il proprio centro politico a Riyadh. Nel 1827 il nuovo Stato è ancora in fase di consolidamento.",
            playerDescription:
                "Provieni dall'interno della penisola arabica, da una regione di oasi, insediamenti fortificati, rotte carovaniere e comunità tribali.",
            sovereigntyDescription:
                "Entità politica autonoma guidata dalla famiglia Al Saud. Il suo controllo territoriale è in fase di ricostruzione e non coincide con i confini dell'Arabia Saudita moderna.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "yemen_zaidi_imamate",
            name: "Imamato Zaydita dello Yemen",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Nello Yemen settentrionale l'autorità politica e religiosa è esercitata dall'Imam Zaydita. Il territorio mantiene una sostanziale autonomia rispetto all'Impero ottomano, nonostante le rivendicazioni ottomane sulla regione.",
            playerDescription:
                "Provieni dalle montagne e dagli altopiani dello Yemen, una regione caratterizzata da antiche città, villaggi fortificati, agricoltura montana e tradizioni religiose radicate.",
            sovereigntyDescription:
                "Autorità politico-religiosa locale autonoma. Il potere dell'Imam si esercita soprattutto nello Yemen settentrionale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "muscat_oman",
            name: "Sultanato di Muscat e Oman",
            region: .middleEast,
            politicalStatus: .sovereignState,
            historicalDescription:
                "Il Sultanato di Muscat e Oman è governato dalla dinastia Al Bu Sa'id. Il sultano mantiene il controllo di Muscat e di importanti territori costieri, mentre la regione interna presenta equilibri politici e religiosi distinti. I domini omaniti conservano inoltre interessi commerciali nell'Oceano Indiano.",
            playerDescription:
                "Provieni dalle terre dell'Oman, tra montagne, deserti, porti commerciali e rotte marittime che collegano la penisola arabica all'Africa orientale e all'Asia.",
            sovereigntyDescription:
                "Sultanato autonomo governato dalla dinastia Al Bu Sa'id. Il controllo politico del sultano non è uniforme su tutto il territorio omanita.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "kuwait_sheikhdom",
            name: "Sheikhdom del Kuwait",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Il Kuwait è governato dalla famiglia Al Sabah, che esercita la propria autorità su una comunità commerciale e marittima affacciata sul Golfo Persico. La città costituisce un importante punto di collegamento tra le rotte commerciali della penisola arabica e la Mesopotamia.",
            playerDescription:
                "Provieni da una comunità costiera legata alla navigazione, alla pesca, al commercio marittimo e alle carovane che attraversano l'entroterra.",
            sovereigntyDescription:
                "Sheikhdom governato dalla famiglia Al Sabah, dotato di autonomia locale e inserito in un complesso sistema di relazioni regionali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "bahrain_sheikhdom",
            name: "Sheikhdom del Bahrain",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Le isole del Bahrain sono governate dalla famiglia Al Khalifa. La regione è caratterizzata da attività commerciali marittime, pesca delle perle e rapporti politici con le potenze e le comunità della costa del Golfo Persico.",
            playerDescription:
                "Provieni da un arcipelago commerciale del Golfo Persico, dove la vita è strettamente legata al mare, alla pesca, alla navigazione e agli scambi.",
            sovereigntyDescription:
                "Autorità locale governata dalla famiglia Al Khalifa. I rapporti con le potenze regionali e con la Gran Bretagna influenzano gli equilibri politici dell'area.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "qatar_tribal_communities",
            name: "Penisola del Qatar",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "La penisola del Qatar è abitata da comunità tribali e costiere organizzate attorno a differenti autorità locali. Non esiste ancora uno Stato unitario paragonabile all'attuale Qatar. La regione è coinvolta negli equilibri politici del Golfo Persico.",
            playerDescription:
                "Provieni da una penisola desertica affacciata sul Golfo Persico, abitata da comunità legate alla pesca, alla navigazione, all'allevamento e ai commerci.",
            sovereigntyDescription:
                "Territorio caratterizzato da autorità tribali locali, senza un governo unitario indipendente corrispondente allo Stato moderno.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "trucial_coast",
            name: "Costa della Tregua",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "La costa meridionale del Golfo Persico è suddivisa tra diversi sheikhdom e comunità tribali. Dopo il trattato marittimo del 1820 con la Gran Bretagna, i rapporti tra i governanti locali e la potenza britannica assumono un'importanza crescente.",
            playerDescription:
                "Provieni dalle comunità costiere della penisola arabica, in una regione di porti, insediamenti marittimi, pesca delle perle e rotte commerciali.",
            sovereigntyDescription:
                "Non costituisce uno Stato unitario. Comprende differenti autorità locali legate da accordi marittimi con la Gran Bretagna.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "hejaz_sherifate_mecca",
            name: "Sharifato della Mecca",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Nell'Hejaz il potere locale è esercitato dagli Sharif della Mecca, appartenenti alla dinastia hascemita. Le città sante di Mecca e Medina hanno un'importanza religiosa e politica straordinaria. L'autorità ottomana è presente nella regione, ma il governo locale conserva un ruolo significativo.",
            playerDescription:
                "Provieni dall'Hejaz, terra delle città sante, delle rotte dei pellegrini e delle carovane che attraversano la penisola arabica.",
            sovereigntyDescription:
                "Autorità locale degli Sharif della Mecca, operante entro la sfera di sovranità ottomana.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "ottoman_syria",
            name: "Provincia ottomana di Siria",
            region: .middleEast,
            politicalStatus: .territory,
            historicalDescription:
                "La Siria ottomana comprende importanti città e territori del Levante. Damasco rappresenta uno dei principali centri amministrativi, commerciali e religiosi della regione. Il territorio è inserito nella struttura provinciale dell'Impero ottomano.",
            playerDescription:
                "Provieni dalle terre del Levante, tra città antiche, mercati, campagne agricole, montagne e importanti vie carovaniere.",
            sovereigntyDescription:
                "Territorio amministrato nell'ambito dell'Impero ottomano. Non costituisce uno Stato sovrano indipendente.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "ottoman_baghdad",
            name: "Provincia ottomana di Baghdad",
            region: .middleEast,
            politicalStatus: .territory,
            historicalDescription:
                "La provincia di Baghdad è un importante centro amministrativo ottomano della Mesopotamia. La città di Baghdad conserva una posizione strategica lungo il sistema fluviale del Tigri e dell'Eufrate e rappresenta un nodo fondamentale per i collegamenti commerciali regionali.",
            playerDescription:
                "Provieni dalla Mesopotamia, una terra di fiumi, pianure fertili, città storiche e antiche rotte commerciali.",
            sovereigntyDescription:
                "Provincia dell'Impero ottomano, amministrata da un governatore nominato dall'autorità imperiale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "ottoman_basra",
            name: "Provincia ottomana di Bassora",
            region: .middleEast,
            politicalStatus: .territory,
            historicalDescription:
                "La regione di Bassora occupa una posizione strategica nella Mesopotamia meridionale, vicino alla confluenza dei grandi corsi d'acqua e alle rotte che conducono al Golfo Persico. Il territorio è legato ai commerci fluviali e marittimi.",
            playerDescription:
                "Provieni dalle terre meridionali della Mesopotamia, tra paludi, fiumi, insediamenti commerciali e porti collegati al Golfo Persico.",
            sovereigntyDescription:
                "Territorio sottoposto all'autorità ottomana, con equilibri locali che possono limitare il controllo effettivo del governo provinciale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "soran_kurdish_principality",
            name: "Principato curdo di Soran",
            region: .middleEast,
            politicalStatus: .principality,
            historicalDescription:
                "Il principato di Soran è una delle realtà politiche curde dell'area montuosa compresa tra la Mesopotamia settentrionale e l'altopiano iranico. Nel primo Ottocento il principato mantiene una significativa autonomia sotto la propria dinastia governante.",
            playerDescription:
                "Provieni dalle regioni montuose curde, caratterizzate da villaggi fortificati, pascoli, tradizioni tribali e territori difficili da attraversare.",
            sovereigntyDescription:
                "Principato locale con autonomia variabile e rapporti di dipendenza e rivalità con le potenze regionali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "bab an_kurdish_principality",
            name: "Principato curdo di Baban",
            region: .middleEast,
            politicalStatus: .principality,
            historicalDescription:
                "Il principato di Baban è una realtà politica curda dell'area di Sulaymaniyya, nella regione montuosa a sud-est dell'attuale Kurdistan iracheno. La dinastia locale esercita un potere significativo, mantenendo rapporti complessi con l'Impero ottomano e con la Persia.",
            playerDescription:
                "Provieni dalle montagne e dagli insediamenti curdi di Baban, una regione di commerci locali, allevamento, agricoltura e tradizioni claniche.",
            sovereigntyDescription:
                "Principato curdo dotato di autonomia locale, inserito negli equilibri tra le potenze ottomana e persiana.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "asir_local_principalities",
            name: "Principati dell'Asir",
            region: .middleEast,
            politicalStatus: .localAuthority,
            historicalDescription:
                "La regione montuosa dell'Asir, nella parte sud-occidentale della penisola arabica, è caratterizzata da comunità e autorità locali che esercitano forme differenti di autonomia. I rapporti politici con lo Yemen, il Najd e le potenze regionali sono mutevoli.",
            playerDescription:
                "Provieni dalle montagne dell'Arabia sud-occidentale, tra villaggi fortificati, altopiani agricoli e comunità legate alle tradizioni locali.",
            sovereigntyDescription: "Insieme di autorità locali e comunità autonome, non un unico Stato centralizzato.",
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
