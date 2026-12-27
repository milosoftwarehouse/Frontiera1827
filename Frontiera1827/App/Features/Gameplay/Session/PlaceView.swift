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

struct PlaceView: View {
    let name: String
    let position: CGPoint
    let status: TrailStatus
    let leave: () -> Void
    let enter: () -> Void
    @State private var inspecting = false
    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)

    var body: some View {
        ScrollView {
            VStack(spacing: GameLayout.gap) {
                Text("CONTEA DI RED STONE").font(.caption.bold()).tracking(3)
                Text(name).font(.largeTitle.bold()).multilineTextAlignment(.center)
                Text(status.time + " · " + status.weather).font(.footnote)
                TravelPainting(art: .place(name, closeUp: inspecting), ratio: 1.22)
                    .overlay(status.night ? Color.indigo.opacity(0.35) : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(paper))
                    .inspectPainting(.place(name, closeUp: inspecting),
                                     caption: (inspecting ? PlaceNote.all[name]?.detail : PlaceNote.all[name]?.arrival) ?? name)
                if let note = PlaceNote.all[name] {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("IL LUOGO", systemImage: "mappin.and.ellipse")
                            .font(.caption.bold()).tracking(1.5)
                            .foregroundStyle(FrontierPalette.rust)
                        Text(note.arrival)
                            .font(.system(.body, design: .serif, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                        if inspecting {
                            Text(note.detail)
                                .font(.system(.subheadline, design: .serif))
                                .italic().fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 2)
                        }
                        Button {
                            withAnimation(.easeInOut(duration: 0.25)) { inspecting.toggle() }
                        } label: {
                            Label(inspecting ? "Allarga lo sguardo" : "Osserva da vicino",
                                  systemImage: inspecting ? "arrow.down.right.and.arrow.up.left" : "scope")
                                .font(.system(.subheadline, design: .serif, weight: .bold))
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(FrontierPalette.ink)
                        .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: GameLayout.corner))
                    }
                    .padding(GameLayout.inset)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(FrontierPalette.ink)
                    .background(FrontierPalette.paper, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))
                    .overlay(RoundedRectangle(cornerRadius: GameLayout.corner + 2)
                        .strokeBorder(FrontierPalette.gold.opacity(0.65), lineWidth: 1))
                }
                VStack(alignment: .leading, spacing: 8) {
                    Label("SULLA MAPPA", systemImage: "map")
                        .font(.caption.bold()).tracking(1.5).foregroundStyle(FrontierPalette.gold)
                    GeometryReader { proxy in
                    let width = proxy.size.width * (inspecting ? 8 : 4)
                    let height = width * 932 / 1320
                    let x = min(0, max(proxy.size.width - width, proxy.size.width / 2 - position.x * width))
                    let y = min(0, max(proxy.size.height - height, proxy.size.height / 2 - position.y * height))
                    Image("CountyMapGenerated").resizable().frame(width: width, height: height)
                        .offset(x: x, y: y)
                        .accessibilityHidden(true)
                }
                .aspectRatio(3.2, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(paper))
                    .allowsHitTesting(false)
                }
                .padding(GameLayout.inset)
                .background(FrontierPalette.pineLight.opacity(0.8), in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))
                Button(action: enter) {
                    Label("Entra nel luogo", systemImage: "arrow.right.circle.fill")
                        .font(.system(.headline, design: .serif, weight: .bold))
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(FrontierPalette.ink)
                .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))

                Button(action: leave) {
                    Text("Torna al viaggio")
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background(paper.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(paper).allowsHitTesting(false))
            }
            .font(.system(.body, design: .serif))
            .lineSpacing(5).foregroundStyle(paper)
            .padding(GameLayout.margin).frame(maxWidth: 580).frame(maxWidth: .infinity)
        }
        .background(LinearGradient(colors: [Color(red: 0.22, green: 0.13, blue: 0.07), .black],
                                   startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }
}

struct IllustratedPlaceSceneView: View {
    let name: String
    let leave: () -> Void
    let returnToPlace: () -> Void
    let visit: () -> Void

