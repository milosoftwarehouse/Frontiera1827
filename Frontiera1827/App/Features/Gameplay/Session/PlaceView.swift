import SwiftUI

struct PlaceNote {
    let artIndex: Int
    let arrival: String
    let detail: String

    static let all: [String: PlaceNote] = [
        "Radura del bosco": PlaceNote(artIndex: 0, arrival: "L’atto di proprietà indica proprio questo luogo. Tra i pini si apre una radura ampia, e un vecchio palo segna il confine del terreno.", detail: "La carta combacia con i segni incisi sul palo. È il primo punto fermo del terreno lasciato da tuo padre."),
        "Mount Mercy": PlaceNote(artIndex: 1, arrival: "La salita finisce contro il cielo. Una croce di larice trattiene un mucchio di sassi portati fin quassù dalle valli.", detail: "Una pietra ha dentro una conchiglia. L’hai trovata nel posto più alto della contea."),
        "Silver Falls": PlaceNote(artIndex: 2, arrival: "Il vento spinge la cascata di lato e per un istante lascia scoperta la parete nera.", detail: "Dietro il velo d’acqua distingui i pioli di una scala. I primi tre sono stati tolti."),
        "Mirror Lake": PlaceNote(artIndex: 3, arrival: "La riva è così bassa che il cavallo sembra camminare dentro le nuvole.", detail: "Una sola increspatura attraversa il lago. Al centro affiora il muso di una lontra."),
        "White Scar": PlaceNote(artIndex: 4, arrival: "La montagna si apre in una lunga ferita di pietra chiara. Il sentiero corre lungo il labbro inferiore.", detail: "Un vecchio chiodo di ferro è piegato verso valle. Attorno al gambo resiste un filo di corda."),
        "Fort Mercy": PlaceNote(artIndex: 5, arrival: "Due sentinelle si danno il cambio sopra la palizzata. Il portone resta aperto per un carro di fieno.", detail: "Sulla trave si leggono le altezze raggiunte dalla neve. La tacca più alta supera la tua testa."),
        "Iron Gate Pass": PlaceNote(artIndex: 6, arrival: "Due costole di roccia stringono il passo. Sul fondo, le ruote hanno scavato guide parallele.", detail: "La parete porta i segni dei mozzi. Qui due carri non sono mai passati insieme."),
        "Longhorn Ranch": PlaceNote(artIndex: 7, arrival: "Il recinto piega intorno a una quercia. Decine di corna chiare si muovono oltre la staccionata.", detail: "Un ragazzo conta le bestie con sassolini in tasca. Al tuo passaggio perde il conto e ricomincia."),
        "Black Pine Forest": PlaceNote(artIndex: 8, arrival: "Il bosco inghiotte il rumore della pista in pochi passi. C’è odore di corteccia bagnata.", detail: "Sui pini una serie di tagli obliqui conduce a una carbonaia coperta di terra."),
        "Whispering Pines": PlaceNote(artIndex: 9, arrival: "Il vento passa fra gli aghi in ondate. Per un tratto giureresti di sentire il tuo nome.", detail: "Due rami sfregano l’uno contro l’altro. Basta separarli perché la voce taccia."),
        "Silver Creek Mill": PlaceNote(artIndex: 10, arrival: "La ruota del mulino si arresta a ogni giro sullo stesso punto. Dalle finestre filtra polvere di farina.", detail: "Nel canale un cucchiaio di legno gira in tondo senza mai finire fra le pale."),
        "Eagle's Table": PlaceNote(artIndex: 11, arrival: "La cima è piana come un tavolo. Puoi seguire il corso del grande fiume per miglia.", detail: "Un mucchio di ossicini lucidi rivela dove le aquile consumano il pasto."),
        "Ironwood Bridge": PlaceNote(artIndex: 12, arrival: "L’impalcato è scuro di pece. Alla testata del ponte una sbarra poggia su due barili.", detail: "Il pedaggio è inciso sul legno. Per le pecore si paga a dozzine, per le oche nessuno ha deciso."),
        "Dead Man's Pass": PlaceNote(artIndex: 13, arrival: "La pista scende fra due pareti così vicine che ti viene spontaneo abbassare la voce.", detail: "Dietro una svolta, una lapide porta soltanto una data e il disegno di una barca."),
        "Pine Ridge": PlaceNote(artIndex: 14, arrival: "I tetti di scandole seguono il crinale. Da una falegnameria escono trucioli lunghi come nastri.", detail: "Sulla soglia sono allineate cinque sedie nuove, dalla più grande a una minuscola."),
        "Skywatch Peak": PlaceNote(artIndex: 15, arrival: "Un palo piantato sulla vetta regge un anello d’ottone. Attraverso il foro si vede il nord della contea.", detail: "La base è coperta di minuscoli segni a raggiera. Ogni solco punta a una cima."),
        "Coyote Springs": PlaceNote(artIndex: 16, arrival: "L’acqua affiora fra ciottoli rotondi e si perde sotto la sabbia dopo una ventina di passi.", detail: "Nella mota si sovrappongono impronte di coyote e le piccole stelle lasciate dagli uccelli."),
        "Thunderfalls": PlaceNote(artIndex: 17, arrival: "Senti il salto dell’acqua nelle costole prima di vederlo. La briglia vibra contro il palmo.", detail: "Due pescatori comunicano a gesti. Uno apre le braccia così tanto che l’altro scoppia a ridere."),
        "Raven Bluff": PlaceNote(artIndex: 18, arrival: "I corvi risalgono la scarpata senza battere le ali. Sotto il ciglio il terreno si fa cavo.", detail: "Un nido è intessuto di filo di rame. Un pezzetto di specchio rimanda la luce fra i rami."),
        "Northpass": PlaceNote(artIndex: 19, arrival: "La strada si divide davanti a una locanda stretta fra il fiume e il pendio.", detail: "Un’insegna girevole indica letti liberi da un lato e fieno asciutto dall’altro."),
        "Dry Crossing": PlaceNote(artIndex: 20, arrival: "Il guado è un ventaglio di ghiaia. Sulla riva opposta una pertica segna il livello delle piene.", detail: "Un ferro di cavallo è rimasto imprigionato fra due pietre, con tutti i chiodi al loro posto."),
        "Grandview Falls": PlaceNote(artIndex: 21, arrival: "La pista si allarga in una terrazza sopra una catena di salti d’acqua.", detail: "Una panca è stata spostata tante volte da lasciare nell’erba un arco perfetto."),
        "Red Creek": PlaceNote(artIndex: 22, arrival: "Una striscia di terra rossa entra in paese sotto le ruote dei carri. Davanti alla bottega si forma già una fila.", detail: "La prima della fila è una bambina con un uovo solo, avvolto in una pezzuola."),
        "Stoneford": PlaceNote(artIndex: 23, arrival: "Pietre squadrate emergono dal guado. Le case sull’altra sponda hanno fondamenta dello stesso colore.", detail: "Su ogni pietra è inciso un numero. Dove manca il sette la corrente fa un piccolo vortice."),
        "Pine Creek Sawmill": PlaceNote(artIndex: 24, arrival: "I tronchi arrivano a pelo d’acqua, trattenuti da una catena. La sega morde il primo con un ritmo lento.", detail: "Il segantino riconosce il proprietario di ogni tronco da un marchio grande quanto una moneta."),
        "Ash Creek": PlaceNote(artIndex: 25, arrival: "Un velo di cenere resta sotto le felci nuove. Il ruscello scorre limpido fra i tronchi anneriti.", detail: "Da una ceppaia carbonizzata spuntano tre getti di un verde quasi trasparente."),
        "Crossroads Station": PlaceNote(artIndex: 26, arrival: "Quattro strade si incontrano davanti alla rimessa. I cavalli freschi aspettano già con i finimenti addosso.", detail: "Lo stalliere tiene un orologio fermo appeso a un chiodo. Dice che almeno due volte al giorno la diligenza arriva puntuale."),
        "Buffalo Hollow": PlaceNote(artIndex: 27, arrival: "Il vento si placa appena scendi nella conca. L’erba conserva grandi impronte circolari.", detail: "In una depressione trovi un ciuffo di pelo bruno abbastanza fitto da trattenere la rugiada."),
        "Lone Oak": PlaceNote(artIndex: 28, arrival: "La quercia è visibile da ogni strada. Sotto la chioma si incrociano orme di uomini e animali.", detail: "Un ramo basso porta una lunga cicatrice levigata dalle corde delle altalene."),
        "Harvest Hill Farm": PlaceNote(artIndex: 29, arrival: "Il granaio ha le porte spalancate. Un gatto segue con gli occhi la polvere sospesa sopra i sacchi.", detail: "Sul muro della stalla una fila di pannocchie è ordinata per colore, dal bianco al viola."),
        "Widow's Lake": PlaceNote(artIndex: 30, arrival: "Una casa senza camino guarda il lago. Una piccola campana è appesa sopra la porta.", detail: "La corda della campana arriva fino all’acqua. All’estremità galleggia un sughero."),
        "Saint Matthew Church": PlaceNote(artIndex: 31, arrival: "I gradini della chiesa sono consumati al centro. La porta accostata lascia passare una voce che prova un inno.", detail: "Sul davanzale ci sono tre libri aperti alla stessa pagina, ciascuno in una lingua diversa."),
        "Broken Wheel Station": PlaceNote(artIndex: 32, arrival: "Una ruota spezzata pende sopra la rimessa. Dietro la tettoia il fabbro sta scaldando un cerchione.", detail: "Su uno scaffale riposano i mozzi salvati da carri di ogni misura. Uno è diventato un portacandele."),
        "Devil's Cut": PlaceNote(artIndex: 33, arrival: "La pista è stata intagliata nella parete. I segni dei picconi sono ancora visibili all’altezza delle spalle.", detail: "A metà del taglio due serie di colpi si incontrano fuori asse di quasi un piede."),
        "Blackwater Marsh": PlaceNote(artIndex: 34, arrival: "Il fondo nero inganna l’occhio. Solo la fila dei pali distingue il sentiero dalla palude.", detail: "Una rana occupa la cima di ogni palo, tranne l’ultimo. Su quello aspetta un serpente."),
        "Buffalo Plains": PlaceNote(artIndex: 35, arrival: "Le piste dei bisonti corrono affiancate fin dove arriva lo sguardo. La terra è battuta come un pavimento.", detail: "Una vecchia orma è diventata una pozza. Vi si specchia un intero stormo."),
        "Old Copper Mine": PlaceNote(artIndex: 36, arrival: "Una vena verde corre sopra l’ingresso della miniera. Dal buio arriva una corrente d’aria fredda.", detail: "Su un puntello sono segnati i turni. L’ultima riga comincia con dodici nomi e finisce con una domanda."),
        "Dunston": PlaceNote(artIndex: 37, arrival: "Il rumore delle ruote cambia appena tocchi la strada principale. Sotto la polvere ci sono assi di quercia.", detail: "Un tipografo appende un foglio ancora umido. Prima di allontanarsi corregge una lettera con la penna."),
        "Heron Marsh": PlaceNote(artIndex: 38, arrival: "Una passerella di tavole entra nel canneto. Gli aironi restano immobili al tuo passaggio.", detail: "Una penna grigia incastrata fra due assi indica la direzione del vento meglio di una banderuola."),
        "Whisper Canyon": PlaceNote(artIndex: 39, arrival: "La gola si biforca oltre una parete liscia. Il suono degli zoccoli torna da entrambe le aperture.", detail: "Pronunci una parola sottovoce. L’ultima sillaba ritorna dalla gola più lontana."),
        "Camp Liberty": PlaceNote(artIndex: 40, arrival: "Le tende formano un semicerchio intorno a un palo senza bandiera. Da un paiolo arriva odore di cipolle.", detail: "Al centro del campo una scacchiera è incisa su una cassa. Le pedine sono tappi e bottoni."),
        "The Red Stones": PlaceNote(artIndex: 41, arrival: "Torri di arenaria emergono dalla pianura come i comignoli di una città sepolta.", detail: "Fra due colonne passa un filo di vento tanto freddo da appannare la fibbia della sella."),
        "Mustang Range": PlaceNote(artIndex: 42, arrival: "La cresta si apre su un pascolo riparato. Una fila di cavalli senza sella scende verso l’acqua.", detail: "Una giumenta si ferma ogni pochi passi finché un puledro non le raggiunge il fianco."),
        "Riverport Landing": PlaceNote(artIndex: 43, arrival: "L’approdo odora di canapa bagnata e melassa. Le passerelle si alzano e si abbassano sotto i facchini.", detail: "Un uomo scrive nomi di città sui barili. Sul più piccolo ha scritto soltanto «Mamma»."),
        "The Last Mile": PlaceNote(artIndex: 44, arrival: "La strada si stringe fra due fossati. Un cippo inclinato segna l’ultimo miglio della contea.", detail: "Sul lato rivolto a sud qualcuno ha inciso «Il primo». Devi scendere di sella per leggerlo."),
        "High Prairie Reserve": PlaceNote(artIndex: 45, arrival: "L’erba alta arriva alle staffe. La pista si perde su un crinale aperto a tutti i venti.", detail: "Una lunga fila di pietre basse continua oltre la collina. Nessuna è più grande di quanto due mani possano sollevare."),
    ]
}


