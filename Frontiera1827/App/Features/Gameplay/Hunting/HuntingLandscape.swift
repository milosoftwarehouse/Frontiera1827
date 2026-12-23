import SwiftUI

/// Disegna il paesaggio e gli animali della battuta di caccia.
struct HuntingLandscape: View {
    let hunt: HuntingExpedition

    var body: some View {
        ZStack {
            // Mantiene la scenografia separata dagli elementi in movimento.
            GeometryReader { proxy in
                Image(hunt.habitat.artwork)
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
                    .clipped()
                    .accessibilityHidden(true)
            }
            Canvas { context, size in
                let t = hunt.motion
                let rain = hunt.habitat == .marsh
                for i in 0..<(rain ? 95 : 26) {
                    let k = Double(i)
                    let x = (k * 73.1 + t * (rain ? 70 : 8)).truncatingRemainder(dividingBy: size.width)
                    let y = (k * 47 + t * (rain ? 360 : 5)).truncatingRemainder(dividingBy: size.height)
                    if rain {
                        var drop = Path()
                        drop.move(to: CGPoint(x: x, y: y))
                        drop.addLine(to: CGPoint(x: x + 2, y: y + 11))
                        context.stroke(drop, with: .color(.white.opacity(0.35)), lineWidth: 0.8)
                    } else {
                        context.fill(
                            Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)),
                            with: .color(.yellow.opacity(0.45 + 0.35 * sin(k + t))))
                    }
                }
                // Una ricerca fallita termina senza mostrare una preda mai avvistata.
                guard !hunt.trail.complete || hunt.trailFound else { return }
                let center = hunt.target(in: size)
                let radius = hunt.radius(in: size)
                context.translateBy(x: center.x, y: center.y)
                let facing = hunt.targetDirection
                context.scaleBy(x: radius * facing, y: radius)
                drawAnimal(&context)
            }
        }
        .clipped()
    }

    private func drawAnimal(_ context: inout GraphicsContext) {
        let rabbit = hunt.rabbit
        let lifted = hunt.phase != .approach || hunt.wary || hunt.warning
        let brown = Color(red: 0.24, green: 0.12, blue: 0.075)
        let fur = Color(red: 0.56, green: 0.28, blue: 0.12)
        let cream = Color(red: 1, green: 0.83, blue: 0.56)
        func oval(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: Color) {
            context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), with: .color(color))
        }
        func limb(_ points: [CGPoint], _ width: Double, _ color: Color) {
            var path = Path()
            path.addLines(points)
            context.stroke(
                path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
        }
        let stride = sin(hunt.motion * (rabbit ? 6 : 5))
        oval(-1.28, rabbit ? 0.75 : 1.65, 2.56, 0.24, .black.opacity(0.23))
        for index in 0..<4 {
            let back = index < 2
            let x = back ? -0.65 : 0.63
            let step = stride * (index.isMultiple(of: 2) ? 1 : -1) * (back ? 1 : -1)
            let foot = CGPoint(x: x + step * 0.38, y: (rabbit ? 0.76 : 1.72) - max(0, step) * 0.23)
            limb(
                [CGPoint(x: x, y: 0.1), CGPoint(x: x + (back ? -0.16 : 0.08), y: rabbit ? 0.5 : 0.94), foot],
                rabbit ? 0.21 : 0.13, index.isMultiple(of: 2) ? brown : fur)
            oval(foot.x - 0.06, foot.y - 0.04, 0.23, 0.12, brown)
        }
        oval(-1.23, -0.48, 0.43, 0.42, cream)
        oval(-1.06, -0.62, 2.09, 1.2, brown)
        oval(-1.04, -0.63, 2.03, 1.05, fur)
        oval(-0.88, -0.57, 1.6, 0.22, cream.opacity(0.32))
        if rabbit { oval(-0.98, -0.53, 1.04, 1.12, fur) }
        let headY = lifted ? (rabbit ? -0.58 : -1.32) : (rabbit ? 0.2 : 1.03)
        let headX = lifted ? 1.07 : 1.46
        limb([CGPoint(x: 0.68, y: -0.12), CGPoint(x: headX, y: headY)], 0.54, fur)
        context.translateBy(x: headX, y: headY)
        if !lifted { context.rotate(by: .degrees(38)) }
        if !rabbit {
            for sign in [-1.0, 1.0] {
                let x = sign * 0.32
                limb(
                    [
                        .zero, CGPoint(x: x, y: -0.65), CGPoint(x: x * 1.7, y: -0.95),
                        CGPoint(x: x * 1.85, y: -1.28)
                    ], 0.075, brown)
                limb([CGPoint(x: x, y: -0.65), CGPoint(x: x * 0.7, y: -1.05)], 0.065, brown)
            }
        }
        oval(-0.28, rabbit ? -1.3 : -0.59, 0.24, rabbit ? 1.26 : 0.55, brown)
        oval(0.01, rabbit ? -1.18 : -0.55, 0.23, rabbit ? 1.09 : 0.47, fur)
        oval(-0.33, -0.33, 0.76, 0.69, fur)
        oval(0.13, 0, rabbit ? 0.38 : 0.59, 0.29, cream)
        oval(rabbit ? 0.4 : 0.61, -0.04, 0.17, 0.16, brown)
        oval(0.13, -0.2, 0.14, 0.15, .black)
        oval(0.16, -0.18, 0.05, 0.05, .white)
    }
}

extension HuntingExpedition.Habitat {
    var artwork: String {
        switch self {
        case .meadow: "HuntMeadow"
        case .ridge: "HuntRidge"
        case .marsh: "HuntMarsh"
        }
    }
}

