import SwiftUI

/// La cella identifica la stessa vignetta nella scena e nella pagina salvata.
struct TravelArtwork: Codable, Equatable {
    let sheet: String
    let index: Int
    let columns: Int
    let rows: Int

    init(_ sheet: String, _ index: Int, columns: Int = 4, rows: Int = 4) {
        self.sheet = sheet
        self.index = index
        self.columns = columns
        self.rows = rows
    }

    static func place(_ name: String, closeUp: Bool = false) -> Self {
        if name == "Widow's Lake" {
            // Il dettaglio riguarda il sughero alla riva, non l’interno della casa.
            return Self("WidowShore", 0, columns: 1, rows: 1)
        }
        guard let id = PlaceNote.all[name]?.artIndex else { return moment(14) }
        return Self("TrailPlaces\(id / 16 + (closeUp ? 3 : 0))", id % 16)
    }

    private static func closeUp(_ cell: Int) -> Self {
        Self("TrailCloseUps", cell, columns: 2, rows: 2)
    }

    static func moment(_ id: Int) -> Self {
        id == 9 ? closeUp(2) : Self("TrailMoments", id)
    }

    static func finding(_ id: Int) -> Self {
        if id >= 60 { return event(id) }
        let artworkID = id
        return switch artworkID {
        case 11: closeUp(0)
        case 23: closeUp(1)
        case 30: closeUp(3)
        default: Self("TrailFindings\(artworkID / 12)", artworkID % 12, columns: 3)
        }
    }

    static func event(_ id: Int) -> Self {
        let artworkID = TrailGeneratedStoryCatalog.artworkID(for: id) ?? id % 60
        if artworkID >= 48 { return Self("TrailEvent8", artworkID - 48, columns: 3) }
        return Self("TrailEvent\(artworkID / 6)", artworkID % 6, columns: 2, rows: 3)
    }

    static func passage(_ landscape: TrailLandscape, _ line: Int) -> Self {
        Self("TrailPassages\(landscape.rawValue)", line)
    }
}

struct TravelPainting: View {
    let art: TravelArtwork
    var ratio: CGFloat = 1

    var body: some View {
        Color.clear.aspectRatio(ratio, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size
                    let aspect: CGFloat = art.sheet == "WidowHouse" || art.sheet == "WidowShore" || art.sheet == "WidowShoreLit" || art.sheet == "WidowHouseLit" ? 1.5 : 1
                    let side = max(size.width, size.height / aspect) * 1.055
                    let x = CGFloat(art.index % art.columns)
                    let y = CGFloat(art.index / art.columns)
                    Image(art.sheet)
                        .resizable()
                        .frame(width: side * CGFloat(art.columns), height: side * aspect * CGFloat(art.rows))
                        .offset(x: (size.width - side) / 2 - x * side,
                                y: (size.height - side * aspect) / 2 - y * side * aspect)
                }
            }
            .clipped()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

struct TrailNote {
    let text: String
    let artwork: TravelArtwork
}

extension Journey {
    func illustration(at index: Int, text: String) -> TravelArtwork? {
        // Gli eventi hanno un abbinamento canonico: ricalcolarlo corregge anche i diari salvati con la vecchia tabella.
        if let event = eventID(at: index) { return .event(event) }
        if let saved = illustrations?[index] { return saved }
        // I vecchi diari non memorizzavano l’immagine. Mostra solo abbinamenti certi.
        for region in 0..<6 {
            guard let terrain = TrailLandscape(rawValue: region) else { continue }
            if let line = terrain.passages.firstIndex(where: { text.contains($0) }) {
                return .passage(terrain, line)
            }
        }
        return nil
    }
}

private struct PaintingInspector: ViewModifier {
    let art: TravelArtwork
    let caption: String
    let onInspect: (Bool) -> Void
    @State private var expanded = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topTrailing) {
                Button {
                    onInspect(true)
                    expanded = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.subheadline.bold())
                        .foregroundStyle(.white)
                        .frame(width: 34, height: 34)
                        .background(.black.opacity(0.65), in: Circle())
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Ingrandisci illustrazione")
            }
            .fullScreenCover(isPresented: $expanded, onDismiss: { onInspect(false) }) {
                NavigationStack {
                    ScrollView {
                        TravelPainting(art: art)
                        Text(caption)
                            .font(.system(.body, design: .serif))
                            .lineSpacing(6)
                            .foregroundStyle(Color(red: 0.96, green: 0.87, blue: 0.69))
                            .padding(22)
                    }
                    .background(.black)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Chiudi") { expanded = false }
                        }
                    }
                }
                .preferredColorScheme(.dark)
            }
    }
}

extension View {
    func inspectPainting(_ art: TravelArtwork, caption: String,
                         onInspect: @escaping (Bool) -> Void = { _ in }) -> some View {
        modifier(PaintingInspector(art: art, caption: caption, onInspect: onInspect))
    }
}