struct VisitedPlaceSceneView: View {
    let name: String
    let ranchDeedNeedsRegistration: Bool
    let ranchDeedRegistered: Bool
    let registerRanchDeed: () -> Void
    let returnToPlace: () -> Void

    var body: some View {
        standardVisitedScene
        .background(FrontierPalette.ink.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private var standardVisitedScene: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                TravelPainting(art: .place(name), ratio: geometry.size.width / max(1, geometry.size.height))
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.clear, .black.opacity(0.15), .black.opacity(0.88)],
                    startPoint: .center,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 12) {
                    Text("VISITA")
                        .font(.caption.bold())
                        .tracking(3)
                        .foregroundStyle(FrontierPalette.gold)
                    Text(name)
                        .font(.system(.largeTitle, design: .serif, weight: .bold))
                        .multilineTextAlignment(.center)
                    if name == "Dunston" {
                        if ranchDeedNeedsRegistration {
                            Button("Registra l’atto del ranch", systemImage: "checkmark.seal.fill", action: registerRanchDeed)
                                .buttonStyle(.borderedProminent)
                                .tint(FrontierPalette.pine)
                        } else if ranchDeedRegistered {
                            Label("Atto del ranch registrato", systemImage: "checkmark.seal.fill")
                        }
                    }
                    Button(action: returnToPlace) {
                        Label("Torna alla sosta", systemImage: "arrow.uturn.backward")
                            .font(.system(.headline, design: .serif, weight: .bold))
                            .frame(maxWidth: 420, minHeight: 52)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(FrontierPalette.ink)
                    .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: 12))
                }
                .foregroundStyle(FrontierPalette.paper)
                .padding(.horizontal, 22)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom, 24) + 18)
                .frame(maxWidth: .infinity)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }
}