    @State private var selectedFocus = 0
    @State private var remembered = false
    @State private var visitNotice: String?
    private var note: PlaceNote? { PlaceNote.all[name] }
    private var focusTitle: String { ["Panorama", "Dettaglio", "Ricordo"][selectedFocus] }
    private var focusText: String {
        switch selectedFocus {
        case 0: note?.arrival ?? name
        case 1: note?.detail ?? "Un particolare della scena attira la tua attenzione."
        default: remembered
            ? "Hai fissato nel taccuino il dettaglio di \(name). Puoi tornare a osservarlo finché resti qui."
            : "Raccogli in un pensiero il particolare che rende \(name) diverso da ogni altra tappa."
        }
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: GameLayout.inset) {
                    VStack(spacing: 5) {
                        Text("CONTEA DI RED STONE")
                            .font(.caption.bold()).tracking(2.5)
                            .foregroundStyle(FrontierPalette.gold)
                        Text(name)
                            .font(.system(.largeTitle, design: .serif, weight: .bold))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)

                    HStack(spacing: 8) {
                        ForEach(Array(["Panorama", "Dettaglio", "Ricordo"].enumerated()), id: \.offset) { index, title in
                            Button { withAnimation(.easeInOut(duration: 0.22)) { selectedFocus = index } } label: {
                                Label(title, systemImage: ["mountain.2.fill", "scope", "sparkles"][index])
                                    .font(.system(.subheadline, design: .serif, weight: .semibold))
                                    .frame(maxWidth: .infinity, minHeight: 46)
                                    .foregroundStyle(selectedFocus == index ? FrontierPalette.ink : FrontierPalette.paper)
                                    .background(selectedFocus == index ? FrontierPalette.gold : FrontierPalette.pineLight,
                                                in: RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(selectedFocus == index ? .isSelected : [])
                        }
                    }

                    TravelPainting(art: .place(name, closeUp: selectedFocus != 0), ratio: 1.12)
                        .id(selectedFocus)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22)
                                .strokeBorder(FrontierPalette.gold.opacity(0.7), lineWidth: 1)
                                .allowsHitTesting(false)
                        }
                        .shadow(color: .black.opacity(0.38), radius: 18, y: 8)
                        .accessibilityLabel("Scena illustrata di \(name)")

                    VStack(alignment: .leading, spacing: 10) {
                        Label(focusTitle.uppercased(), systemImage: ["mountain.2.fill", "scope", "sparkles"][selectedFocus])
                            .font(.caption.bold()).tracking(1.2)
                            .foregroundStyle(FrontierPalette.rust)
                        Text(focusText)
                            .font(.system(.body, design: .serif, weight: .medium))
                            .fixedSize(horizontal: false, vertical: true)
                        if selectedFocus == 1 {
                            Label("Un indizio visivo proprio di questa tappa.", systemImage: "checkmark.seal")
                                .font(.footnote.weight(.semibold)).foregroundStyle(FrontierPalette.pine)
                        }
                        if selectedFocus == 2 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { remembered = true }
                            } label: {
                                Label(remembered ? "Impressione segnata" : "Segna impressione",
                                      systemImage: remembered ? "checkmark.circle.fill" : "book.closed")
                                    .font(.system(.subheadline, design: .serif, weight: .bold))
                                    .frame(maxWidth: .infinity, minHeight: 46)
                                    .foregroundStyle(FrontierPalette.ink)
                                    .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: 9))
                            }
                            .buttonStyle(.plain).disabled(remembered)
                        }
                    }
                    .padding(GameLayout.inset)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(FrontierPalette.ink)
                    .background(FrontierPalette.paper, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))

                    Button {
                        if name == WidowLakeState.location || PlaceNote.all[name] != nil {
                            visit()
                        } else {
                            visitNotice = "Al momento non è presente una zona illustrata per questa meta. Frontiera continua ogni giorno il suo percorso di sviluppo."
                        }
                    } label: {
                        Label("Visita \(name)", systemImage: "figure.walk")
                            .font(.system(.headline, design: .serif, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 54)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(FrontierPalette.ink)
                    .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))

                    Button(action: returnToPlace) {
                        Label("Torna alla località", systemImage: "arrow.uturn.backward")
                            .font(.system(.headline, design: .serif, weight: .bold))
                            .frame(maxWidth: .infinity, minHeight: 54)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(FrontierPalette.ink)
                    .background(FrontierPalette.gold, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))

                    Button(action: leave) {
                        Text("Torna al viaggio")
                            .font(.system(.subheadline, design: .serif, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 48)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(FrontierPalette.paper)
                    .background(FrontierPalette.pineLight, in: RoundedRectangle(cornerRadius: GameLayout.corner + 2))
                    .overlay(RoundedRectangle(cornerRadius: GameLayout.corner + 2)
                        .strokeBorder(FrontierPalette.gold.opacity(0.5), lineWidth: 1))
                }
                .padding(GameLayout.inset)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity, minHeight: geometry.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
                .overlay(alignment: .bottom) {
                    if let visitNotice {
                        Text(visitNotice)
                            .font(.system(.callout, design: .serif, weight: .semibold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(FrontierPalette.paper)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 13)
                            .background(FrontierPalette.pine.opacity(0.97), in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(FrontierPalette.gold.opacity(0.8)))
                            .shadow(color: .black.opacity(0.35), radius: 12, y: 5)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 24)
                            .allowsHitTesting(false)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
        }
        .task(id: visitNotice) {
            guard let notice = visitNotice else { return }
            do { try await Task.sleep(for: .seconds(4)) } catch { return }
            if visitNotice == notice { visitNotice = nil }
        }
        .fontDesign(.serif)
        .background(
            LinearGradient(colors: [FrontierPalette.pine, FrontierPalette.ink],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        )
        .preferredColorScheme(.dark)
    }
}

struct VisitedPlaceSceneView: View {
    let name: String
    let returnToPlace: () -> Void

    var body: some View {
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
                    Button(action: returnToPlace) {
                        Label("Torna alla località", systemImage: "arrow.uturn.backward")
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
        .background(FrontierPalette.ink.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}

#Preview("Scena illustrata della località") {
    IllustratedPlaceSceneView(name: "Silver Falls", leave: {}, returnToPlace: {}, visit: {})
}
