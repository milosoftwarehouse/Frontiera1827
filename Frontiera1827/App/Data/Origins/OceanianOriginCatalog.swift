import Foundation

/// Raccoglie le origini dell’Oceania disponibili per il personaggio.
enum OceanianOriginCatalog {
    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [
        HistoricalOrigin(
            id: "new_south_wales",
            name: "Colonia del Nuovo Galles del Sud",
            region: .oceania,
            politicalStatus: .colony,
            historicalDescription:
                "Il Nuovo Galles del Sud è una colonia britannica fondata nel 1788. Nel 1827 il suo insediamento europeo è concentrato soprattutto lungo la costa orientale australiana. Sydney è il principale centro amministrativo e commerciale della colonia.",
            playerDescription:
                "Provieni dalla colonia britannica del Nuovo Galles del Sud, una terra di insediamenti costieri, porti, fattorie, stazioni agricole e territori ancora poco conosciuti dai coloni europei.",
            sovereigntyDescription:
                "Colonia britannica amministrata dalla Corona attraverso un governatore. La sovranità britannica rivendicata sulla regione non elimina la presenza e i diritti delle popolazioni aborigene.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "van_diemens_land",
            name: "Terra di Van Diemen",
            region: .oceania,
            politicalStatus: .colony,
            historicalDescription:
                "La Terra di Van Diemen, oggi Tasmania, è una colonia britannica separata amministrativamente dal Nuovo Galles del Sud dal 1825. La presenza europea è legata soprattutto agli insediamenti agricoli e alle strutture penali britanniche.",
            playerDescription:
                "Provieni da un'isola meridionale caratterizzata da foreste, montagne, coste frastagliate e insediamenti coloniali britannici.",
            sovereigntyDescription:
                "Colonia britannica amministrata dalla Corona. L'isola è abitata da popolazioni aborigene con proprie tradizioni e organizzazioni territoriali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "norfolk_island",
            name: "Isola Norfolk",
            region: .oceania,
            politicalStatus: .territory,
            historicalDescription:
                "L'isola Norfolk è un possedimento britannico utilizzato anche come colonia penale. Nel 1827 è presente un insediamento carcerario, inserito nel sistema amministrativo del Nuovo Galles del Sud.",
            playerDescription:
                "Provieni da una piccola isola dell'Oceano Pacifico, isolata dalle principali rotte continentali e caratterizzata da una presenza britannica legata al sistema penale.",
            sovereigntyDescription:
                "Territorio britannico amministrato nell'ambito del sistema coloniale del Nuovo Galles del Sud.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "aboriginal_australian_polities",
            name: "Popolazioni aborigene australiane",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Il continente australiano è abitato da numerose popolazioni aborigene, organizzate in comunità, gruppi linguistici e sistemi territoriali distinti. Le relazioni con i coloni britannici variano da una regione all'altra e sono spesso segnate da conflitti, espulsioni e perdita delle terre tradizionali.",
            playerDescription:
                "Provieni da una delle numerose comunità aborigene australiane, legate a territori ancestrali, tradizioni spirituali, conoscenze ambientali e strutture sociali proprie.",
            sovereigntyDescription:
                "Non esiste un'unica entità politica aborigena continentale. Le comunità possiedono sistemi distinti di appartenenza territoriale e autorità tradizionali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "hawaiian_kingdom",
            name: "Regno delle Hawaii",
            region: .oceania,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno delle Hawaii è stato unificato sotto Kamehameha I e nel 1827 è governato da Kamehameha III. L'arcipelago mantiene una propria struttura monarchica e intrattiene rapporti diplomatici e commerciali con le potenze straniere.",
            playerDescription:
                "Provieni dalle isole Hawaii, un arcipelago del Pacifico caratterizzato da una monarchia indigena, attività agricole, navigazione e intensi contatti con mercanti e visitatori stranieri.",
            sovereigntyDescription:
                "Regno indipendente governato dalla dinastia Kamehameha. La sovranità hawaiana è mantenuta nonostante la crescente presenza commerciale e religiosa straniera.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "new_zealand_maori_polities",
            name: "Territori delle comunità Māori",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "La Nuova Zelanda è abitata da numerosi iwi e hapū Māori, comunità dotate di proprie strutture sociali, autorità, alleanze e territori. Nel 1827 non esiste uno Stato neozelandese unitario. I rapporti con i commercianti e i missionari europei sono in espansione.",
            playerDescription:
                "Provieni da una comunità Māori, in una terra di foreste, montagne, coste e villaggi fortificati. La tua appartenenza territoriale e familiare determina importanti legami sociali.",
            sovereigntyDescription:
                "L'autorità politica è distribuita tra iwi e hapū. Non esiste un governo nazionale unitario né una sovranità britannica formalmente stabilita sull'intera Nuova Zelanda.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "tahiti_pomare_kingdom",
            name: "Regno di Tahiti",
            region: .oceania,
            politicalStatus: .kingdom,
            historicalDescription:
                "Tahiti è governata dalla dinastia Pomare. Nel 1827 la sovrana è Pomare IV, salita al potere dopo la morte di Pomare III. Il regno attraversa una fase di trasformazione politica e religiosa, mentre aumentano i rapporti con missionari e naviganti europei.",
            playerDescription:
                "Provieni dall'isola di Tahiti, una terra di valli tropicali, montagne vulcaniche, villaggi costieri e comunità legate alla monarchia Pomare.",
            sovereigntyDescription:
                "Monarchia insulare governata dalla dinastia Pomare. Nel 1827 Tahiti non è ancora un protettorato francese.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "tonga_polities",
            name: "Isole Tonga",
            region: .oceania,
            politicalStatus: .localAuthority,
            historicalDescription:
                "L'arcipelago delle Tonga è caratterizzato da una struttura politica tradizionale legata a dinastie, titoli nobiliari e autorità locali. Il potere è distribuito tra differenti centri di influenza e nel 1827 non esiste ancora il regno centralizzato che emergerà successivamente sotto Taufa'ahau.",
            playerDescription:
                "Provieni dalle isole Tonga, una società insulare organizzata attorno a legami familiari, autorità tradizionali, navigazione e attività agricole.",
            sovereigntyDescription:
                "Insieme di autorità e strutture politiche locali. La successiva unificazione monarchica tongana non è ancora avvenuta.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "samoan_polities",
            name: "Isole Samoa",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Samoa sono abitate da comunità organizzate attraverso legami familiari, titoli tradizionali e alleanze tra autorità locali. Il potere è distribuito tra differenti gruppi e non esiste uno Stato unitario centralizzato.",
            playerDescription:
                "Provieni da una comunità samoana, in un arcipelago di villaggi costieri, foreste tropicali, coltivazioni e rotte di navigazione tra le isole.",
            sovereigntyDescription:
                "Le isole sono organizzate attraverso autorità tradizionali e alleanze locali, senza un governo nazionale unitario.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "fiji_polities",
            name: "Isole Figi",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "L'arcipelago delle Figi è suddiviso tra numerose comunità e autorità tradizionali. I capi locali esercitano il proprio potere attraverso relazioni familiari, alleanze, rivalità e controllo dei territori insulari. Non esiste ancora uno Stato figiano unitario.",
            playerDescription:
                "Provieni dalle isole Figi, una regione di foreste tropicali, villaggi, coste e comunità legate alla navigazione e alle tradizioni locali.",
            sovereigntyDescription:
                "Le isole sono governate da differenti autorità indigene. Non esiste un governo nazionale centralizzato nel 1827.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "marquesas_polities",
            name: "Isole Marchesi",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Marchesi sono abitate da comunità polinesiane organizzate in gruppi locali, con proprie gerarchie, tradizioni e rapporti territoriali. L'arcipelago non è riunito sotto un'unica autorità politica.",
            playerDescription:
                "Provieni dalle isole Marchesi, un arcipelago vulcanico caratterizzato da vallate profonde, villaggi, tradizioni marittime e comunità indipendenti.",
            sovereigntyDescription:
                "Pluralità di comunità e autorità locali, senza un governo unitario dell'intero arcipelago.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "cook_islands_polities",
            name: "Isole Cook",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Cook sono abitate da comunità polinesiane con differenti strutture di autorità tradizionale. I rapporti tra i capi locali, le famiglie e le comunità insulari costituiscono la base dell'organizzazione politica.",
            playerDescription:
                "Provieni da una delle isole dell'arcipelago Cook, in una società legata alla navigazione, alla pesca, all'agricoltura e ai rapporti tra comunità.",
            sovereigntyDescription:
                "Le isole sono organizzate attraverso autorità tradizionali locali. Non esiste uno Stato unitario nel 1827.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "society_islands_polities",
            name: "Arcipelago delle Isole della Società",
            region: .oceania,
            politicalStatus: .localAuthority,
            historicalDescription:
                "L'arcipelago delle Isole della Società comprende Tahiti e altre isole polinesiane. Le diverse comunità sono governate da autorità locali e dinastie insulari, con rapporti politici e culturali che non corrispondono a un unico Stato.",
            playerDescription:
                "Provieni da una delle isole della Società, tra comunità costiere, montagne vulcaniche, coltivazioni tropicali e tradizioni polinesiane.",
            sovereigntyDescription:
                "Le strutture politiche variano da isola a isola. Tahiti possiede una propria monarchia, mentre altre isole mantengono autorità locali distinte.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "caroline_islands_polities",
            name: "Isole Caroline",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Caroline sono abitate da numerose comunità micronesiane, organizzate attraverso sistemi locali di autorità, legami familiari e reti di navigazione. Le diverse isole mantengono tradizioni e strutture politiche proprie.",
            playerDescription:
                "Provieni da una delle isole Caroline, in una regione di atolli, lagune, villaggi e rotte marittime che collegano comunità distanti.",
            sovereigntyDescription:
                "Pluralità di comunità indigene e autorità locali, senza un governo unitario dell'arcipelago.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "marshall_islands_polities",
            name: "Isole Marshall",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Marshall sono abitate da comunità micronesiane organizzate attraverso sistemi tradizionali di autorità e appartenenza territoriale. I rapporti tra gli atolli si basano su legami familiari, navigazione e alleanze locali.",
            playerDescription:
                "Provieni da un arcipelago di atolli e lagune, dove la vita dipende dal mare, dalla pesca, dalla navigazione e dalle relazioni tra comunità.",
            sovereigntyDescription:
                "Le isole sono organizzate attraverso autorità indigene locali, senza uno Stato centralizzato.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "caroline_palawan_micronesia",
            name: "Comunità della Micronesia occidentale",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Nella Micronesia occidentale, comprese le isole di Palau, Yap e le regioni circostanti, esistono differenti comunità con proprie strutture sociali, autorità e reti commerciali marittime.",
            playerDescription:
                "Provieni dalle isole della Micronesia occidentale, dove la navigazione tradizionale, i rapporti tra clan e le conoscenze del mare sono elementi fondamentali della vita quotidiana.",
            sovereigntyDescription:
                "Comunità indigene organizzate in differenti sistemi politici locali, senza un'unica entità statale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "papua_new_guinea_polities",
            name: "Territori della Nuova Guinea",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "La Nuova Guinea è abitata da numerose popolazioni con lingue, tradizioni e strutture sociali differenti. Gran parte dell'isola non è sottoposta a un controllo coloniale europeo effettivo e mantiene organizzazioni territoriali indigene.",
            playerDescription:
                "Provieni dalla Nuova Guinea, una terra di foreste pluviali, montagne, fiumi e comunità indipendenti, spesso separate da territori difficili da attraversare.",
            sovereigntyDescription:
                "Non esiste un governo unitario dell'isola. Le comunità locali mantengono proprie autorità e strutture sociali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "solomon_islands_polities",
            name: "Isole Salomone",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Le isole Salomone sono abitate da numerose comunità melanesiane, distribuite tra le diverse isole dell'arcipelago. Le strutture sociali e politiche sono locali e non esiste un'autorità centrale comune.",
            playerDescription:
                "Provieni dalle isole Salomone, tra foreste tropicali, villaggi costieri, montagne e comunità legate alla pesca e alla navigazione.",
            sovereigntyDescription: "Pluralità di comunità indigene e autorità locali, senza uno Stato unitario.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "vanuatu_polities",
            name: "Isole delle Nuove Ebridi",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "L'arcipelago delle Nuove Ebridi, oggi Vanuatu, è abitato da numerose comunità melanesiane con lingue e strutture sociali differenti. Nel 1827 non esiste un'amministrazione coloniale unitaria sull'arcipelago.",
            playerDescription:
                "Provieni da una delle isole delle Nuove Ebridi, tra foreste tropicali, villaggi, coste vulcaniche e comunità legate alle tradizioni locali.",
            sovereigntyDescription:
                "Le isole sono organizzate attraverso differenti autorità indigene e sistemi locali di appartenenza territoriale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "new_caledonia_polities",
            name: "Nuova Caledonia",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "La Nuova Caledonia è abitata da comunità kanak organizzate in differenti gruppi territoriali e sistemi di autorità tradizionale. Nel 1827 l'isola non è ancora stata annessa dalla Francia.",
            playerDescription:
                "Provieni dalla Nuova Caledonia, una terra di montagne, foreste, lagune e comunità kanak con tradizioni e strutture sociali proprie.",
            sovereigntyDescription:
                "Territorio abitato da comunità indigene autonome. La colonizzazione francese avverrà successivamente.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "rapa_nui",
            name: "Isola di Rapa Nui",
            region: .oceania,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "Rapa Nui, conosciuta anche come Isola di Pasqua, è abitata da una popolazione polinesiana con una propria organizzazione sociale e tradizioni culturali. L'isola non è sottoposta a un'amministrazione coloniale europea nel 1827.",
            playerDescription:
                "Provieni da una delle isole più isolate del Pacifico, una terra di vulcani, coste rocciose, tradizioni ancestrali e comunità polinesiane.",
            sovereigntyDescription:
                "Comunità indigena con proprie strutture sociali e autorità tradizionali, senza un governo coloniale straniero.",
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