struct ForestClearingArtwork: View {
    var ranchProgress: RanchProgress = .initial

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(ranchProgress.sceneArtworkName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()

                if ranchProgress.stage(for: .well) == .complete {
                    Image("RanchWellOverlay")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geometry.size.width * 0.19)
                        .position(x: geometry.size.width * 0.52, y: geometry.size.height * 0.57)
                        .transition(.opacity)
                }


            }
            .id(ranchProgress.sceneArtworkName)
        }
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("La radura del bosco, con il ranch allo stato: \(sceneDescription).")
    }

    private var sceneDescription: String {
        let buildings = ranchProgress.plannedStructures
        guard !buildings.isEmpty else { return "terreno libero" }
        return buildings.map { structure in
            let stage = ranchProgress.stage(for: structure)?.title ?? "progetto"
            return "\(structure.title), \(stage.lowercased())"
        }.joined(separator: "; ")
    }
}

struct ForestClearingControls: View {
    let height: CGFloat
    let resume: () -> Void
    var guidesDeparture = false
    var reviewedQuestJournal = false
    var openQuestJournal: () -> Void = {}
    var ranchProgress: RanchProgress = .initial
    var campService: CampWorldInteractionService?
    var onRanchProgressChanged: (RanchProgress) -> Void = { _ in }

