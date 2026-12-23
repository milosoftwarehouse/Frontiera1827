import Foundation

/// Elenca le origini dell’America centrale nel contesto storico del gioco.
enum CentralAmericanOriginCatalog {

    static let referenceDate = "31 dicembre 1827"

    static let all: [HistoricalOrigin] = [

        HistoricalOrigin(
            id: "mexico",
            name: "Repubblica Federale del Messico",
            region: .centralAmerica,
            politicalStatus: .republic,
            historicalDescription:
                "Il Messico nacque come Stato indipendente dopo la caduta del Primo Impero messicano nel 1823. Nel 1824 adottò una costituzione federale, dando vita alla Repubblica Federale degli Stati Uniti Messicani. Nel 1827 il Paese era attraversato da tensioni politiche tra federalisti e centralisti.",
            playerDescription:
                "Sei nato in una giovane repubblica che cerca di consolidare la propria identità dopo anni di rivoluzioni e conflitti. Le differenze regionali, le ambizioni politiche e le difficoltà economiche caratterizzano la vita del Paese.",
            sovereigntyDescription:
                "Repubblica federale indipendente, organizzata in Stati membri dotati di proprie istituzioni.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "guatemala",
            name: "Stato del Guatemala",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "Il Guatemala era uno dei cinque Stati costitutivi della Repubblica Federale dell'America Centrale. La città di Guatemala era la capitale federale e il territorio conservava un'importanza politica ed economica considerevole nella regione.",
            playerDescription:
                "Sei originario del Guatemala, una terra caratterizzata da antiche tradizioni, città coloniali, comunità indigene e profonde differenze sociali. La vita quotidiana si svolge in un periodo di instabilità politica e trasformazioni istituzionali.",
            sovereigntyDescription:
                "Stato membro della Repubblica Federale dell'America Centrale. Non costituiva nel 1827 una repubblica indipendente separata dalla federazione.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "el_salvador",
            name: "Stato di El Salvador",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "El Salvador era uno dei cinque Stati della Repubblica Federale dell'America Centrale. Aveva proclamato la propria indipendenza dalla Spagna nel 1821 e aveva resistito all'annessione al Primo Impero messicano. Nel 1827 la regione era coinvolta nelle tensioni politiche e militari della federazione.",
            playerDescription:
                "Sei originario di una regione densamente popolata, con comunità agricole, centri commerciali e una forte tradizione politica. Le rivalità tra le diverse correnti ideologiche influenzano la vita della popolazione.",
            sovereigntyDescription:
                "Stato membro della Repubblica Federale dell'America Centrale, con istituzioni proprie ma inserito in un ordinamento federale.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "honduras",
            name: "Stato dell'Honduras",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "L'Honduras era uno dei cinque Stati membri della Repubblica Federale dell'America Centrale. Il territorio comprendeva importanti centri coloniali e aree rurali, con una popolazione distribuita tra montagne, vallate e coste caraibiche.",
            playerDescription:
                "Sei nato in una terra di montagne, foreste e insediamenti sparsi. La vita è legata all'agricoltura, all'allevamento, ai commerci locali e ai rapporti con le autorità politiche e militari.",
            sovereigntyDescription:
                "Stato membro della Repubblica Federale dell'America Centrale, non ancora una repubblica indipendente.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "nicaragua",
            name: "Stato del Nicaragua",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "Il Nicaragua faceva parte della Repubblica Federale dell'America Centrale. La regione comprendeva importanti centri urbani come León e Granada, caratterizzati da rivalità politiche e interessi economici differenti.",
            playerDescription:
                "Sei originario di una terra di laghi, vulcani e grandi vie di comunicazione naturali. Le città, le campagne e gli insediamenti commerciali sono attraversati da tensioni tra gruppi politici e interessi locali.",
            sovereigntyDescription:
                "Stato membro della Repubblica Federale dell'America Centrale. Le sue istituzioni erano inserite nell'ordinamento federale.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "costa_rica",
            name: "Stato della Costa Rica",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "La Costa Rica era il più meridionale dei cinque Stati membri della Repubblica Federale dell'America Centrale. Aveva una popolazione relativamente ridotta e un'economia prevalentemente agricola, con importanti insediamenti nella Valle Centrale.",
            playerDescription:
                "Sei nato in una regione caratterizzata da piccoli centri abitati, attività agricole e comunità relativamente distanti dai grandi centri di potere della federazione. La vita è legata alla terra e ai commerci regionali.",
            sovereigntyDescription:
                "Stato membro della Repubblica Federale dell'America Centrale, con amministrazione propria ma senza sovranità internazionale indipendente.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "chiapas",
            name: "Chiapas",
            region: .centralAmerica,
            politicalStatus: .territory,
            historicalDescription:
                "Il Chiapas aveva fatto parte dell'antica Capitaneria Generale del Guatemala, ma dopo un periodo di transizione politica si era unito al Messico nel 1824. Nel 1827 era uno Stato della Repubblica Federale Messicana.",
            playerDescription:
                "Sei originario di una regione di montagne, foreste e comunità indigene, con una forte eredità culturale mesoamericana e una storia politica legata sia al Guatemala sia al Messico.",
            sovereigntyDescription:
                "Territorio appartenente alla Repubblica Federale del Messico. Non faceva parte della Repubblica Federale dell'America Centrale.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "soconusco",
            name: "Soconusco",
            region: .centralAmerica,
            politicalStatus: .disputed,
            historicalDescription:
                "Il Soconusco era una regione di confine tra il Chiapas e il Guatemala. Dopo l'indipendenza, la sua appartenenza politica divenne oggetto di contesa tra le autorità messicane e quelle centroamericane. Nel 1827 la situazione non era ancora definitivamente risolta.",
            playerDescription:
                "Sei nato in una terra di confine, dove le identità locali e le appartenenze politiche sono incerte. I rapporti con le autorità messicane e centroamericane possono essere complicati e mutevoli.",
            sovereigntyDescription:
                "Territorio conteso tra il Messico e la Repubblica Federale dell'America Centrale. Non attribuire una sovranità definitiva per il 1827.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "british_honduras",
            name: "Honduras Britannico",
            region: .centralAmerica,
            politicalStatus: .colony,
            historicalDescription:
                "L'area dell'attuale Belize era conosciuta come insediamento britannico dell'Honduras Britannico. Nel 1827 la presenza britannica era consolidata soprattutto attraverso gli insediamenti costieri e il commercio del legname, sebbene la situazione giuridica e territoriale fosse ancora controversa.",
            playerDescription:
                "Sei originario di una regione tropicale caraibica, caratterizzata da insediamenti commerciali, lavoratori del legname, marinai e comunità di diversa provenienza. La presenza britannica influenza profondamente i rapporti economici e sociali.",
            sovereigntyDescription:
                "Insediamento britannico di fatto, soggetto a rivendicazioni e controversie territoriali. Non va confuso con una colonia formalmente organizzata secondo i confini successivi.",
            verificationStatus: .partial
        ),

        HistoricalOrigin(
            id: "mosquito_coast",
            name: "Costa dei Mosquito",
            region: .centralAmerica,
            politicalStatus: .indigenousPolity,
            historicalDescription:
                "La Costa dei Mosquito si estendeva lungo il litorale caraibico dell'America Centrale. Era caratterizzata dalla presenza del Regno dei Mosquito, una realtà politica indigena con rapporti diplomatici e commerciali con la Gran Bretagna. L'influenza britannica era significativa, ma non equivaleva a un controllo coloniale uniforme dell'intero territorio.",
            playerDescription:
                "Sei originario di una regione caraibica di foreste, fiumi e coste, dove le comunità indigene mantengono tradizioni e autorità locali. I rapporti commerciali e politici con gli stranieri rappresentano una componente importante della vita quotidiana.",
            sovereigntyDescription:
                "Autorità politica indigena del Regno dei Mosquito, con forte influenza britannica. La situazione territoriale e diplomatica non corrispondeva a quella di uno Stato coloniale britannico pienamente amministrato.",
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
