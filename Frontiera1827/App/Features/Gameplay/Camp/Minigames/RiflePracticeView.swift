import SwiftUI

struct RiflePracticeView<Portrait: View>: View {
    let portrait: Portrait
    let rounds: Int
    var guided = false
    let fire: () throws -> Int
    let close: () -> Void

    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var loading = true
    @State private var finished = false
    @State private var sounds = HuntingSounds()
    @State private var cursor = CGPoint(x: 0.3, y: 0.6)
    @State private var impacts: [Impact] = []
    @State private var feedback = "Trascina il mirino sul centro rosso e aspetta il momento giusto."
    @State private var steady = false

    private struct Impact: Identifiable {
        let id = UUID()
        let point: CGPoint
        let score: Int
    }

    // Coordinate relative al dipinto quadrato, sempre mostrato per intero.
    private let center = CGPoint(x: 0.498, y: 0.476)
    private let gold = FrontierPalette.gold
    private let paper = Color(red: 0.96, green: 0.87, blue: 0.69)
    private let ink = Color(red: 0.16, green: 0.09, blue: 0.05)
    private var seriesLength: Int { guided ? 1 : rounds }
    private var score: Int { impacts.reduce(0) { $0 + $1.score } }

    var body: some View {
        GeometryReader { proxy in
            let side = max(1, min(470, proxy.size.width - 32, max(220, proxy.size.height - 330)))
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        portrait.accessibilityHidden(true)
                        VStack(alignment: .leading) {
                            Text("FRONTIERA · 1827").font(.caption.bold()).tracking(2).foregroundStyle(gold)
                            Text(finished ? "Fine della serie" : "Addestramento al tiro").font(.title3.bold())
                        }
                    }
                    if loading || finished {
                        VStack(spacing: 0) {
                            Image(loading ? "RiflePracticeIntro" : "RiflePracticeResult")
                                .resizable().scaledToFit()
                            VStack(spacing: 10) {
                                if loading {
                                    ProgressView().tint(ink)
                                    if guided {
                                        Text("Un solo tiro di prova. Trascina il mirino sul centro e premi Spara. Il colpo sarà consumato.")
                                    } else {
                                        Text("Nella radura il vento muove appena le foglie. Hai \(rounds) colpi per la tua serie.")
                                    }
                                } else {
                                    Text("\(score) punti su \(impacts.count * 10)").font(.title2.bold())
                                    Text("Colpi a segno \(impacts.filter { $0.score > 0 }.count) · Colpi usati \(impacts.count) · Rimasti \(rounds - impacts.count)")
                                    Text("Il fumo si disperde fra gli abeti. Riponi il fucile e osservi i segni sul legno.")
                                    Text(feedback).bold()
                                }
                            }
                            .padding().frame(maxWidth: .infinity).foregroundStyle(ink).background(paper)
                        }
                        .frame(width: side)
                    } else {
                        Text("Colpi nel fucile \(rounds - impacts.count) · Punti \(score)").foregroundStyle(gold)
                        ProgressView(value: Double(impacts.count), total: Double(seriesLength)).tint(gold)
                        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: steady || reduceMotion || scenePhase != .active)) { context in
                            let aim = sight(at: context.date)
                            VStack(spacing: 14) {
                                target(side: side, aim: aim)
                                Text(feedback).frame(minHeight: 44)
                                Button {
                                    shoot(at: aim)
                                } label: {
                                    Label("SPARA", systemImage: "scope").bold()
                                        .frame(maxWidth: .infinity, minHeight: 48)
                                }
                                .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(ink)
                            }
                        }
                    }
                    if finished || loading || impacts.isEmpty {
                        Button("Rientra al campo", action: close)
                    } else {
                        Button("Concludi la serie") { finished = true }
                    }
                }
                .padding(16).frame(maxWidth: 520).frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .background(ink.ignoresSafeArea()).foregroundStyle(paper)
        .font(.system(.body, design: .serif)).multilineTextAlignment(.center)
        .interactiveDismissDisabled()
        .task {
            do { try await Task.sleep(for: .seconds(3)) } catch { return }
            loading = false
        }
    }

    private func sight(at date: Date) -> CGPoint {
        guard !steady, !reduceMotion else { return cursor }
        let t = date.timeIntervalSinceReferenceDate
        return CGPoint(x: cursor.x + 0.045 * sin(t * 2.4), y: cursor.y + 0.035 * cos(t * 3.1))
    }

    private func target(side: CGFloat, aim: CGPoint) -> some View {
        ZStack {
            Image("RiflePracticeTarget").resizable().scaledToFit()
            ForEach(impacts) { hit in
                Circle().fill(.black).overlay(Circle().stroke(paper, lineWidth: 1))
                    .frame(width: 8, height: 8)
                    .position(x: hit.point.x * side, y: hit.point.y * side)
            }
            Image(systemName: "scope").font(.system(size: 38)).foregroundStyle(.white)
                .shadow(color: .black, radius: 2)
                .position(x: aim.x * side, y: aim.y * side)
        }
        .frame(width: side, height: side)
        .contentShape(Rectangle())
        .highPriorityGesture(DragGesture(minimumDistance: 0).onChanged { value in
            steady = false
            cursor = CGPoint(x: min(0.95, max(0.05, value.location.x / side)),
                             y: min(0.95, max(0.05, value.location.y / side)))
        })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Bersaglio")
        .accessibilityAction(named: "Centra e stabilizza il mirino") {
            cursor = center
            steady = true
        }
    }

    private func shoot(at aim: CGPoint) {
        guard !finished, scenePhase == .active, impacts.count < seriesLength else { return }
        do {
            let remaining = try fire()
            let dx = aim.x - center.x
            let dy = aim.y - center.y
            let distance = hypot(dx, dy)
            let points = distance <= 0.034 ? 10 : distance <= 0.104 ? 7 : distance <= 0.166 ? 5 : distance <= 0.217 ? 2 : 0
            impacts.append(Impact(point: aim, score: points))
            let correction = abs(dx) > abs(dy) ? (dx > 0 ? "a sinistra" : "a destra") : (dy > 0 ? "più in alto" : "più in basso")
            feedback = points == 10 ? "Centro perfetto! 10 punti." : "\(points) punti. Mira \(correction)."
            sounds.play(.shot, settings: settings)
            if settings.vibrationEnabled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
            finished = remaining == 0 || impacts.count == seriesLength
            steady = false
            cursor = CGPoint(x: CGFloat.random(in: 0.25...0.75), y: 0.24)
        } catch {
            feedback = error.localizedDescription
        }
    }
}

#Preview("Addestramento al tiro") {
    RiflePracticeView(portrait: Image("MaleCharacterBase").resizable().scaledToFit().frame(width: 48, height: 48), rounds: 5, fire: { 4 }, close: {})
        .environment(GameSettings())
}