    @State private var showsDescription = false
    @State private var selectedProject: RanchStructure?
    @State private var showingHouse = false
    @State private var showingStable = false

    private let plotNames = ["Prato ovest", "Prato est", "Settore sud", "Riva del torrente", "Margine del bosco"]

    var body: some View {
        VStack(spacing: 8) {
            if guidesDeparture {
                Text(reviewedQuestJournal
                     ? "Il diario custodisce le tue missioni. Ora tocca «Riprendi il viaggio» qui sotto per lasciare la radura."
                     : "L’atto di tuo padre è il primo passo verso il ranch. Apri il diario delle quest per scoprire il prossimo obiettivo.")
                    .font(.system(.subheadline, design: .serif, weight: .medium))
                    .foregroundStyle(IllustratedScenePalette.darkInk)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(IllustratedScenePalette.parchmentLight, in: RoundedRectangle(cornerRadius: 10))
            }
            IllustratedSceneCommandBoard(
                title: guidesDeparture ? "Prima di partire" : "Cantiere del ranch",
                commands: availableCommands
            )

            if let selectedProject {
                projectPanel(selectedProject)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if showsDescription, let note = PlaceNote.all["Radura del bosco"] {
                ScrollView {
                    Text(note.arrival)
                        .font(.system(.body, design: .serif))
                        .foregroundStyle(IllustratedScenePalette.darkInk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(maxHeight: min(160, height))
                .background(IllustratedScenePalette.parchment, in: RoundedRectangle(cornerRadius: 10))
            }

            IllustratedSceneDock(
                title: "La radura del bosco",
                symbol: "trees.fill",
                isSelected: false,
                isExpanded: showsDescription
            ) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedProject = nil
                    showsDescription.toggle()
                }
            }
        }
        .fullScreenCover(isPresented: $showingHouse) {
            RanchHouseInteriorView {
                showingHouse = false
            }
        }
        .fullScreenCover(isPresented: $showingStable) {
            RanchStableInteriorView {
                showingStable = false
            }
        }
    }

    private var availableCommands: [IllustratedSceneCommand] {
        if guidesDeparture && !reviewedQuestJournal {
            return [IllustratedSceneCommand(
                id: "forest_clearing_journal", title: "Apri il diario delle quest",
                symbol: "book.closed.fill", isSelected: false, action: openQuestJournal
            )]
        }
        var commands = RanchStructure.allCases
            .filter { ranchProgress.stage(for: $0) != .complete }
            .map { structure in
                IllustratedSceneCommand(
                    id: "ranch_\(structure.id)",
                    title: structure.title,
                    symbol: structure.symbol,
                    isSelected: selectedProject == structure
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedProject = selectedProject == structure ? nil : structure
                        showsDescription = false
                    }
                }
            }

        if ranchProgress.stage(for: .homestead) == .complete {
            commands.append(
                IllustratedSceneCommand(
                    id: "ranch_house_enter",
                    title: "Casa",
                    symbol: "house.fill",
                    isSelected: false
                ) {
                    showingHouse = true
                }
            )
        }

        if ranchProgress.stage(for: .stable) == .complete {
            commands.append(
                IllustratedSceneCommand(
                    id: "ranch_stable_enter",
                    title: "Stalla",
                    symbol: "horse.fill",
                    isSelected: false
                ) {
                    showingStable = true
                }
            )
        }

        if guidesDeparture { commands.removeAll() }
        commands.append(
            IllustratedSceneCommand(
                id: "forest_clearing_resume",
                title: "Riprendi il viaggio",
                symbol: "figure.walk",
                isSelected: false,
                action: resume
            )
        )
        return commands
    }

