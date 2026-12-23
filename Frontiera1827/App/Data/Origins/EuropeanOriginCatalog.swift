import Foundation

/// Organizza le origini europee secondo le suddivisioni territoriali dell’epoca.
enum EuropeanOriginCatalog {

    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [

        // MARK: - Europa occidentale

        entry(
            "united-kingdom",
            "Regno Unito di Gran Bretagna e Irlanda",
            .kingdom,
            "Nel 1827 il Regno Unito comprendeva Gran Bretagna e Irlanda. Era una delle principali potenze mondiali, con una vasta rete commerciale e coloniale e una forte presenza navale.",
            "Provieni da una società attraversata da grandi differenze sociali. La nobiltà, i mercanti, gli artigiani e i lavoratori delle città vivono realtà molto diverse. L'Impero britannico offre opportunità, ma anche profonde disuguaglianze.",
            "Stato sovrano retto dalla monarchia britannica. L'Irlanda era parte integrante del Regno Unito dal 1801."
        ),

        entry(
            "france",
            "Regno di Francia",
            .kingdom,
            "La Francia era governata da Carlo X, della dinastia dei Borbone. Dopo la Restaurazione monarchica, il paese conservava le istituzioni della monarchia costituzionale, ma era attraversato da tensioni politiche e sociali.",
            "Provieni da una nazione che cerca di ritrovare stabilità dopo le rivoluzioni e le guerre napoleoniche. Nobiltà, borghesia e popolo convivono in una società ancora segnata dai cambiamenti degli ultimi decenni.",
            "Regno sovrano sotto la dinastia borbonica. Carlo X regnava dal 1824."
        ),

        entry(
            "spain",
            "Regno di Spagna",
            .kingdom,
            "La Spagna era governata da Ferdinando VII. Il paese era segnato dal ritorno dell'assolutismo monarchico e dalle conseguenze delle guerre napoleoniche. Le tensioni tra liberali e sostenitori della monarchia assoluta erano profonde.",
            "Provieni da una terra antica, attraversata da conflitti politici, tradizioni religiose e forti differenze regionali. La vita quotidiana è legata alla famiglia, alla terra e alle autorità locali.",
            "Monarchia sovrana. Ferdinando VII governava nuovamente in forma assolutista dopo la fine del Triennio Liberale."
        ),

        entry(
            "portugal",
            "Regno del Portogallo",
            .kingdom,
            "Il Portogallo era una monarchia governata da Giovanni VI. Il Brasile, che aveva fatto parte della monarchia portoghese, aveva dichiarato la propria indipendenza nel 1822. Il paese attraversava una fase di tensione costituzionale.",
            "Provieni da una nazione marinara, legata all'Atlantico e ai commerci. Le famiglie portoghesi vivono le conseguenze della perdita del Brasile e dei contrasti tra assolutisti e costituzionalisti.",
            "Regno sovrano. Giovanni VI era re del Portogallo e dell'Algarve."
        ),

        entry(
            "netherlands",
            "Regno Unito dei Paesi Bassi",
            .kingdom,
            "Il Regno Unito dei Paesi Bassi era stato creato nel 1815. Riuniva i territori dell'attuale Belgio, dei Paesi Bassi e il Granducato di Lussemburgo sotto Guglielmo I.",
            "Provieni da un regno commerciale e industriale in trasformazione. Le differenze linguistiche, religiose ed economiche tra le province settentrionali e meridionali sono fonte di tensioni.",
            "Regno sovrano governato da Guglielmo I. Il Belgio non era ancora uno Stato indipendente."
        ),

        entry(
            "switzerland",
            "Confederazione Svizzera",
            .confederation,
            "La Svizzera era una confederazione di cantoni indipendenti, ricostituita dopo la caduta di Napoleone. Il Patto federale del 1815 regolava i rapporti tra i cantoni.",
            "Provieni da una società montana e cantonale, dove le identità locali sono molto forti. Commerci, allevamento, artigianato e servizio militare all'estero rappresentano importanti attività.",
            "Confederazione indipendente composta da cantoni autonomi. Non era uno Stato federale centralizzato."
        ),

        entry(
            "monaco",
            "Principato di Monaco",
            .principality,
            "Monaco era un piccolo principato governato dalla famiglia Grimaldi. Dopo le trasformazioni dell'epoca napoleonica, il Congresso di Vienna aveva riconosciuto il principato sotto la protezione del Regno di Sardegna.",
            "Provieni da una piccola comunità mediterranea, dove il mare, il commercio e i rapporti con le potenze vicine influenzano la vita quotidiana.",
            "Principato sotto la protezione del Regno di Sardegna, con sovranità dinastica."
        ),

        entry(
            "andorra",
            "Principato di Andorra",
            .principality,
            "Andorra era un piccolo principato pirenaico retto da un sistema di coprincipato. I suoi due coprincipi erano il vescovo di Urgell e il capo dello Stato francese, nella persona del re di Francia.",
            "Provieni da una comunità montana isolata, dove agricoltura, allevamento e commercio attraverso i passi dei Pirenei scandiscono la vita.",
            "Principato retto da due coprincipi: il vescovo di Urgell e il sovrano francese."
        ),

        entry(
            "luxembourg",
            "Granducato di Lussemburgo",
            .duchy,
            "Il Lussemburgo era un granducato affidato a Guglielmo I dei Paesi Bassi. Era anche membro della Confederazione germanica e ospitava una fortezza di importanza strategica.",
            "Provieni da un territorio di frontiera, dove si incontrano influenze francesi, tedesche e neerlandesi. La presenza militare e i commerci caratterizzano la regione.",
            "Granducato in unione personale con il Regno dei Paesi Bassi e membro della Confederazione germanica."
        ),

        // MARK: - Penisola italiana

        entry(
            "kingdom-sardinia",
            "Regno di Sardegna",
            .kingdom,
            "Il Regno di Sardegna era governato dalla dinastia dei Savoia. Comprendeva Piemonte, Savoia, Nizza, Liguria e l'isola di Sardegna. Genova era stata annessa nel 1815.",
            "Provieni da uno Stato alpino e mediterraneo, con una corte monarchica a Torino, porti commerciali e territori caratterizzati da lingue e tradizioni differenti.",
            "Monarchia sovrana della dinastia Savoia. Carlo Felice era re dal 1821."
        ),

        entry(
            "two-sicilies",
            "Regno delle Due Sicilie",
            .kingdom,
            "Il Regno delle Due Sicilie non esisteva ancora con questa denominazione nel 1827: il nome fu adottato nel 1816 per il regno unificato sotto Ferdinando I. Comprendeva Napoli, Sicilia e i territori meridionali della penisola.",
            "Provieni da una terra mediterranea ricca di tradizioni, città storiche, campagne e porti. La società è profondamente stratificata e la vita è influenzata dalla monarchia borbonica.",
            "Regno sovrano della dinastia borbonica. Ferdinando I regnava dal 1816."
        ),

        entry(
            "papal-states",
            "Stato Pontificio",
            .territory,
            "Lo Stato Pontificio era governato direttamente dal papa e comprendeva Roma e territori dell'Italia centrale. Leone XII era pontefice dal 1823.",
            "Provieni da una terra nella quale religione, istituzioni ecclesiastiche e potere temporale influenzano profondamente la società. Roma è uno dei principali centri spirituali d'Europa.",
            "Stato sovrano governato dal pontefice. Leone XII era papa nel 1827."
        ),

        entry(
            "tuscany",
            "Granducato di Toscana",
            .duchy,
            "Il Granducato di Toscana era governato da Leopoldo II d'Asburgo-Lorena. Firenze era il principale centro politico e culturale del territorio.",
            "Provieni da una terra conosciuta per le sue città, le arti, l'agricoltura e una lunga tradizione culturale. La vita economica ruota intorno alle proprietà agricole, all'artigianato e ai commerci.",
            "Granducato sovrano della dinastia Asburgo-Lorena."
        ),

        entry(
            "parma",
            "Ducato di Parma, Piacenza e Guastalla",
            .duchy,
            "Il Ducato era governato da Maria Luigia d'Asburgo, già imperatrice dei Francesi. Il territorio era stato assegnato alla duchessa dopo il Congresso di Vienna.",
            "Provieni da un piccolo Stato italiano, con una corte ducale e un'economia agricola e commerciale. La vita è influenzata dalle istituzioni locali e dalla presenza della nobiltà.",
            "Ducato sovrano governato da Maria Luigia d'Asburgo."
        ),

        entry(
            "modena",
            "Ducato di Modena e Reggio",
            .duchy,
            "Il Ducato di Modena e Reggio era governato da Francesco IV d'Asburgo-Este. Il territorio comprendeva anche Massa e Carrara.",
            "Provieni da un piccolo Stato governato da una dinastia legata agli Asburgo. La società è organizzata intorno alla corte, alle campagne e alle città ducali.",
            "Ducato sovrano della dinastia Asburgo-Este."
        ),

        entry(
            "lucca",
            "Ducato di Lucca",
            .duchy,
            "Il Ducato di Lucca era governato da Maria Luisa di Borbone-Spagna. Era stato creato dopo il Congresso di Vienna come Stato indipendente, con un assetto destinato a mutare in futuro.",
            "Provieni da una piccola realtà toscana, caratterizzata da città murate, attività agricole e una corte ducale.",
            "Ducato sovrano governato da Maria Luisa di Borbone."
        ),

        entry(
            "san-marino",
            "Repubblica di San Marino",
            .republic,
            "San Marino era una piccola repubblica indipendente, con istituzioni proprie e una lunga tradizione di autonomia politica.",
            "Provieni da una comunità montana con una forte identità civica. La vita è legata alle attività agricole, ai mestieri e alle istituzioni repubblicane.",
            "Repubblica indipendente con istituzioni autonome."
        ),

        // MARK: - Europa centrale

        entry(
            "austrian-empire",
            "Impero austriaco",
            .empire,
            "L'Impero austriaco era governato da Francesco I d'Asburgo. Comprendeva territori molto diversi tra loro: Austria, Boemia, Moravia, Galizia, Ungheria, Croazia, Transilvania, Lombardia e Veneto.",
            "Provieni da una delle grandi potenze europee. L'impero comprende popoli, lingue e tradizioni differenti, uniti sotto la dinastia degli Asburgo.",
            "Impero sovrano multinazionale governato dalla dinastia Asburgo."
        ),

        entry(
            "prussia",
            "Regno di Prussia",
            .kingdom,
            "La Prussia era governata da Federico Guglielmo III. Era una delle principali potenze della Confederazione germanica e possedeva territori separati geograficamente.",
            "Provieni da uno Stato caratterizzato da una forte organizzazione militare e amministrativa. L'agricoltura, l'artigianato e l'esercito hanno un ruolo centrale.",
            "Regno sovrano della dinastia Hohenzollern."
        ),

        entry(
            "bavaria",
            "Regno di Baviera",
            .kingdom,
            "La Baviera era governata da Ludovico I. Era un regno sovrano e membro della Confederazione germanica.",
            "Provieni da una regione dell'Europa centrale con tradizioni agricole, città commerciali, cultura cattolica e una forte identità regionale.",
            "Regno sovrano e membro della Confederazione germanica."
        ),

        entry(
            "saxony",
            "Regno di Sassonia",
            .kingdom,
            "Il Regno di Sassonia era governato da Antonio di Sassonia. Era uno Stato della Confederazione germanica, con una forte tradizione commerciale e manifatturiera.",
            "Provieni da una regione conosciuta per le sue città, le manifatture e l'artigianato. La vita economica è legata anche al commercio e alla produzione tessile.",
            "Regno sovrano e membro della Confederazione germanica."
        ),

        entry(
            "hanover",
            "Regno di Hannover",
            .kingdom,
            "Hannover era un regno governato da Giorgio IV in unione personale con la Corona britannica. Il territorio faceva parte della Confederazione germanica.",
            "Provieni da una terra agricola e commerciale della Germania settentrionale, legata alla monarchia britannica attraverso il sovrano comune.",
            "Regno sovrano in unione personale con la Corona britannica e membro della Confederazione germanica."
        ),

        entry(
            "wurttemberg",
            "Regno del Württemberg",
            .kingdom,
            "Il Württemberg era governato da Guglielmo I. Era uno Stato sovrano della Germania meridionale e membro della Confederazione germanica.",
            "Provieni da un regno dell'Europa centrale caratterizzato da agricoltura, piccoli centri urbani e tradizioni artigianali.",
            "Regno sovrano e membro della Confederazione germanica."
        ),

        entry(
            "baden",
            "Granducato di Baden",
            .duchy,
            "Il Baden era un granducato sovrano governato da Ludovico I. Faceva parte della Confederazione germanica.",
            "Provieni da una regione di confine tra il mondo germanico e quello francese. La vita è legata all'agricoltura, al commercio e alle città della valle del Reno.",
            "Granducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "hesse-darmstadt",
            "Granducato d'Assia",
            .duchy,
            "Il Granducato d'Assia era uno Stato della Confederazione germanica governato da Luigi II. Il territorio era diviso in aree geograficamente separate.",
            "Provieni da una realtà politica di dimensioni contenute, con città, villaggi agricoli e una corte granducale.",
            "Granducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "hesse-kassel",
            "Elettorato d'Assia",
            .territory,
            "L'Elettorato d'Assia era governato da Guglielmo II. Era uno Stato membro della Confederazione germanica e conservava la denominazione storica di elettorato.",
            "Provieni da uno Stato della Germania centrale, caratterizzato da città di mercato, proprietà rurali e istituzioni dinastiche.",
            "Stato autonomo della Confederazione germanica, governato da un principe elettore."
        ),

        entry(
            "brunswick",
            "Ducato di Brunswick",
            .duchy,
            "Il Ducato di Brunswick era uno Stato sovrano della Confederazione germanica. Nel 1827 era governato dal duca Carlo II.",
            "Provieni da una regione della Germania settentrionale, con tradizioni agricole e una città ducale importante per il commercio.",
            "Ducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "nassau",
            "Ducato di Nassau",
            .duchy,
            "Il Ducato di Nassau era governato da Guglielmo di Nassau. Era membro della Confederazione germanica e comprendeva territori lungo il Reno.",
            "Provieni da una regione di colline, vigneti e città commerciali, attraversata da importanti vie di comunicazione.",
            "Ducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "mecklenburg-schwerin",
            "Granducato di Meclemburgo-Schwerin",
            .duchy,
            "Il Meclemburgo-Schwerin era governato da Federico Francesco I. Era un granducato della Germania settentrionale e membro della Confederazione germanica.",
            "Provieni da una regione agricola e costiera, con grandi proprietà rurali e comunità legate al Mar Baltico.",
            "Granducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "mecklenburg-strelitz",
            "Granducato di Meclemburgo-Strelitz",
            .duchy,
            "Il Meclemburgo-Strelitz era un piccolo granducato della Germania settentrionale, governato da Giorgio e membro della Confederazione germanica.",
            "Provieni da un piccolo Stato agricolo, caratterizzato da villaggi, proprietà nobiliari e tradizioni locali.",
            "Granducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "oldenburg",
            "Granducato di Oldenburg",
            .duchy,
            "Oldenburg era un granducato sovrano della Germania settentrionale e membro della Confederazione germanica.",
            "Provieni da una regione caratterizzata da campagne, attività agricole e piccoli centri commerciali.",
            "Granducato sovrano e membro della Confederazione germanica."
        ),

        entry(
            "german-minor-states",
            "Altri Stati della Confederazione germanica",
            .confederation,
            "La Confederazione germanica comprendeva numerosi Stati sovrani di dimensioni ridotte, tra cui Sassonia-Weimar-Eisenach, Sassonia-Gotha-Altenburg, Sassonia-Meiningen, Sassonia-Coburgo-Saalfeld, Anhalt, Schwarzburg, Reuss e altri principati.",
            "Provieni da uno dei piccoli Stati tedeschi, dove la vita quotidiana è legata a una corte locale, alle campagne, ai mestieri e alle tradizioni della regione.",
            "Entità politica collettiva riferita agli Stati minori sovrani della Confederazione germanica. La provenienza precisa dovrà essere specificata in una fase successiva."
        ),

        entry(
            "german-free-cities",
            "Città libere della Confederazione germanica",
            .republic,
            "Amburgo, Brema, Lubecca e Francoforte sul Meno erano città libere e membri della Confederazione germanica. Conservavano ordinamenti autonomi e importanti funzioni commerciali.",
            "Provieni da una città indipendente, dove mercanti, artigiani, banchieri e corporazioni influenzano la vita pubblica.",
            "Città libere con ordinamenti autonomi e rappresentanza nella Confederazione germanica."
        ),

        entry(
            "liechtenstein",
            "Principato del Liechtenstein",
            .principality,
            "Il Liechtenstein era un principato sovrano governato dalla famiglia Liechtenstein e membro della Confederazione germanica.",
            "Provieni da un piccolo territorio alpino, caratterizzato da comunità rurali, agricoltura e tradizioni locali.",
            "Principato sovrano e membro della Confederazione germanica."
        ),

        // MARK: - Europa settentrionale

        entry(
            "sweden-norway",
            "Regno di Svezia e Norvegia",
            .kingdom,
            "Svezia e Norvegia erano unite sotto la stessa Corona dal 1814. Conservavano però istituzioni, leggi e ordinamenti distinti. Carlo XIV Giovanni era il sovrano comune.",
            "Provieni da una delle terre del Nord, dove il clima, le foreste, il mare e le grandi distanze condizionano la vita. La pesca, l'agricoltura, il legname e il commercio sono attività fondamentali.",
            "Unione personale tra due regni, con sovrano comune ma ordinamenti separati."
        ),

        entry(
            "denmark",
            "Regno di Danimarca",
            .kingdom,
            "La Danimarca era governata da Federico VI. La Corona danese comprendeva anche territori nordatlantici come Islanda, Fær Øer e Groenlandia.",
            "Provieni da una monarchia del Nord Europa, legata alla navigazione, alla pesca, all'agricoltura e ai traffici del Baltico.",
            "Regno sovrano governato dalla dinastia Oldenburg."
        ),

        entry(
            "finland",
            "Granducato di Finlandia",
            .territory,
            "La Finlandia era stata incorporata nell'Impero russo nel 1809 come granducato autonomo. Conservava una parte significativa delle proprie istituzioni e delle proprie leggi.",
            "Provieni da una terra settentrionale di foreste, laghi e piccoli insediamenti, dove la vita è condizionata da inverni rigidi e lunghe distanze.",
            "Granducato autonomo sotto la sovranità dell'Impero russo."
        ),

        entry(
            "iceland-faroes-greenland",
            "Islanda, Fær Øer e Groenlandia",
            .territory,
            "Islanda, Fær Øer e Groenlandia erano legate alla Corona danese. Erano territori nordatlantici con popolazioni ridotte e attività economiche prevalentemente legate alla pesca, all'allevamento e ai traffici marittimi.",
            "Provieni da una delle comunità dell'Atlantico settentrionale. La sopravvivenza dipende dal mare, dalle risorse locali e dalla capacità di affrontare condizioni ambientali difficili.",
            "Territori sotto la sovranità della Corona danese. Non costituivano Stati indipendenti."
        ),

        // MARK: - Europa orientale

        entry(
            "russian-empire",
            "Impero russo",
            .empire,
            "L'Impero russo era governato da Nicola I, salito al trono nel 1825. Si estendeva dall'Europa orientale fino all'Asia e comprendeva numerosi popoli e territori.",
            "Provieni da un impero immenso, dove le distanze sono enormi e le differenze sociali profonde. La società è fortemente gerarchica e la nobiltà terriera esercita grande influenza.",
            "Impero sovrano governato dalla dinastia Romanov."
        ),

        entry(
            "congress-poland",
            "Regno del Congresso (Polonia)",
            .kingdom,
            "Il Regno del Congresso era stato creato nel 1815. Aveva una propria costituzione e istituzioni, ma era legato all'Impero russo attraverso l'unione personale con lo zar.",
            "Provieni da una terra con una forte identità nazionale, dove la memoria della precedente indipendenza polacca rimane viva e le tensioni con il potere russo sono profonde.",
            "Regno costituzionale in unione personale con l'Impero russo. Nicola I era re di Polonia."
        ),

        entry(
            "krakow",
            "Città Libera di Cracovia",
            .republic,
            "La Città Libera di Cracovia era stata istituita nel 1815 sotto la protezione congiunta di Austria, Prussia e Russia. Aveva un proprio ordinamento repubblicano.",
            "Provieni da una piccola comunità urbana polacca, dove università, commercio e identità nazionale hanno un ruolo importante.",
            "Repubblica autonoma sotto la protezione delle tre potenze confinanti."
        ),

        // MARK: - Balcani e area ottomana

        entry(
            "ottoman-empire",
            "Impero ottomano",
            .empire,
            "L'Impero ottomano era governato dal sultano Mahmud II. Comprendeva territori nei Balcani, in Anatolia, nel Medio Oriente e nel Nord Africa. Il governo stava affrontando tensioni interne e movimenti indipendentisti.",
            "Provieni da un impero multiculturale, dove comunità musulmane, cristiane ed ebraiche convivono in una società articolata. Lingue, religioni e tradizioni cambiano sensibilmente da una regione all'altra.",
            "Impero sovrano governato dal sultano ottomano. Mahmud II regnava nel 1827."
        ),

        entry(
            "serbia",
            "Principato di Serbia",
            .principality,
            "La Serbia era un principato autonomo in via di consolidamento dopo le rivolte contro il dominio ottomano. Miloš Obrenović esercitava il potere come principe.",
            "Provieni da una terra balcanica dove le comunità locali conservano forti tradizioni, legami familiari e una memoria recente di rivolte e conflitti.",
            "Principato autonomo sotto sovranità ottomana, con un crescente grado di autogoverno."
        ),

        entry(
            "wallachia",
            "Principato di Valacchia",
            .principality,
            "La Valacchia era un principato danubiano governato da un principe locale, sotto la sovranità ottomana e con forte influenza russa dopo la guerra del 1828-1829, che però non era ancora iniziata.",
            "Provieni da una regione di pianure fertili, grandi proprietà terriere e comunità rurali, attraversata da commerci e influenze politiche straniere.",
            "Principato autonomo tributario dell'Impero ottomano nel 1827."
        ),

        entry(
            "moldavia",
            "Principato di Moldavia",
            .principality,
            "La Moldavia era un principato autonomo tributario dell'Impero ottomano. La sua posizione tra l'Europa centrale, il mondo russo e i Balcani la rendeva strategicamente importante.",
            "Provieni da una regione agricola e di frontiera, caratterizzata da villaggi, grandi proprietà e una società influenzata da potenze vicine.",
            "Principato autonomo sotto sovranità ottomana."
        ),

        entry(
            "montenegro",
            "Montenegro",
            .indigenousPolity,
            "Il Montenegro era una realtà politica montana con un'organizzazione particolare, guidata dai vladika della dinastia Petrović-Njegoš. L'autorità del sovrano spirituale e politico era legata alle comunità tribali.",
            "Provieni da una terra montuosa, dove i legami familiari, le tradizioni guerriere e l'autonomia delle comunità locali hanno un'importanza fondamentale.",
            "Entità politica autonoma di fatto, con sovranità e riconoscimento internazionale non pienamente definiti."
        ),

        entry(
            "greek-insurrection",
            "Grecia insorta",
            .disputed,
            "La guerra d'indipendenza greca era iniziata nel 1821. Nel 1827 la rivolta contro il dominio ottomano era ancora in corso. Il Trattato di Londra del luglio 1827 propose un'autonomia greca sotto sovranità ottomana.",
            "Provieni da una terra attraversata dalla guerra. Le comunità greche vivono tra resistenza, occupazione, distruzione e speranza di indipendenza.",
            "Territorio insorto contro l'Impero ottomano. L'indipendenza non era ancora formalmente riconosciuta nel 1827."
        ),

        entry(
            "ionian-islands",
            "Stati Uniti delle Isole Ionie",
            .protectorate,
            "Le Isole Ionie costituivano una repubblica federale sotto protezione britannica. La loro autonomia era regolata da istituzioni proprie, mentre la Gran Bretagna esercitava il ruolo di potenza protettrice.",
            "Provieni da una comunità insulare mediterranea, dove il commercio marittimo, le tradizioni greche e le influenze britanniche si incontrano.",
            "Repubblica federale autonoma sotto protettorato britannico."
        ),

        entry(
            "malta",
            "Malta",
            .colony,
            "Malta era sotto il controllo britannico dal 1800. La sua posizione nel Mediterraneo la rendeva una base navale e commerciale strategica.",
            "Provieni da un'isola mediterranea attraversata da marinai, soldati, mercanti e viaggiatori. Il mare è parte essenziale della vita quotidiana.",
            "Possedimento britannico, amministrato sotto il controllo della Corona."
        )
    ]

    static func origins(in region: HistoricalRegion) -> [HistoricalOrigin] {
        region == .europe ? all : []
    }

    static func origin(withID id: String) -> HistoricalOrigin? {
        all.first { $0.id == id }
    }

    private static func entry(
        _ id: String,
        _ name: String,
        _ status: HistoricalPoliticalStatus,
        _ historical: String,
        _ player: String,
        _ sovereignty: String
    ) -> HistoricalOrigin {
        HistoricalOrigin(
            id: id,
            name: name,
            region: .europe,
            politicalStatus: status,
            historicalDescription: historical,
            playerDescription: player,
            sovereigntyDescription: sovereignty,
            verificationStatus: .partial,
            referenceDate: referenceDate
        )
    }
}
