import SwiftUI

private let groomingGold = Color(red: 0.94, green: 0.73, blue: 0.41)
private let groomingPaper = Color(red: 0.96, green: 0.87, blue: 0.69)

struct HorseGroomingView: View {
    let portrait: String
    let close: () -> Void
    let complete: () throws -> (before: Double, after: Double)

    @Environment(GameSettings.self) private var settings
    @State private var sounds = HuntingSounds()
    @State private var loading = true
    @State private var strokes = 0
    @State private var misses = 0
    @State private var feedback = "Segui la traccia dalla freccia al bersaglio."
    @State private var result: (before: Double, after: Double)?
    @State private var problem: String?

    private var zone: Int { min(strokes / 3, 2) }

    var body: some View {
        GeometryReader { proxy in
            let side = min(490, proxy.size.width - 32, max(240, proxy.size.height - 325))
            ScrollView {
                VStack(spacing: 14) {
                    if loading || result != nil {
                        GroomingCard(result: result, misses: misses)
                            .frame(maxWidth: min(335, max(180, (proxy.size.height - 250) * 0.75)))
                    } else {
                        HStack(spacing: 12) {
                            Image(portrait).resizable().scaledToFill()
                                .frame(width: 48, height: 48).clipShape(Circle())
                                .overlay(Circle().stroke(groomingGold, lineWidth: 2))
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("FRONTIERA   ·   1827").font(.caption2.bold()).tracking(2)
                                    .foregroundStyle(groomingGold)
                                Text(["La spalla", "Il fianco", "La groppa"][zone])
                                    .font(.system(.title2, design: .serif).bold())
                            }
                            Spacer()
                        }
                        Text("FASE \(zone + 1) DI 3   ·   PASSATA \(strokes % 3 + 1) DI 3")
                            .font(.caption.monospaced().bold()).foregroundStyle(groomingGold)
                        GroomingTrail(stroke: min(strokes, 8), attempt: record)
                            .frame(width: side, height: side)
                            .id(strokes)
                        HStack {
                            Text("Passate").bold()
                            ProgressView(value: Double(strokes), total: 9).tint(groomingGold)
                            Text("\(strokes) / 9").monospacedDigit()
                        }
                        Text(feedback).font(.callout.bold()).foregroundStyle(groomingGold)
                        Text(["Spazzola dall’alto verso la zampa anteriore.",
                              "Segui il verso del pelo lungo il fianco.",
                              "Accompagna la curva della groppa verso il basso."][zone])
                    }
                    if !loading {
                        Button(action: close) {
                            Label("Rientra al campo", systemImage: "tent.fill")
                                .padding(.horizontal, 18).frame(minHeight: 44)
                                .background(.black.opacity(0.55), in: Capsule())
                        }
                    }
                }
                .frame(maxWidth: 520).padding(16)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .id(result != nil)
        }
        .background {
            Color.black.overlay {
                Image("HorseGroomingScene").resizable().scaledToFill().opacity(0.24)
                    .accessibilityHidden(true)
            }.clipped().ignoresSafeArea()
        }
        .font(.system(.subheadline, design: .serif))
        .foregroundStyle(groomingPaper)
        .multilineTextAlignment(.center)
        .buttonStyle(.plain)
        .interactiveDismissDisabled()
        .task {
            guard loading else { return }
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            loading = false
        }
        .alert("Operazione non riuscita", isPresented: Binding(
            get: { problem != nil }, set: { if !$0 { problem = nil } }
        )) {
            Button("Rientra al campo", action: close)
        } message: { Text(problem ?? "") }
    }

    private func record(_ success: Bool) {
        guard strokes < 9 else { return }
        guard success else {
            misses += 1
            feedback = "Riparti dalla freccia e solleva il dito sul bersaglio."
            HapticManager.shared.buttonTap(settings: settings)
            return
        }
        sounds.play(.rustle, settings: settings)
        strokes += 1
        if settings.vibrationEnabled {
            UIImpactFeedbackGenerator(style: strokes.isMultiple(of: 3) ? .medium : .soft).impactOccurred()
        }
        switch strokes {
        case 3: feedback = "Spalla pulita. Ora passa al fianco."
        case 6: feedback = "Fianco pulito. Manca solo la groppa."
        case 9:
            do { result = try complete() }
            catch { problem = error.localizedDescription }
        default: feedback = "Bene, segui la nuova traccia."
        }
    }
}