    private func projectPanel(_ structure: RanchStructure) -> some View {
        let progress = ranchProgress.structures[structure]
        let plotName = progress.map { plotNames[$0.plotIndex % plotNames.count] }

        return VStack(alignment: .leading, spacing: 9) {
            Label(structure.title.uppercased(), systemImage: structure.symbol)
                .font(.system(.caption, design: .serif, weight: .bold))
                .tracking(1)
                .foregroundStyle(IllustratedScenePalette.darkInk)

            Text(structure.description)
                .font(.system(.subheadline, design: .serif))
                .foregroundStyle(IllustratedScenePalette.darkInk)
                .fixedSize(horizontal: false, vertical: true)

            materialRequirementsView(for: structure)

            if let progress, let plotName {
                HStack {
                    Label(progress.stage.title, systemImage: progress.stage == .complete ? "checkmark.seal.fill" : "hammer.fill")
                    Spacer()
                    Text(plotName)
                }
                .font(.system(.caption, design: .serif, weight: .semibold))
                .foregroundStyle(IllustratedScenePalette.darkInk)

                if let nextStage = progress.stage.next {
                    Button {
                        if nextStage == .materialsDelivered {
                            guard let campService,
                                (try? campService.deliverRanchMaterials(RanchProgress.materialRequirements(for: structure))) == true
                            else { return }
                        }
                        var updated = ranchProgress
                        updated.advance(structure)
                        onRanchProgressChanged(updated)
                        if nextStage == .complete {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                self.selectedProject = nil
                            }
                        }
                    } label: {
                        Label("Registra avanzamento: \(nextStage.title)", systemImage: "arrow.forward.circle.fill")
                            .font(.system(.subheadline, design: .serif, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(IllustratedScenePalette.parchment)
                            .background(IllustratedScenePalette.darkInk, in: RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .disabled(nextStage == .materialsDelivered && !hasRequiredMaterials(for: structure))
                    .opacity(nextStage == .materialsDelivered && !hasRequiredMaterials(for: structure) ? 0.48 : 1)
                } else {
                    Label("Struttura completata", systemImage: "checkmark.seal.fill")
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .foregroundStyle(IllustratedScenePalette.darkInk)
                }
            } else {
                Text("Scegli una porzione della radura per fissare il progetto.")
                    .font(.system(.caption, design: .serif))
                    .foregroundStyle(IllustratedScenePalette.darkInk.opacity(0.78))

                Button {
                    var updated = ranchProgress
                    updated.plan(structure, plotIndex: structure.defaultPlotIndex)
                    onRanchProgressChanged(updated)
                } label: {
                    Label("Pianifica nell’area libera", systemImage: "mappin.and.ellipse")
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .foregroundStyle(IllustratedScenePalette.parchment)
                        .background(IllustratedScenePalette.darkInk, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(IllustratedScenePalette.parchment, in: RoundedRectangle(cornerRadius: 10))
    }

    private func hasRequiredMaterials(for structure: RanchStructure) -> Bool {
        let counts = campService?.ranchMaterialCounts() ?? [:]
        return RanchProgress.materialRequirements(for: structure).allSatisfy {
            counts[$0.material, default: 0] >= $0.amount
        }
    }

    private func materialRequirementsView(for structure: RanchStructure) -> some View {
        let counts = campService?.ranchMaterialCounts() ?? [:]
        let requirements = RanchProgress.materialRequirements(for: structure)

        return VStack(alignment: .leading, spacing: 4) {
            Text("MATERIALI NECESSARI")
                .font(.system(.caption2, design: .serif, weight: .bold))
                .tracking(0.7)
                .foregroundStyle(IllustratedScenePalette.darkInk)

            ForEach(requirements) { requirement in
                let available = counts[requirement.material, default: 0]
                HStack {
                    Text("\(requirement.title) · \(requirement.amount)")
                    Spacer()
                    Text("Hai \(available)")
                        .fontWeight(.semibold)
                        .foregroundStyle(available >= requirement.amount
                            ? IllustratedScenePalette.darkInk
                            : Color.red)
                }
                .font(.system(.caption, design: .serif))
                .foregroundStyle(IllustratedScenePalette.darkInk.opacity(0.82))
            }

            if ranchProgress.stage(for: structure) == nil || ranchProgress.stage(for: structure) == .planned {
                if !hasRequiredMaterials(for: structure) {
                    Text("Raccogli i materiali richiesti prima di avviare i lavori.")
                        .font(.system(.caption2, design: .serif, weight: .semibold))
                        .foregroundStyle(Color.red)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(IllustratedScenePalette.parchment.opacity(0.65), in: RoundedRectangle(cornerRadius: 7))
    }
}

private enum RanchHouseRoom: String, CaseIterable, Identifiable {
    case exterior
    case living
    case kitchen
    case bedroom
    case study

    var id: String { rawValue }

    var title: String {
        switch self {
        case .exterior: "Casa del ranch"
        case .living: "Soggiorno"
        case .kitchen: "Cucina"
        case .bedroom: "Camera"
        case .study: "Studio"
        }
    }

    var artwork: String {
        switch self {
        case .exterior: "RanchHouseExterior"
        case .living: "RanchRoomLiving"
        case .kitchen: "RanchRoomKitchen"
        case .bedroom: "RanchRoomBedroom"
        case .study: "RanchRoomStudy"
        }
    }

    var description: String {
        switch self {
        case .exterior: "La casa è finalmente pronta. Ogni stanza può diventare parte della vita al ranch."
        case .living: "Il fuoco tiene caldo il soggiorno, il primo spazio da condividere dopo una giornata di lavoro."
        case .kitchen: "Un tavolo robusto, una stufa e tutto il necessario per preparare i pasti."
        case .bedroom: "Un luogo tranquillo dove riposare e recuperare le forze."
        case .study: "Mappe, appunti e un piccolo scrittoio per organizzare il futuro del ranch."
        }
    }

    var symbol: String {
        switch self {
        case .exterior: "house.fill"
        case .living: "sofa.fill"
        case .kitchen: "fork.knife"
        case .bedroom: "bed.double.fill"
        case .study: "pencil.and.outline"
        }
    }
}

private struct RanchHouseInteriorView: View {
    let close: () -> Void
    @State private var selectedRoom: RanchHouseRoom = .exterior

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(selectedRoom.artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.black.opacity(0.55), .clear, .black.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    HStack {
                        Button {
                            if selectedRoom == .exterior {
                                close()
                            } else {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedRoom = .exterior
                                }
                            }
                        } label: {
                            Label(selectedRoom == .exterior ? "Radura" : "Casa", systemImage: "chevron.left")
                                .font(.system(.subheadline, design: .serif, weight: .bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(.black.opacity(0.48), in: Capsule())
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button(action: close) {
                            Image(systemName: "xmark")
                                .font(.headline.bold())
                                .frame(width: 42, height: 42)
                                .background(.black.opacity(0.48), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Esci dalla casa")
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 10) {
                        Text(selectedRoom.title.uppercased())
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(FrontierPalette.gold)
                        Text(selectedRoom.description)
                            .font(.system(.body, design: .serif, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)

                        if selectedRoom == .exterior {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(RanchHouseRoom.allCases.filter { $0 != .exterior }) { room in
                                    roomButton(room)
                                }
                            }
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(RanchHouseRoom.allCases.filter { $0 != .exterior }) { room in
                                        roomButton(room)
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(FrontierPalette.paper)
                    .background(.black.opacity(0.66), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 18)
                .padding(.top, max(geometry.safeAreaInsets.top, 16) + 10)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom, 16) + 12)
            }
            .foregroundStyle(FrontierPalette.paper)
            .background(FrontierPalette.ink)
            .preferredColorScheme(.dark)
        }
    }

    private func roomButton(_ room: RanchHouseRoom) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                selectedRoom = room
            }
        } label: {
            Label(room.title, systemImage: room.symbol)
                .font(.system(.subheadline, design: .serif, weight: .bold))
                .frame(maxWidth: .infinity, minHeight: 42)
                .padding(.horizontal, 8)
                .background(FrontierPalette.gold.opacity(0.9), in: RoundedRectangle(cornerRadius: 9))
                .foregroundStyle(FrontierPalette.ink)
        }
        .buttonStyle(.plain)
    }
}

private enum RanchStableRoom: String, CaseIterable, Identifiable {
    case stalls
    case tack
    case hayloft

    var id: String { rawValue }

    var title: String {
        switch self {
        case .stalls: "Corsia e box"
        case .tack: "Selleria"
        case .hayloft: "Fienile"
        }
    }

    var artwork: String {
        switch self {
        case .stalls: "RanchStableInterior"
        case .tack: "RanchStableTackRoom"
        case .hayloft: "RanchStableHayloft"
        }
    }

    var description: String {
        switch self {
        case .stalls: "Tre box pronti, tutti vuoti. Nessun cavallo è ancora ospitato nella stalla."
        case .tack: "La selleria è ancora vuota: gli spazi e i ganci sono pronti per l’attrezzatura che arriverà con la gestione del ranch."
        case .hayloft: "Il fienile è vuoto: il soppalco potrà essere riempito quando inizierà la gestione del ranch."
        }
    }

    var symbol: String {
        switch self {
        case .stalls: "door.left.hand.open"
        case .tack: "saddleside"
        case .hayloft: "square.stack.3d.up.fill"
        }
    }
}

private struct RanchStableInteriorView: View {
    let close: () -> Void
    @State private var selectedRoom: RanchStableRoom = .stalls

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Image(selectedRoom.artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
                    .ignoresSafeArea()

                LinearGradient(
                    colors: [.black.opacity(0.55), .clear, .black.opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 16) {
                    HStack {
                        Button {
                            if selectedRoom == .stalls {
                                close()
                            } else {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    selectedRoom = .stalls
                                }
                            }
                        } label: {
                            Label(selectedRoom == .stalls ? "Radura" : "Stalla", systemImage: "chevron.left")
                                .font(.system(.subheadline, design: .serif, weight: .bold))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(.black.opacity(0.48), in: Capsule())
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button(action: close) {
                            Image(systemName: "xmark")
                                .font(.headline.bold())
                                .frame(width: 42, height: 42)
                                .background(.black.opacity(0.48), in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Esci dalla stalla")
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 10) {
                        Text(selectedRoom.title.uppercased())
                            .font(.system(.caption, design: .serif, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(FrontierPalette.gold)

                        Text(selectedRoom.description)
                            .font(.system(.body, design: .serif, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)

                        Label(
                            "Cavalli ospitati: 0 / \(RanchStableRules.maximumHorseCapacity)",
                            systemImage: "horse.fill"
                        )
                        .font(.system(.subheadline, design: .serif, weight: .bold))
                        .foregroundStyle(FrontierPalette.gold)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(RanchStableRoom.allCases) { room in
                                Button {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        selectedRoom = room
                                    }
                                } label: {
                                    Label(room.title, systemImage: room.symbol)
                                        .font(.system(.subheadline, design: .serif, weight: .bold))
                                        .frame(maxWidth: .infinity, minHeight: 42)
                                        .padding(.horizontal, 8)
                                        .background(FrontierPalette.gold.opacity(0.9), in: RoundedRectangle(cornerRadius: 9))
                                        .foregroundStyle(FrontierPalette.ink)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(FrontierPalette.paper)
                    .background(.black.opacity(0.66), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 18)
                .padding(.top, max(geometry.safeAreaInsets.top, 16) + 10)
                .padding(.bottom, max(geometry.safeAreaInsets.bottom, 16) + 12)
            }
            .foregroundStyle(FrontierPalette.paper)
            .background(FrontierPalette.ink)
            .preferredColorScheme(.dark)
        }
    }
}

#Preview("Radura del bosco") {
    IllustratedSceneLayout(
        backdropArtwork: "ForestClearingScene",
        header: { IllustratedSceneHeader() },
        characterBar: {
            IllustratedCharacterBar(
                name: "James Reed", condition: "In salute", location: "Radura del bosco",
                hydration: 90, energy: 82, fatigue: 18, showStatus: {},
                portrait: { Image(systemName: "person.fill") },
                clock: { Text("16:30") }
            )
        },
        artwork: { ForestClearingArtwork() },
        controls: { height in ForestClearingControls(height: height, resume: {}) }
    )
}
