import Foundation

/// Raccoglie le origini africane per area geografica e contesto storico.
enum AfricanOriginCatalog {
    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [
        // AFRICA SETTENTRIONALE
        HistoricalOrigin(
            id: "morocco",
            name: "Impero del Marocco",
            region: .africa,
            politicalStatus: .empire,
            historicalDescription:
                "Il Marocco era un sultanato indipendente governato dalla dinastia alawita. Nel 1827 il sultano Abd al-Rahman governava un territorio caratterizzato da città storiche, regioni montuose, pianure agricole e importanti rotte commerciali transahariane.",
            playerDescription:
                "Sei originario di una terra di città fortificate, mercati, montagne e deserti. La società è caratterizzata da tradizioni islamiche, autorità locali, commercianti, artigiani e comunità nomadi.",
            sovereigntyDescription: "Sultanato indipendente governato dalla dinastia alawita.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "algiers",
            name: "Reggenza di Algeri",
            region: .africa,
            politicalStatus: .territory,
            historicalDescription:
                "La Reggenza di Algeri era una provincia ottomana dotata di ampia autonomia, governata da un dey. Nel 1827 era ancora formalmente sotto la sovranità dell'Impero ottomano. La conquista francese sarebbe iniziata nel 1830.",
            playerDescription:
                "Sei nato in una terra mediterranea di porti, città fortificate, montagne e regioni agricole. La popolazione comprende mercanti, marinai, artigiani, agricoltori e comunità tribali dell'entroterra.",
            sovereigntyDescription: "Reggenza ottomana autonoma. Nel 1827 non era ancora una colonia francese.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "tunisia",
            name: "Reggenza di Tunisi",
            region: .africa,
            politicalStatus: .territory,
            historicalDescription:
                "La Tunisia era governata dalla dinastia husaynide dei bey, che esercitava un'ampia autonomia rispetto alla sovranità nominale ottomana. Nel 1827 il territorio manteneva istituzioni proprie e importanti rapporti commerciali con il Mediterraneo.",
            playerDescription:
                "Sei originario di una regione mediterranea caratterizzata da città storiche, porti, campagne agricole e commerci. La vita quotidiana è influenzata dalle tradizioni locali, dalle istituzioni del bey e dai rapporti con le potenze europee.",
            sovereigntyDescription: "Reggenza autonoma sotto sovranità nominale ottomana.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "tripolitania",
            name: "Reggenza di Tripoli",
            region: .africa,
            politicalStatus: .territory,
            historicalDescription:
                "La Reggenza di Tripoli era un territorio nordafricano sotto sovranità ottomana, con un'amministrazione locale e importanti collegamenti commerciali attraverso il Mediterraneo e il Sahara.",
            playerDescription:
                "Sei nato in una terra di coste mediterranee, oasi e rotte carovaniere. La vita è legata al commercio, alla navigazione, all'allevamento e ai rapporti tra le città costiere e le comunità dell'entroterra.",
            sovereigntyDescription: "Territorio ottomano amministrato attraverso una reggenza locale.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "egypt",
            name: "Egitto di Muhammad Ali",
            region: .africa,
            politicalStatus: .territory,
            historicalDescription:
                "L'Egitto era governato da Muhammad Ali Pascià, che aveva costruito un potere dinastico e militare sempre più autonomo. Formalmente apparteneva all'Impero ottomano, ma nel 1827 il governo egiziano disponeva di un'amministrazione e di forze armate proprie.",
            playerDescription:
                "Sei originario della valle del Nilo, una regione di città antiche, villaggi agricoli e grandi mercati. La società è attraversata da trasformazioni amministrative e militari, mentre il fiume continua a determinare i ritmi della vita quotidiana.",
            sovereigntyDescription:
                "Eyalet ottomano governato da Muhammad Ali con ampia autonomia di fatto. Non era formalmente uno Stato indipendente.",
            verificationStatus: .partial
        ),

        // CORNO D'AFRICA E AFRICA ORIENTALE
        HistoricalOrigin(
            id: "ethiopia",
            name: "Impero d'Etiopia",
            region: .africa,
            politicalStatus: .empire,
            historicalDescription:
                "L'Etiopia era una realtà politica cristiana di antica origine, ma nel 1827 attraversava il periodo noto come Zemene Mesafint, l'Era dei Principi. Il potere dell'imperatore era fortemente limitato dai signori regionali e dalle rivalità tra le diverse autorità territoriali.",
            playerDescription:
                "Sei nato negli altopiani del Corno d'Africa, tra comunità agricole, monasteri, città storiche e territori montuosi. La vita è influenzata dalle tradizioni cristiane ortodosse, dalle autorità regionali e dai rapporti tra le diverse comunità.",
            sovereigntyDescription:
                "Impero cristiano etiope, caratterizzato nel 1827 da una forte frammentazione del potere politico.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "oman_zanzibar",
            name: "Dominio omanita di Zanzibar",
            region: .africa,
            politicalStatus: .territory,
            historicalDescription:
                "Nel 1827 Zanzibar era parte della sfera di potere del sultanato di Oman. Il sultano Sayyid Said stava consolidando la propria influenza commerciale e politica lungo la costa dell'Africa orientale e nelle isole dell'Oceano Indiano.",
            playerDescription:
                "Sei originario di una regione costiera caratterizzata da porti, commerci marittimi, mercanti swahili e influenze arabe, africane e asiatiche. Le rotte dell'Oceano Indiano collegano le comunità locali a un vasto mondo commerciale.",
            sovereigntyDescription:
                "Territorio sotto l'influenza e il dominio del sultanato di Oman. Zanzibar non era ancora una capitale sultanale indipendente.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "swahili_coast",
            name: "Città e comunità della costa Swahili",
            region: .africa,
            politicalStatus: .localAuthority,
            historicalDescription:
                "La costa Swahili comprendeva numerose città e comunità commerciali distribuite lungo l'Africa orientale. I rapporti politici variavano da una località all'altra e comprendevano autorità locali, influenze omanite e reti mercantili dell'Oceano Indiano.",
            playerDescription:
                "Sei nato in una comunità costiera dove lingue, religioni e tradizioni diverse si incontrano. La navigazione, il commercio, la pesca e l'artigianato sono attività importanti della vita quotidiana.",
            sovereigntyDescription:
                "Insieme di città e comunità con differenti autorità locali. Non costituiva un unico Stato.",
            verificationStatus: .partial
        ),

        // AFRICA OCCIDENTALE
        HistoricalOrigin(
            id: "sokoto",
            name: "Califfato di Sokoto",
            region: .africa,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Il Califfato di Sokoto nacque dalle guerre della jihad di Usman dan Fodio, iniziate nel 1804. Nel 1827 rappresentava una delle maggiori realtà politiche dell'Africa occidentale, con un sistema di emirati e autorità islamiche regionali.",
            playerDescription:
                "Sei originario di una vasta regione del Sahel, caratterizzata da città commerciali, centri religiosi, agricoltura e allevamento. Le comunità sono organizzate attorno a emirati, autorità religiose e reti commerciali.",
            sovereigntyDescription: "Califfato indipendente organizzato attraverso emirati e autorità regionali.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "bornu",
            name: "Impero di Bornu",
            region: .africa,
            politicalStatus: .empire,
            historicalDescription:
                "Bornu era una delle più antiche realtà politiche del bacino del lago Ciad. Nel 1827 era governato dalla dinastia Sefuwa attraverso il potere di Muhammad al-Amin al-Kanemi, che aveva assunto un ruolo politico e militare centrale.",
            playerDescription:
                "Sei nato in una terra di savane, laghi e rotte carovaniere. La società comprende agricoltori, allevatori, mercanti, soldati e comunità legate alla tradizione islamica e alle reti commerciali transahariane.",
            sovereigntyDescription:
                "Stato indipendente del bacino del lago Ciad, con potere dinastico e influenza di Muhammad al-Amin al-Kanemi.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "ashanti",
            name: "Impero Ashanti",
            region: .africa,
            politicalStatus: .empire,
            historicalDescription:
                "L'Impero Ashanti era una potente confederazione monarchica dell'Africa occidentale, con centro politico a Kumasi. Nel 1827 era governato dall'Asantehene Osei Yaw Akoto e controllava importanti rotte commerciali e territori dell'entroterra della Costa d'Oro.",
            playerDescription:
                "Sei originario di una terra di foreste tropicali, mercati, villaggi e centri politici. L'oro, l'agricoltura, l'artigianato e le relazioni tra i clan costituiscono elementi importanti della vita sociale.",
            sovereigntyDescription: "Impero e confederazione monarchica indipendente, guidata dall'Asantehene.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "dahomey",
            name: "Regno del Dahomey",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno del Dahomey era una monarchia dell'Africa occidentale con capitale ad Abomey. Nel 1827 era governato dal re Ghezo, salito al potere nel 1818, e rappresentava una delle principali potenze politiche della regione.",
            playerDescription:
                "Sei nato in una terra di villaggi, palazzi reali, mercati e comunità agricole. La monarchia esercita un forte controllo sulla società, mentre il commercio costiero collega il regno alle reti internazionali.",
            sovereigntyDescription: "Regno indipendente governato dalla dinastia reale del Dahomey.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "oyo",
            name: "Impero Oyo",
            region: .africa,
            politicalStatus: .empire,
            historicalDescription:
                "L'Impero Oyo era una delle principali potenze politiche dell'area yoruba. Nel 1827 attraversava una fase di profonda crisi e frammentazione, segnata da conflitti interni e dall'indebolimento dell'autorità centrale.",
            playerDescription:
                "Sei originario di una regione caratterizzata da città murate, comunità agricole, mercati e tradizioni politiche yoruba. I rapporti tra sovrani locali, capi militari e comunità urbane influenzano la vita quotidiana.",
            sovereigntyDescription:
                "Impero in fase di disgregazione, con autorità centrale indebolita e poteri regionali sempre più autonomi.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "benin_kingdom",
            name: "Regno del Benin",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno del Benin, nell'attuale Nigeria meridionale, era una monarchia storica governata dall'Oba. Nel 1827 conservava istituzioni, tradizioni artistiche e strutture politiche proprie, pur essendo inserito in una rete di rapporti commerciali regionali.",
            playerDescription:
                "Sei nato in una terra di foreste, città e villaggi, dove la corte reale, le corporazioni artigiane e le tradizioni ancestrali hanno un ruolo centrale nella società.",
            sovereigntyDescription: "Regno indipendente governato dall'Oba del Benin.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "futa_jallon",
            name: "Imamato del Futa Jallon",
            region: .africa,
            politicalStatus: .localAuthority,
            historicalDescription:
                "Il Futa Jallon era uno Stato islamico dell'Africa occidentale, organizzato attraverso una struttura politica teocratica e una rete di autorità locali. La regione montuosa esercitava influenza sui commerci e sulle comunità circostanti.",
            playerDescription:
                "Sei originario di una regione montuosa e fertile, caratterizzata da comunità agricole, allevamento, centri religiosi e mercati regionali.",
            sovereigntyDescription:
                "Imamato islamico autonomo organizzato attraverso autorità politiche e religiose locali.",
            verificationStatus: .partial
        ),

        // AFRICA CENTRALE
        HistoricalOrigin(
            id: "kingdom_kongo",
            name: "Regno del Kongo",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno del Kongo era un'antica monarchia dell'Africa centrale, con una lunga storia di rapporti con il Portogallo e con le potenze europee. Nel 1827 il potere centrale era fortemente frammentato e diverse autorità locali esercitavano il controllo sui rispettivi territori.",
            playerDescription:
                "Sei nato in una regione di foreste, fiumi e villaggi, dove le tradizioni locali convivono con influenze cristiane e commerciali introdotte nel corso dei secoli.",
            sovereigntyDescription: "Monarchia storica con sovranità frammentata e autorità locali autonome.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "lunda",
            name: "Regno Lunda",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno Lunda era una vasta realtà politica dell'Africa centro-meridionale, organizzata attraverso un sistema monarchico e reti di autorità regionali. Il suo potere si fondava sui rapporti tra comunità, commerci e territori interni.",
            playerDescription:
                "Sei originario di una regione di foreste, savane e grandi distanze, dove le comunità mantengono rapporti politici e commerciali attraverso reti locali.",
            sovereigntyDescription: "Regno africano indipendente con strutture monarchiche e autorità regionali.",
            verificationStatus: .partial
        ),

        // AFRICA MERIDIONALE
        HistoricalOrigin(
            id: "cape_colony",
            name: "Colonia del Capo",
            region: .africa,
            politicalStatus: .colony,
            historicalDescription:
                "La Colonia del Capo era sotto il controllo britannico dal 1806. Nel 1827 comprendeva l'area della penisola del Capo e vasti territori dell'attuale Sudafrica, con una società caratterizzata da insediamenti europei, comunità khoikhoi, schiavitù e migrazioni interne.",
            playerDescription:
                "Sei nato in una regione di coste, montagne, fattorie e città portuali. La società è attraversata da differenze culturali, tensioni territoriali e rapporti complessi tra amministrazione coloniale e popolazioni locali.",
            sovereigntyDescription: "Colonia britannica amministrata dalla Corona.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "zulu",
            name: "Regno Zulu",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno Zulu era in fase di consolidamento sotto la guida di Shaka kaSenzangakhona. Nel 1827 il potere zulu stava crescendo attraverso riorganizzazioni militari, alleanze e conflitti con le comunità vicine.",
            playerDescription:
                "Sei originario delle regioni dell'Africa sud-orientale, tra pascoli, colline e villaggi. Le strutture familiari, le autorità locali e i rapporti tra comunità hanno un ruolo fondamentale nella vita quotidiana.",
            sovereigntyDescription: "Regno africano indipendente in fase di espansione e consolidamento politico.",
            verificationStatus: .partial
        ),

        // ISOLE DELL'OCEANO INDIANO
        HistoricalOrigin(
            id: "merina",
            name: "Regno Merina del Madagascar",
            region: .africa,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno Merina dominava gli altopiani centrali del Madagascar. Nel 1827 era governato da Radama I, sovrano impegnato nell'espansione territoriale e nella modernizzazione militare e amministrativa del regno.",
            playerDescription:
                "Sei nato in una grande isola dell'Oceano Indiano, caratterizzata da altopiani, foreste, villaggi e coste. Le tradizioni malgasce convivono con i rapporti commerciali e diplomatici con le potenze straniere.",
            sovereigntyDescription: "Regno indipendente Merina, con influenza crescente su altre regioni dell'isola.",
            verificationStatus: .partial
        ),

        // TERRITORI COLONIALI PORTOGHESI
        HistoricalOrigin(
            id: "portuguese_angola",
            name: "Angola portoghese",
            region: .africa,
            politicalStatus: .colony,
            historicalDescription:
                "L'Angola era una colonia portoghese con un controllo amministrativo più consistente nelle aree costiere e nei principali centri commerciali. Vaste regioni interne conservavano invece autorità africane autonome e rapporti politici indipendenti.",
            playerDescription:
                "Sei originario di una regione atlantica di porti, altopiani, fiumi e villaggi. La società è caratterizzata dal commercio, dalle attività agricole e dalle conseguenze della tratta atlantica degli schiavi.",
            sovereigntyDescription:
                "Colonia portoghese con controllo effettivo concentrato soprattutto nelle aree costiere e in alcuni centri interni.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "portuguese_mozambique",
            name: "Mozambico portoghese",
            region: .africa,
            politicalStatus: .colony,
            historicalDescription:
                "Il Mozambico era una presenza coloniale portoghese articolata in insediamenti costieri, fortezze e territori amministrati attraverso strutture differenti. Vaste aree dell'entroterra erano governate da autorità africane autonome.",
            playerDescription:
                "Sei nato lungo le coste dell'Oceano Indiano o nelle regioni interne collegate alle rotte commerciali. Marinai, mercanti, agricoltori e comunità locali convivono in una società caratterizzata da molteplici influenze culturali.",
            sovereigntyDescription:
                "Possedimenti portoghesi costieri e territoriali, con controllo amministrativo discontinuo nell'entroterra.",
            verificationStatus: .partial
        ),

        // COLONIE E INSEDIAMENTI ATLANTICI
        HistoricalOrigin(
            id: "sierra_leone",
            name: "Colonia della Sierra Leone",
            region: .africa,
            politicalStatus: .colony,
            historicalDescription:
                "La Sierra Leone era una colonia britannica fondata alla fine del XVIII secolo e divenuta importante centro di insediamento per africani liberati dalla schiavitù. Freetown era il principale centro amministrativo e commerciale.",
            playerDescription:
                "Sei originario di una regione costiera caratterizzata da una società multiculturale, commerci marittimi e comunità provenienti da diverse parti dell'Africa e dell'Atlantico.",
            sovereigntyDescription: "Colonia britannica sotto amministrazione della Corona.",
            verificationStatus: .partial
        ),
        HistoricalOrigin(
            id: "senegal",
            name: "Insediamenti francesi del Senegal",
            region: .africa,
            politicalStatus: .colony,
            historicalDescription:
                "La Francia manteneva una presenza coloniale lungo la costa del Senegal, soprattutto attraverso il porto di Saint-Louis e altri insediamenti commerciali. L'influenza francese non si estendeva in modo uniforme all'entroterra, dove operavano autorità africane autonome.",
            playerDescription:
                "Sei nato in una regione di fiumi, savane e coste atlantiche. La vita quotidiana è influenzata dal commercio, dalle comunità locali e dai rapporti con gli insediamenti europei.",
            sovereigntyDescription:
                "Insediamenti coloniali francesi lungo la costa, circondati da territori governati da autorità africane autonome.",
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