private struct GroomingCard: View {
    let result: (before: Double, after: Double)?
    let misses: Int
    private let ink = Color(red: 0.19, green: 0.10, blue: 0.05)

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { proxy in
                Image("HorseGroomingJourney").resizable()
                    .frame(width: proxy.size.width * 2, height: proxy.size.height)
                    .offset(x: result == nil ? 0 : -proxy.size.width)
            }
            .aspectRatio(0.75, contentMode: .fit).clipped().accessibilityHidden(true)
            VStack(spacing: 11) {
                if let result {
                    Text("MANTELLO PULITO").font(.headline).tracking(1)
                    Text("Riponi la striglia. Il cavallo appoggia il muso alla tua mano.")
                    Text("Cura · \(Int(result.before))% → \(Int(result.after))%").bold()
                    Text("Passate riuscite · 9 su \(9 + misses)").font(.caption.bold())
                } else {
                    Text("LA STRIGLIATURA").font(.headline).tracking(1)
                    ProgressView().tint(ink)
                    Text("Prendi la striglia e ti avvicini al cavallo. È ora di togliere la polvere del sentiero…")
                }
            }
            .foregroundStyle(ink).padding(16).frame(maxWidth: .infinity).background(groomingPaper)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(groomingGold, lineWidth: 2))
    }
}

private struct GroomingTrail: View {
    let stroke: Int
    let attempt: (Bool) -> Void
    @GestureState private var cursor: CGPoint?

    // Coordinate relative al dipinto quadrato, dalla spalla alla groppa.
    private static let paths: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
        (0.32, 0.43, 0.30, 0.60), (0.38, 0.45, 0.35, 0.64), (0.44, 0.47, 0.41, 0.65),
        (0.47, 0.48, 0.67, 0.53), (0.46, 0.54, 0.66, 0.60), (0.45, 0.60, 0.63, 0.67),
        (0.72, 0.46, 0.78, 0.62), (0.78, 0.45, 0.85, 0.63), (0.84, 0.46, 0.90, 0.60)
    ]

    var body: some View {
        Image("HorseGroomingScene").resizable().scaledToFit()
            .overlay {
                GeometryReader { proxy in
                    let side = proxy.size.width
                    let (x, y, u, v) = Self.paths[stroke]
                    let start = CGPoint(x: x * side, y: y * side)
                    let end = CGPoint(x: u * side, y: v * side)
                    let angle = atan2(v - y, u - x)
                    let track = Path { path in
                        path.move(to: start)
                        path.addLine(to: end)
                    }
                    ZStack {
                        track.stroke(.black.opacity(0.6), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        track.stroke(groomingPaper, style: StrokeStyle(lineWidth: 3, dash: [5, 5]))
                        Image(systemName: "scope").font(.title2)
                            .padding(6).background(.black.opacity(0.7), in: Circle()).position(end)
                        Image(systemName: "arrow.right").font(.title3.bold())
                            .rotationEffect(.radians(Double(angle)))
                            .foregroundStyle(.black).frame(width: 40, height: 40)
                            .background(groomingGold, in: Circle()).position(cursor ?? start)
                    }
                    .contentShape(Rectangle())
                    .highPriorityGesture(DragGesture(minimumDistance: 0)
                        .updating($cursor) { drag, position, _ in
                            position = drag.location
                        }
                        .onEnded { drag in
                            let length = hypot(end.x - start.x, end.y - start.y)
                            let tolerance = min(32, length * 0.55)
                            let distance = drag.translation.width * cos(angle) + drag.translation.height * sin(angle)
                            attempt(hypot(drag.startLocation.x - start.x, drag.startLocation.y - start.y) <= tolerance
                                && distance >= length * 0.65
                                && hypot(drag.location.x - end.x, drag.location.y - end.y) <= tolerance)
                        })
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(groomingGold))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Striglia il cavallo, passata \(stroke + 1) di 9")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { attempt(true) }
    }
}
