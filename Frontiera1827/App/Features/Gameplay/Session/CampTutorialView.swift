import SwiftUI

// Gli identificatori restano stabili nei salvataggi anche quando cambia l’ordine didattico.
enum TutorialStep: Int, CaseIterable {
    case wood = 0, axe = 1, split = 2, fire = 4
    case rifle = 6, practice = 28, hunt = 7
    case water = 9, cook = 10, decant = 29
    case cargo = 12, groom = 30, deposit = 14, recover = 31, stowAxe = 15
    case tent = 17, chest = 18, inventory = 19, exit = 20
    case thoughts = 21, status = 22, sheet = 23, rest = 24, wake = 25
    case pack = 26, map = 27, route = 35, mission = 36

    static func restore(_ id: Int) -> TutorialStep? {
        // Le vecchie schermate di sola apertura ora fanno parte della prova successiva.
        switch id {
        case 3: .fire
        case 5: .rifle
        case 8: .water
        case 11: .cargo
        case 13: .deposit
        case 16: .tent
        case 32, 33, 34: .inventory
        default: TutorialStep(rawValue: id)
        }
    }

    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }
    static var count: Int { allCases.count }

    var chapter: TutorialChapter {
        switch self {
        case .wood, .axe, .split, .fire: .fire
        case .rifle, .practice, .hunt: .hunt
        case .water, .cook, .decant: .meal
        case .cargo, .groom, .deposit, .recover, .stowAxe: .supplies
        case .tent, .chest, .inventory, .exit: .shelter
        case .thoughts, .status, .sheet, .rest, .wake: .health
        case .pack, .map, .route, .mission: .journey
        }
    }

    var requiresTravelScene: Bool {
        self == .map || self == .route || self == .mission
    }

    var insideTent: Bool {
        switch self {
        case .chest, .inventory, .exit, .wake: true
        default: false
        }
    }

    var chestLesson: Bool { self == .chest }
    var inventoryLesson: Bool { self == .inventory }
}

enum TutorialChapter: Int, CaseIterable, Identifiable {
    case fire, hunt, meal, supplies, shelter, health, journey

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .fire: "Il primo fuoco"
        case .hunt: "Tiro e caccia"
        case .meal: "Acqua e cucina"
        case .supplies: "Cavallo e provviste"
        case .shelter: "Dentro la tenda"
        case .health: "Condizioni e riposo"
        case .journey: "Verso la frontiera"
        }
    }

    var icon: String {
        switch self {
        case .fire: "flame.fill"
        case .hunt: "scope"
        case .meal: "fork.knife"
        case .supplies: "shippingbox.fill"
        case .shelter: "tent.fill"
        case .health: "heart.fill"
        case .journey: "map.fill"
        }
    }
}

struct TutorialLesson {
    let title: String
    let instruction: String
    let tip: String

    init(_ title: String, _ instruction: String, _ tip: String) {
        self.title = title
        self.instruction = instruction
        self.tip = tip
    }
}

private let guideInk = FrontierPalette.ink
private let guideGold = FrontierPalette.gold
private let guidePaper = FrontierPalette.paper

struct CampTutorialView: View {
    let step: TutorialStep
    let lesson: TutorialLesson
    @State private var details = false
    private var chapter: TutorialChapter { step.chapter }

