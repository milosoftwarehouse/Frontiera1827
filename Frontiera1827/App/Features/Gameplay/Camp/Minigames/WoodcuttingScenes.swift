import SwiftUI

/// Le zone seguono l’illustrazione intera, senza ritagli né coordinate assolute.
struct WoodForagingView: View {
    let found: Set<WoodcuttingGame.Find>
    let hint: Bool
    let collect: (WoodcuttingGame.Find) -> Void

    private func region(_ item: WoodcuttingGame.Find) -> CGRect {
        switch item {
        case .branch: CGRect(x: 0.07, y: 0.03, width: 0.86, height: 0.30)
        case .left: CGRect(x: 0.06, y: 0.36, width: 0.29, height: 0.16)
        case .right: CGRect(x: 0.55, y: 0.47, width: 0.35, height: 0.16)
        case .bottom: CGRect(x: 0.20, y: 0.72, width: 0.54, height: 0.22)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            Image("WoodForaging").resizable().accessibilityHidden(true)
            ForEach(WoodcuttingGame.Find.allCases) { item in
                let area = region(item)
                let picked = found.contains(item)
                Button { collect(item) } label: {
                    ZStack {
                        Color.clear
                        if picked || hint {
                            Image(systemName: picked ? "checkmark.circle.fill" : "circle.dotted")
                                .font(.title).foregroundStyle(.white, .green)
                                .shadow(color: .black, radius: 3)
                        }
                    }
                    .frame(width: max(44, area.width * size.width), height: max(44, area.height * size.height))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(picked)
                .accessibilityLabel(item == .branch ? "Ramo caduto" : "Foglie secche")
                .accessibilityValue(picked ? "Raccolto" : "Da raccogliere")
                .position(x: area.midX * size.width, y: area.midY * size.height)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(.orange.opacity(0.7)))
    }
}

/// Il gesto attraversa il centro del ramo. I due tagli convergono nella stessa tacca.
struct WoodNotchView: View {
    @Binding var game: WoodcuttingGame
    @GestureState private var stroke: DragGesture.Value?

    var body: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            let origin = CGPoint(x: side * (game.fromLeft ? 0.22 : 0.78), y: side * 0.18)
            let end = CGPoint(x: side * (game.fromLeft ? 0.64 : 0.36), y: side * 0.66)
            ZStack {
                Image("Deadfall").resizable()
                Canvas { context, size in
                    if game.hits > 0 {
                        var notch = Path()
                        notch.move(to: CGPoint(x: side * 0.35, y: side * 0.32))
                        notch.addLine(to: CGPoint(x: side * 0.50, y: side * (0.40 + 0.065 * Double(game.hits))))
                        notch.addLine(to: CGPoint(x: side * 0.65, y: side * 0.32))
                        notch.closeSubpath()
                        context.fill(notch, with: .linearGradient(
                            Gradient(colors: [.orange, .brown, .black]), startPoint: .zero, endPoint: end))
                    }
                    var guide = Path()
                    guide.move(to: origin)
                    guide.addLine(to: end)
                    context.stroke(guide, with: .color(.white), style: StrokeStyle(lineWidth: 3, dash: [8, 6]))
                    if let stroke {
                        var path = Path()
                        path.move(to: stroke.startLocation)
                        path.addLine(to: stroke.location)
                        context.stroke(path, with: .color(.yellow), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    }
                }
                Circle().stroke(.white, lineWidth: 2).frame(width: 44, height: 44).position(origin)
                Image(systemName: game.fromLeft ? "arrow.down.right.circle.fill" : "arrow.down.left.circle.fill")
                    .font(.largeTitle).foregroundStyle(.white, .brown).position(end)
            }
            .contentShape(Rectangle())
            .highPriorityGesture(
                DragGesture(minimumDistance: 8)
                    .updating($stroke) { value, state, _ in state = value }
                    .onEnded { value in
                        guard side > 0 else { return }
                        game.trim(from: CGPoint(x: value.startLocation.x / side, y: value.startLocation.y / side),
                                  to: CGPoint(x: value.location.x / side, y: value.location.y / side))
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(game.fromLeft ? "Taglia da sinistra" : "Taglia da destra")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                game.trim(from: CGPoint(x: origin.x / side, y: origin.y / side),
                          to: CGPoint(x: end.x / side, y: end.y / side))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

/// Il pulsante usa la stessa posizione mostrata dalla barra nel fotogramma corrente.
struct WoodSplittingView: View {
    @Binding var game: WoodcuttingGame
    let side: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(GameSettings.self) private var settings
    @State private var start = Date()

    var body: some View {
        let aiming = game.aim == nil
        let goal = aiming ? game.target : game.powerTarget
        TimelineView(.animation(minimumInterval: 1.0 / 40)) { frame in
            let speed = reduceMotion ? 1.15 : 2.25 + Double(game.hits) * 0.18
            let marker = 0.5 - 0.5 * cos(frame.date.timeIntervalSince(start) * speed)
            VStack(spacing: 12) {
                Image("WoodGrain")
                    .resizable()
                    .frame(width: side, height: side)
                    .overlay {
                        WoodCrack(hits: game.hits, target: game.target)
                        if aiming {
                            ZStack {
                                Rectangle().fill(.yellow.opacity(0.26))
                                    .frame(width: side * game.tolerance * 2, height: side * 0.72)
                                    .position(x: side * goal, y: side * 0.5)
                                Rectangle().fill(.white).frame(width: 3, height: side * 0.76)
                                    .shadow(color: .black, radius: 2)
                                    .position(x: side * marker, y: side * 0.5)
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .accessibilityHidden(true)
                Text(aiming ? "Ferma la linea bianca sulla venatura dorata." : "Colpisci quando la forza entra nella fascia dorata.")
                    .font(.callout.bold())
                GeometryReader { bar in
                    let width = bar.size.width
                    ZStack {
                        Color.black.opacity(0.65)
                        Rectangle().fill(.orange).frame(width: width * game.tolerance * 2)
                            .position(x: width * goal, y: 10)
                        Rectangle().fill(.white).frame(width: 5)
                            .position(x: width * marker, y: 10)
                    }
                }
                .frame(height: 20).clipShape(Capsule())
                Button {
                    if aiming {
                        game.align(at: marker)
                        if game.aim != nil { HapticManager.shared.buttonTap(settings: settings) }
                    } else {
                        game.strike(power: marker)
                    }
                    start = Date()
                } label: {
                    Label(aiming ? "FISSA LA MIRA" : "COLPISCI", systemImage: aiming ? "scope" : "bolt.fill")
                        .font(.headline).frame(maxWidth: .infinity, minHeight: 50)
                        .foregroundStyle(.black).background(.orange.gradient, in: RoundedRectangle(cornerRadius: 6))
                }
            }
        }
    }
}

private struct WoodCrack: View {
    let hits: Int
    let target: Double

    var body: some View {
        Canvas { context, size in
            var crack = Path()
            crack.move(to: CGPoint(x: size.width * 0.50, y: size.height * 0.12))
            for step in 1...(3 + hits * 4) {
                let x = target + (step.isMultiple(of: 2) ? -0.012 : 0.012)
                crack.addLine(to: CGPoint(x: x * size.width, y: (0.12 + Double(step) * 0.048) * size.height))
            }
            context.stroke(crack, with: .color(.black.opacity(0.85)), lineWidth: CGFloat(2 + hits * 2))
        }
    }
}

#Preview("Sottobosco") {
    WoodForagingView(found: [], hint: true) { _ in }.aspectRatio(0.8, contentMode: .fit)
}

#Preview("Spaccatura") {
    @Previewable @State var game = WoodcuttingGame(mode: .camp)
    WoodSplittingView(game: $game, side: 320)
        .padding()
        .foregroundStyle(.white)
        .background(.brown)
        .environment(GameSettings())
        .onAppear { game.start() }
}
