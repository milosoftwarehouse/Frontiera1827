import Foundation

/// Raggruppa le origini asiatiche disponibili durante la creazione del personaggio.
enum AsianOriginCatalog {

    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [

        // ASIA ORIENTALE

        HistoricalOrigin(
            id: "qing_china",
            name: "Impero Qing",
            region: .asia,
            politicalStatus: .empire,
            historicalDescription:
                "L'Impero Qing era governato dalla dinastia manciù e comprendeva la Cina propriamente detta, la Manciuria, la Mongolia interna ed esterna, il Tibet sotto influenza imperiale e lo Xinjiang. Nel 1827 regnava l'imperatore Daoguang. L'impero era una delle maggiori potenze politiche e demografiche del mondo.",
            playerDescription:
                "Sei originario di un territorio immenso, caratterizzato da città imperiali, villaggi agricoli, grandi fiumi, montagne e rotte commerciali. La società è organizzata attraverso una complessa amministrazione imperiale e conserva tradizioni culturali millenarie.",
            sovereigntyDescription: "Impero indipendente governato dalla dinastia Qing.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "japan",
            name: "Giappone dello Shogunato Tokugawa",
            region: .asia,
            politicalStatus: .empire,
            historicalDescription:
                "Il Giappone era governato dallo shogunato Tokugawa, con centro politico a Edo. L'imperatore risiedeva a Kyoto e conservava un ruolo cerimoniale e religioso, mentre il potere effettivo era esercitato dallo shogun. Il Paese era organizzato in domini amministrati dai daimyo.",
            playerDescription:
                "Sei nato in un arcipelago di città fortificate, villaggi agricoli, porti e comunità di pescatori. Samurai, mercanti, artigiani e contadini appartengono a una società rigidamente organizzata, nella quale le tradizioni locali hanno un'importanza fondamentale.",
            sovereigntyDescription:
                "Stato indipendente sotto il governo militare dello shogunato Tokugawa, con imperatore a Kyoto.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "joseon_korea",
            name: "Regno di Joseon",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "La Corea era governata dalla dinastia Joseon, con capitale a Hanseong, l'attuale Seoul. Il regno manteneva istituzioni monarchiche e una struttura amministrativa influenzata dal confucianesimo. Intratteneva rapporti diplomatici tributari con l'Impero Qing, conservando però il proprio governo interno.",
            playerDescription:
                "Sei originario di una penisola di montagne, campagne agricole, villaggi e città fortificate. La società è caratterizzata dalle tradizioni confuciane, dall'importanza delle famiglie e da una rigida organizzazione sociale.",
            sovereigntyDescription:
                "Regno autonomo governato dalla dinastia Joseon, inserito nel sistema diplomatico tributario dell'Impero Qing.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "ryukyu",
            name: "Regno delle Ryukyu",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Regno delle Ryukyu occupava un arcipelago tra il Giappone e Taiwan. Il sovrano risiedeva a Shuri. Il regno manteneva relazioni tributarie con la Cina Qing e subiva anche l'influenza del dominio giapponese di Satsuma, che lo aveva sottoposto al proprio controllo dal XVII secolo.",
            playerDescription:
                "Sei nato in un arcipelago tropicale di isole, villaggi costieri e porti commerciali. La navigazione e gli scambi con Cina, Giappone e altri territori dell'Asia orientale influenzano profondamente la vita quotidiana.",
            sovereigntyDescription:
                "Regno formalmente autonomo, sottoposto a una duplice influenza politica: tributaria cinese e controllo giapponese del dominio di Satsuma.",
            verificationStatus: .partial
        ),

        // ASIA MERIDIONALE

        HistoricalOrigin(
            id: "british_india",
            name: "Territori della Compagnia delle Indie Orientali",
            region: .asia,
            politicalStatus: .colony,
            historicalDescription:
                "La Compagnia britannica delle Indie orientali controllava nel 1827 vaste porzioni del subcontinente indiano. Il suo potere si era esteso attraverso conquiste militari, trattati e accordi con sovrani locali. L'amministrazione britannica era organizzata principalmente attraverso le presidenze di Bengala, Madras e Bombay.",
            playerDescription:
                "Sei originario di una regione caratterizzata da città commerciali, villaggi agricoli, grandi fiumi e antiche tradizioni culturali. La società comprende mercanti, artigiani, agricoltori, soldati e comunità legate a differenti tradizioni religiose.",
            sovereigntyDescription:
                "Territori amministrati dalla Compagnia britannica delle Indie orientali sotto l'autorità della Corona e del governo britannico.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "hyderabad",
            name: "Stato di Hyderabad",
            region: .asia,
            politicalStatus: .principality,
            historicalDescription:
                "Hyderabad era uno dei maggiori principati dell'India, governato dal Nizam della dinastia Asaf Jahi. Nel 1827 il territorio conservava un'amministrazione e un sovrano propri, ma era legato alla Compagnia britannica delle Indie orientali attraverso accordi di alleanza e protezione.",
            playerDescription:
                "Sei nato nel Deccan, tra città monumentali, mercati, campagne agricole e centri amministrativi. La società presenta influenze culturali islamiche e indiane, con una corte principesca e una popolazione eterogenea.",
            sovereigntyDescription:
                "Principato indiano autonomo negli affari interni, legato alla Compagnia britannica attraverso un sistema di alleanza sussidiaria.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "mysore",
            name: "Regno di Mysore",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Mysore era un regno dell'India meridionale. Dopo le guerre anglo-mysore, il potere era stato restituito alla dinastia Wodeyar nel 1799, sotto la supervisione e l'influenza britannica. Nel 1827 il regno conservava istituzioni monarchiche e amministrazione locale.",
            playerDescription:
                "Sei originario di una regione di altopiani, foreste, piantagioni e città commerciali. L'agricoltura, l'artigianato e i rapporti con le autorità principesche caratterizzano la vita quotidiana.",
            sovereigntyDescription: "Regno principesco sotto protezione e influenza britannica.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "sikh_empire",
            name: "Impero Sikh del Punjab",
            region: .asia,
            politicalStatus: .empire,
            historicalDescription:
                "L'Impero Sikh era governato dal maharaja Ranjit Singh, che aveva unificato gran parte del Punjab e stabilito un potente Stato con capitale a Lahore. Nel 1827 il regno era in espansione e disponeva di un esercito organizzato e modernizzato.",
            playerDescription:
                "Sei nato nelle pianure del Punjab, una regione attraversata da grandi fiumi, città fortificate, villaggi agricoli e rotte commerciali. La società è caratterizzata da diverse comunità religiose e da una forte tradizione militare.",
            sovereigntyDescription: "Impero indipendente governato dal maharaja Ranjit Singh.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "maratha_principalities",
            name: "Stati Maratha",
            region: .asia,
            politicalStatus: .confederation,
            historicalDescription:
                "Dopo la sconfitta dei Maratha nella terza guerra anglo-maratha del 1817-1818, la precedente confederazione perse gran parte della propria autonomia. Alcune dinastie conservarono i propri territori attraverso accordi con la Compagnia britannica, tra cui gli Scindia di Gwalior e gli Holkar di Indore.",
            playerDescription:
                "Sei originario dell'India centrale e occidentale, tra altopiani, città fortificate, villaggi e territori agricoli. Le antiche famiglie militari e aristocratiche conservano una forte influenza sulla società.",
            sovereigntyDescription:
                "Insieme di principati e territori dinastici con diversi livelli di autonomia e subordinazione britannica. Non costituiva più una confederazione sovrana unificata.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "nepal",
            name: "Regno del Nepal",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Nepal era governato dalla dinastia Shah e dalla potente famiglia dei primi ministri Thapa. Dopo la guerra anglo-nepalese del 1814-1816, il regno aveva firmato il trattato di Sugauli, perdendo alcuni territori ma conservando la propria indipendenza.",
            playerDescription:
                "Sei nato tra le montagne dell'Himalaya, nelle vallate, nei villaggi e nelle città del regno. Le tradizioni induiste e buddhiste, il commercio montano e i rapporti con i territori confinanti caratterizzano la vita quotidiana.",
            sovereigntyDescription:
                "Regno indipendente, con sovranità territoriale ridimensionata dopo il trattato con la Compagnia britannica.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "bhutan",
            name: "Regno del Bhutan",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Bhutan era un regno himalayano caratterizzato da una struttura politica religiosa e territoriale complessa. Il potere era esercitato dallo Shabdrung e dal sistema dei governanti regionali, con forti tradizioni buddhiste.",
            playerDescription:
                "Sei originario di una terra montuosa di monasteri fortificati, villaggi e vallate isolate. La vita è strettamente legata alle tradizioni buddhiste, all'agricoltura e ai rapporti tra le comunità locali.",
            sovereigntyDescription: "Regno himalayano autonomo, con istituzioni religiose e politiche proprie.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "ceylon",
            name: "Ceylon britannica",
            region: .asia,
            politicalStatus: .colony,
            historicalDescription:
                "Ceylon, l'attuale Sri Lanka, era sotto il controllo britannico dal 1796. Nel 1827 le regioni costiere erano amministrate dalla Corona britannica, mentre il Regno di Kandy, nell'entroterra, era stato annesso nel 1815. La società conservava importanti tradizioni singalesi e tamil.",
            playerDescription:
                "Sei nato in un'isola tropicale dell'Oceano Indiano, caratterizzata da piantagioni, foreste, città costiere e antichi centri religiosi. Le comunità locali convivono con le strutture amministrative britanniche.",
            sovereigntyDescription: "Colonia britannica. Il Regno di Kandy era stato annesso nel 1815.",
            verificationStatus: .partial
        ),

        // ASIA SUD-ORIENTALE

        HistoricalOrigin(
            id: "burma",
            name: "Impero Birmano Konbaung",
            region: .asia,
            politicalStatus: .empire,
            historicalDescription:
                "La Birmania era governata dalla dinastia Konbaung, sotto il re Bagyidaw. Nel 1827 il regno era uscito da poco dalla prima guerra anglo-birmana, iniziata nel 1824 e conclusa con il trattato di Yandabo nel 1826. Aveva perso importanti territori occidentali e affrontava difficoltà politiche ed economiche.",
            playerDescription:
                "Sei originario di una terra di fiumi, foreste, monasteri buddhisti e città reali. La società è caratterizzata da tradizioni religiose, agricoltura, commercio e una forte struttura monarchica.",
            sovereigntyDescription:
                "Regno indipendente della dinastia Konbaung, indebolito dalla guerra contro la Compagnia britannica delle Indie orientali.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "siam",
            name: "Regno del Siam",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Il Siam era governato dalla dinastia Chakri, fondata nel 1782. Nel 1827 regnava Rama III. Il regno esercitava una forte influenza sui territori circostanti e interveniva frequentemente negli affari politici dei principati laotiani e cambogiani.",
            playerDescription:
                "Sei nato in una terra di grandi fiumi, risaie, mercati galleggianti e città ornate di templi. La monarchia, il buddhismo e il commercio costituiscono elementi centrali della società.",
            sovereigntyDescription: "Regno indipendente governato dalla dinastia Chakri.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "vietnam",
            name: "Impero vietnamita della dinastia Nguyễn",
            region: .asia,
            politicalStatus: .empire,
            historicalDescription:
                "Il Vietnam era governato dalla dinastia Nguyễn, che aveva unificato il Paese nel 1802. Nel 1827 regnava Minh Mạng, impegnato nel rafforzamento dell'amministrazione centrale e nell'organizzazione del territorio. Il Paese era conosciuto anche con il nome ufficiale di Đại Nam.",
            playerDescription:
                "Sei originario di una terra di risaie, fiumi, montagne e città imperiali. La società è caratterizzata da tradizioni confuciane, buddhiste e locali, oltre che da una forte organizzazione amministrativa.",
            sovereigntyDescription: "Impero indipendente governato dalla dinastia Nguyễn.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "cambodia",
            name: "Regno di Cambogia",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "La Cambogia era un regno sotto la dinastia Khmer, ma nel 1827 si trovava in una posizione politica estremamente difficile. Il territorio era sottoposto a una forte influenza siamese e vietnamita, con rivalità tra le due potenze per il controllo della regione.",
            playerDescription:
                "Sei nato in una terra di risaie, fiumi, villaggi e antichi monumenti. Le tradizioni khmer e buddhiste sono profondamente radicate nella società, mentre le pressioni delle potenze vicine influenzano la vita politica.",
            sovereigntyDescription:
                "Regno con autonomia fortemente limitata dall'influenza e dall'intervento del Siam e del Vietnam.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "vientiane",
            name: "Regno di Vientiane",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Vientiane era uno dei regni laotiani sottoposti all'influenza siamese. Nel 1827 il sovrano Chao Anouvong si ribellò contro il Siam, avviando una guerra che avrebbe portato alla distruzione della capitale e alla fine del regno indipendente di Vientiane.",
            playerDescription:
                "Sei originario delle vallate del Mekong, tra villaggi agricoli, monasteri buddhisti e comunità legate alle tradizioni laotiane. La vita quotidiana è caratterizzata dall'agricoltura, dai rapporti familiari e dall'influenza delle autorità regionali.",
            sovereigntyDescription:
                "Regno laotiano tributario del Siam. Nel 1827 era coinvolto nella guerra contro il potere siamese.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "luang_prabang",
            name: "Regno di Luang Prabang",
            region: .asia,
            politicalStatus: .kingdom,
            historicalDescription:
                "Luang Prabang era uno dei regni laotiani situati lungo il Mekong. Nel 1827 era governato da Chao Manthaturath e manteneva rapporti di dipendenza e diplomazia con il Siam e con altre potenze regionali.",
            playerDescription:
                "Sei nato in una regione montuosa attraversata dal Mekong, caratterizzata da monasteri, villaggi e comunità agricole. Le tradizioni buddhiste e le relazioni con i regni vicini influenzano profondamente la società.",
            sovereigntyDescription:
                "Regno laotiano autonomo negli affari interni, inserito nel sistema di dipendenze regionali del Siam.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "brunei",
            name: "Sultanato del Brunei",
            region: .asia,
            politicalStatus: .territory,
            historicalDescription:
                "Il Brunei era un sultanato musulmano situato nella parte settentrionale del Borneo. Nel 1827 conservava una propria dinastia e autorità politica, ma la sua influenza territoriale era diminuita rispetto ai secoli precedenti.",
            playerDescription:
                "Sei originario di una regione tropicale di foreste, fiumi e insediamenti costieri. La navigazione, il commercio marittimo e le tradizioni islamiche costituiscono elementi importanti della vita quotidiana.",
            sovereigntyDescription: "Sultanato autonomo governato da una dinastia locale.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "aceh",
            name: "Sultanato di Aceh",
            region: .asia,
            politicalStatus: .territory,
            historicalDescription:
                "Aceh occupava la parte settentrionale dell'isola di Sumatra ed era un importante sultanato musulmano. Nel 1827 conservava una propria autorità politica e rappresentava un centro commerciale strategico per le rotte dell'Oceano Indiano e dello stretto di Malacca.",
            playerDescription:
                "Sei nato in una regione di foreste tropicali, porti e comunità commerciali. La religione islamica, la navigazione e i rapporti con i mercanti stranieri hanno un ruolo centrale nella società.",
            sovereigntyDescription: "Sultanato indipendente con autorità politica locale.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "java_dutch",
            name: "Giava sotto amministrazione olandese",
            region: .asia,
            politicalStatus: .colony,
            historicalDescription:
                "Giava era il principale centro amministrativo e commerciale delle Indie orientali olandesi. Dopo il periodo di amministrazione britannica tra il 1811 e il 1816, l'isola era tornata sotto il controllo dei Paesi Bassi. Nel 1827 era in corso la guerra di Giava, iniziata nel 1825 con la ribellione del principe Diponegoro.",
            playerDescription:
                "Sei originario di una delle regioni più densamente popolate dell'arcipelago indonesiano. La società comprende comunità agricole, mercanti, artigiani, aristocrazie locali e amministratori coloniali.",
            sovereigntyDescription:
                "Territorio sotto amministrazione coloniale olandese, con importanti territori interni coinvolti nella ribellione di Diponegoro.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "yogyakarta",
            name: "Sultanato di Yogyakarta",
            region: .asia,
            politicalStatus: .principality,
            historicalDescription:
                "Yogyakarta era un principato giavanese nato dalla divisione del regno di Mataram nel XVIII secolo. Nel 1827 il sultano Hamengkubuwono V governava formalmente il territorio, ma il potere era condizionato dall'influenza olandese e dalla guerra di Giava guidata da Diponegoro.",
            playerDescription:
                "Sei nato in una regione di palazzi, villaggi agricoli, templi e tradizioni artistiche giavanesi. La corte principesca, le comunità rurali e i conflitti politici caratterizzano il periodo.",
            sovereigntyDescription:
                "Principato giavanese sottoposto all'influenza olandese e coinvolto nella guerra di Giava.",
            verificationStatus: .partial
        ),

        // ASIA CENTRALE

        HistoricalOrigin(
            id: "bukhara",
            name: "Emirato di Bukhara",
            region: .asia,
            politicalStatus: .territory,
            historicalDescription:
                "Bukhara era una delle principali potenze dell'Asia centrale. Nel 1827 salì al potere Nasrullah Khan, della dinastia Manghit, dopo la morte di suo padre Haydar. L'emirato comprendeva importanti città, oasi e territori commerciali lungo le vie dell'Asia centrale.",
            playerDescription:
                "Sei originario di una terra di città carovaniere, mercati, madrase, deserti e oasi. La società è caratterizzata dalle tradizioni islamiche, dal commercio e dai rapporti tra popolazioni sedentarie e nomadi.",
            sovereigntyDescription: "Emirato indipendente dell'Asia centrale, governato dalla dinastia Manghit.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "khiva",
            name: "Khanato di Khiva",
            region: .asia,
            politicalStatus: .territory,
            historicalDescription:
                "Il Khanato di Khiva era uno Stato dell'Asia centrale con centro politico nella città di Khiva. Nel 1827 era governato da Allah Quli Khan, succeduto a Muhammad Rahim Khan. Il territorio comprendeva oasi e regioni agricole lungo il basso corso dell'Amu Darya.",
            playerDescription:
                "Sei nato in una regione di deserti, oasi, città fortificate e rotte carovaniere. Il commercio, l'agricoltura irrigua e l'allevamento sono fondamentali per la vita delle comunità.",
            sovereigntyDescription: "Khanato indipendente governato dalla dinastia Qongrat.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "kokand",
            name: "Khanato di Kokand",
            region: .asia,
            politicalStatus: .territory,
            historicalDescription:
                "Il Khanato di Kokand occupava la valle di Fergana e importanti territori dell'Asia centrale. Nel 1827 era governato da Muhammad Ali Khan, che aveva consolidato il proprio potere dopo la successione del 1822. Il khanato era impegnato in una fase di espansione politica e territoriale.",
            playerDescription:
                "Sei originario di una regione fertile di vallate, montagne, città commerciali e insediamenti agricoli. La società comprende mercanti, artigiani, agricoltori e popolazioni nomadi.",
            sovereigntyDescription: "Khanato indipendente dell'Asia centrale, governato dalla dinastia Ming di Kokand.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "kazakh_hordes",
            name: "Orde Kazake",
            region: .asia,
            politicalStatus: .confederation,
            historicalDescription:
                "Le popolazioni kazake erano organizzate tradizionalmente in tre grandi orde: Grande, Media e Piccola Orda. Nel 1827 le loro autorità mantenevano differenti rapporti con l'Impero russo e con i khanati dell'Asia centrale. Alcuni territori settentrionali erano già sottoposti a una crescente influenza russa.",
            playerDescription:
                "Sei nato nelle vaste steppe dell'Asia centrale, tra comunità nomadi, allevamenti di cavalli, greggi e rotte stagionali. La vita è legata alla famiglia, alle tradizioni tribali e alla mobilità attraverso territori immensi.",
            sovereigntyDescription:
                "Insieme di comunità e autorità nomadi organizzate nelle tre grandi orde, con livelli differenti di autonomia e influenza esterna.",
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