    var body: some View {
        Button { details = true } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Image(systemName: chapter.icon)
                        .font(.title3).foregroundStyle(guideGold)
                        .frame(width: 38, height: 38)
                        .background(guideGold.opacity(0.12), in: Circle())
                        .overlay(Circle().stroke(guideGold.opacity(0.55)))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(chapter.title.uppercased())  ·  \(step.number)/\(TutorialStep.count)")
                            .font(.caption2.bold()).foregroundStyle(guideGold)
                        Text(lesson.title).font(.headline)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "questionmark.circle").font(.title2).foregroundStyle(guideGold)
                }
                Text(lesson.instruction).font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                ProgressView(value: Double(step.number), total: Double(TutorialStep.count)).tint(guideGold)
            }
            .fontDesign(.serif).multilineTextAlignment(.leading)
            .foregroundStyle(guidePaper)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .padding(.horizontal, 15).padding(.vertical, 10)
            .background(LinearGradient(colors: [Color(red: 0.26, green: 0.15, blue: 0.08), guideInk],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(alignment: .bottom) { Rectangle().fill(guideGold).frame(height: 1) }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Apri il consiglio e l’indice della guida")
        .sheet(isPresented: $details) {
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(lesson.title).font(.title2.bold())
                        Text(lesson.instruction)
                        Label(lesson.tip, systemImage: "lightbulb.fill")
                            .padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(guideInk.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        TutorialChapters(current: chapter)
                    }
                    .padding().fontDesign(.serif).foregroundStyle(guideInk)
                }
                .background(guidePaper)
                .navigationTitle("Guida al campo")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button("Chiudi") { details = false } }
            }
            .preferredColorScheme(.light)
        }
    }
}

struct TutorialChapters: View {
    var current: TutorialChapter?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(TutorialChapter.allCases) { chapter in
                HStack(spacing: 12) {
                    Image(systemName: chapter.icon).frame(width: 24)
                    Text(chapter.title).fontWeight(current == chapter ? .bold : .regular)
                    Spacer()
                    if let current, chapter.rawValue <= current.rawValue {
                        Image(systemName: chapter == current ? "arrow.left" : "checkmark.circle.fill")
                            .accessibilityLabel(chapter == current ? "In corso" : "Completato")
                    }
                }
            }
        }
        .font(.system(.subheadline, design: .serif))
        .foregroundStyle(guideInk)
    }
}

#Preview("Guida al campo") {
    CampTutorialView(step: .fire, lesson: TutorialLesson("Prepara il focolare",
        "Apri Legna e raccogli le foglie secche. Servono per far prendere la fiamma.",
        "Raccogli anche un pezzo di legna tagliata."))
}

struct TutorialWelcomeView: View {
    let artwork: String
    let name: String
    let choose: (Bool) -> Void

    var body: some View {
        GeometryReader { area in
            ScrollView {
                VStack(spacing: 0) {
                    Image(artwork)
                        .resizable().scaledToFill()
                        .frame(width: min(440, max(1, area.size.width - 32)), height: min(165, area.size.height * 0.21))
                        .clipped().accessibilityHidden(true)
                        .overlay {
                            LinearGradient(colors: [.clear, guideInk.opacity(0.94)], startPoint: .top, endPoint: .bottom)
                        }
                        .overlay(alignment: .bottomLeading) {
                            Text("FRONTIERA  ·  1827").tracking(3).font(.headline)
                                .foregroundStyle(guidePaper).padding()
                        }
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Il tuo primo campo, \(name)").font(.title2.bold())
                        Text("Scegli di volta in volta il comando indicato nella guida. Ti accompagnerà dal primo fuoco alla prima missione. Tocca la guida in alto per rileggere l’istruzione o consultare l’indice.")
                        Divider()
                        TutorialChapters()
                        Divider()
                        Text("\(TutorialStep.count) passi · I progressi si salvano automaticamente.")
                            .font(.footnote)
                        Button { choose(true) } label: {
                            Label("Inizia il tutorial", systemImage: "arrow.right.circle.fill")
                                .font(.headline).frame(maxWidth: .infinity, minHeight: 50)
                                .background(guideInk, in: RoundedRectangle(cornerRadius: 8))
                                .foregroundStyle(guidePaper)
                        }
                    }
                    .buttonStyle(.plain).padding(20).foregroundStyle(guideInk).background(guidePaper)
                }
                .fontDesign(.serif)
                .frame(width: min(440, max(1, area.size.width - 32)))
                .background(guidePaper)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(guideGold))
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: area.size.height)
            }
        }
        .background(Color.black.opacity(0.75).ignoresSafeArea())
    }
}

#Preview("Il primo campo") {
    TutorialWelcomeView(artwork: "ForestCampSceneFireOut", name: "Elena", choose: { _ in })
}
