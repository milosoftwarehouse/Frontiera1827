import Foundation

struct CharacterThought: Identifiable, Equatable {
    let id: String
    let text: String
}

struct CharacterThoughtContext {
    let hydration: Double
    let energy: Double
    let fatigue: Double
    let bodyTemperature: Double
    let bodyCleanliness: Double
    let activity: CharacterActivityLevel
    let weather: WorldWeatherCondition
    let outdoorTemperature: Double
    let isNight: Bool
    let isInsideTent: Bool
    let isCampfireBurning: Bool
    let selectedHotspot: String?
}

/// Seleziona un pensiero compatibile con le condizioni del personaggio e del campo.
struct CharacterThoughtEngine {
    private var recentThoughtIDs: [String] = []

    mutating func nextThought(for context: CharacterThoughtContext) -> CharacterThought {
        var candidates: [(id: String, priority: Int, lines: [String])] = []

        func add(_ id: String, priority: Int, _ lines: [String]) {
            let catalogLines = CharacterThoughtLibrary.messages(for: id)
            candidates.append((id, priority, catalogLines.isEmpty ? lines : catalogLines))
        }

        if context.hydration <= 15 {
            add(
                "dehydration-critical", priority: 100,
                [
                    "La gola mi brucia. Devo trovare acqua, subito.",
                    "Mi gira la testa… non posso ignorare questa sete.",
                    "Ogni passo costa fatica. Prima devo bere."
                ])
        } else if context.hydration <= 35 {
            add(
                "thirst", priority: 75,
                [
                    "Un sorso d'acqua mi farebbe proprio bene.",
                    "La borraccia non dovrebbe restare vuota ancora a lungo.",
                    "Mi sto seccando la gola. È ora di bere."
                ])
        }

        if context.energy <= 10 {
            add(
                "energy-critical", priority: 98,
                [
                    "Sono allo stremo. Devo mangiare qualcosa.",
                    "Le gambe non reggeranno ancora a lungo senza cibo.",
                    "Mi manca la forza. Prima trovo da mangiare, poi riparto."
                ])
        } else if context.energy <= 30 {
            add(
                "hunger", priority: 72,
                [
                    "Dovrei mettere qualcosa sotto i denti.",
                    "Un pasto caldo rimetterebbe ordine nei pensieri.",
                    "È da troppo che non mangio."
                ])
        }

        if context.bodyTemperature <= 35 {
            add(
                "hypothermia", priority: 100,
                [
                    "Il freddo mi sta entrando nelle ossa. Devo scaldarmi.",
                    "Le mani si stanno intorpidendo… cerco riparo e calore.",
                    "Non posso restare esposto così. Fuoco, subito."
                ])
        } else if context.bodyTemperature >= 39 {
            add(
                "overheating", priority: 95,
                [
                    "Sto bruciando. Mi serve ombra e acqua.",
                    "Questo caldo mi sta svuotando le forze.",
                    "Devo fermarmi un momento e trovare un po' di fresco."
                ])
        }

        if context.fatigue >= 90 {
            add(
                "exhaustion-critical", priority: 96,
                [
                    "Non riesco quasi a tenere gli occhi aperti.",
                    "Devo fermarmi. Se continuo così finirò per crollare.",
                    "Ogni muscolo protesta. Ho bisogno di dormire."
                ])
        } else if context.fatigue >= 70 {
            add(
                "fatigue-high", priority: 70,
                [
                    "Un letto e qualche ora di sonno… nient'altro conta adesso.",
                    "La stanchezza si fa sentire. Dovrei cercare un posto sicuro.",
                    "Mi servirebbe una notte intera di riposo."
                ])
        }

        if context.bodyCleanliness <= 20 {
            add(
                "cleanliness", priority: 38,
                [
                    "Un bagno nel torrente non sarebbe una cattiva idea.",
                    "Mi sento impolverato da capo a piedi.",
                    "Quando trovo acqua, mi do una ripulita."
                ])
        }

        if context.isInsideTent {
            add(
                "tent", priority: 18,
                [
                    "Qui dentro almeno posso tirare il fiato.",
                    "La tela tiene fuori il vento. Per stanotte basterà.",
                    "Dopo tutta quella strada, questo giaciglio sembra un lusso."
                ])
        } else if context.weather.producesPrecipitation {
            add(
                "precipitation", priority: 28,
                [
                    "Con questo tempo, meglio tenere la polvere da sparo all'asciutto.",
                    "La pioggia non accenna a smettere. Cerco un riparo.",
                    "Il sentiero sarà un pantano se continua così."
                ])
        }

        if context.outdoorTemperature < 5 {
            add(
                "cold-weather", priority: 34,
                [
                    "L'aria punge. Mi tengo vicino al fuoco.",
                    "Dovrei coprirmi meglio prima che cali la notte.",
                    "Questo freddo si fa sentire anche attraverso il cappotto."
                ])
        } else if context.outdoorTemperature > 28 {
            add(
                "hot-weather", priority: 30,
                [
                    "Con questo caldo devo dosare le forze e bere spesso.",
                    "Il sole picchia forte. Meglio fermarsi all'ombra.",
                    "L'acqua finirà in fretta con quest'afa."
                ])
        }

        if context.selectedHotspot == "fire" {
            add(
                "fire-hotspot", priority: 22,
                context.isCampfireBurning
                    ? [
                        "Le braci sono vive. Devo controllare quanta legna resta.",
                        "Il fuoco tiene lontano il freddo e gli animali."
                    ]
                    : [
                        "Senza fuoco la notte sarà lunga.",
                        "Mi servono legna asciutta e un'esca per accendere il focolare."
                    ])
        } else if context.selectedHotspot == "horse" {
            add(
                "horse-hotspot", priority: 16,
                [
                    "Il cavallo avrà bisogno di acqua e foraggio.",
                    "Controllo che la sella e le bisacce siano a posto.",
                    "Non posso chiedergli un'altra giornata di strada senza una pausa."
                ])
        } else if context.selectedHotspot == "supplies" {
            add(
                "supplies-hotspot", priority: 16,
                [
                    "Meglio controllare le provviste prima di mettermi in cammino.",
                    "Devo tenere d'occhio le scorte rimaste.",
                    "Se manca qualcosa, è il momento di accorgermene."
                ])
        }

        if context.isNight {
            add(
                "night", priority: 12,
                [
                    "Il bosco cambia faccia dopo il tramonto.",
                    "Di notte ogni rumore sembra più vicino.",
                    "Meglio sistemare il campo prima che faccia buio del tutto."
                ])
        }

        switch context.activity {
        case .resting:
            add(
                "activity-resting", priority: 8,
                [
                    "Per ora posso rallentare e ascoltare il bosco.",
                    "Un momento di quiete aiuta a rimettere in fila i pensieri."
                ])
        case .light:
            add(
                "activity-light", priority: 10,
                [
                    "Procedo con calma: non c'è motivo di sprecare energie.",
                    "Un passo alla volta, e tengo d'occhio il terreno."
                ])
        case .moderate, .riding:
            add(
                "activity-moderate", priority: 10,
                [
                    "Il lavoro si fa sentire. Tengo un ritmo regolare.",
                    "Non devo perdere la concentrazione adesso."
                ])
        case .intense, .extreme:
            add(
                "activity-hard", priority: 14,
                [
                    "Questo lavoro mi sta prosciugando. Una pausa dopo.",
                    "Respiro a fondo e continuo: manca poco.",
                    "Devo ricordarmi di bere quando avrò finito."
                ])
        }

        if candidates.isEmpty {
            add(
                "idle", priority: 0,
                [
                    "Il silenzio del bosco non è mai davvero silenzio.",
                    "Tengo gli occhi aperti e ascolto.",
                    "Un uomo solo deve imparare a fidarsi del proprio istinto."
                ])
        }

        let highestPriority = candidates.map(\.priority).max() ?? 0
        let highestPriorityCandidates = candidates.filter { $0.priority == highestPriority }
        let unseenCandidates = highestPriorityCandidates.filter { candidate in
            candidate.lines.contains {
                !recentThoughtIDs.contains("\(candidate.id):\($0)")
            }
        }
        let chosen =
            (unseenCandidates.isEmpty ? highestPriorityCandidates : unseenCandidates)
            .randomElement() ?? ("idle", 0, ["Tengo gli occhi aperti e ascolto."])
        let unseenLines = chosen.lines.filter {
            !recentThoughtIDs.contains("\(chosen.id):\($0)")
        }
        let line =
            (unseenLines.isEmpty ? chosen.lines : unseenLines)
            .randomElement() ?? "Tengo gli occhi aperti e ascolto."
        let thoughtID = "\(chosen.id):\(line)"
        let thought = CharacterThought(id: thoughtID, text: line)

        recentThoughtIDs.append(thoughtID)
        if recentThoughtIDs.count > 8 {
            recentThoughtIDs.removeFirst(recentThoughtIDs.count - 8)
        }
        return thought
    }
}
