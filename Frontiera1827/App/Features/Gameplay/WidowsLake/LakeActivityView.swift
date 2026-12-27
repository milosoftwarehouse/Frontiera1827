import SwiftUI

private enum LakeActivityStyle {
    static let parchment = Color(red: 0.88, green: 0.78, blue: 0.59)
    static let parchmentLight = Color(red: 0.94, green: 0.86, blue: 0.70)
    static let gold = Color(red: 0.66, green: 0.45, blue: 0.21)
    static let darkInk = Color(red: 0.055, green: 0.045, blue: 0.03)
}

private struct LakeActivityHeader<Portrait: View>: View {
    let portrait: Portrait
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            portrait
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(LakeActivityStyle.gold, lineWidth: 1.5))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text("FRONTIERA · 1827")
                    .font(.system(size: 10, weight: .black, design: .serif))
                    .tracking(1.7)
                    .foregroundStyle(LakeActivityStyle.darkInk.opacity(0.65))
                Text(title)
                    .font(.system(size: 19, weight: .bold, design: .serif))
                    .foregroundStyle(LakeActivityStyle.darkInk)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LakeActivityStyle.parchmentLight.opacity(0.56), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(LakeActivityStyle.gold.opacity(0.48), lineWidth: 1))
    }
}

private struct LakeActivityButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(LakeActivityStyle.parchmentLight)
            .padding(.horizontal, 12)
            .background(LakeActivityStyle.darkInk, in: RoundedRectangle(cornerRadius: 6))
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

enum LakeActivity: String, Identifiable {
    case fish = "LakeFish", knot = "LakeKnot", bath = "LakeBath"
    var id: String { rawValue }

    func artwork(for moment: String, isFemale: Bool) -> String {
        if self == .bath {
            return rawValue + (isFemale ? "Female" : "Male") + moment
        }
        return rawValue + moment
    }

    var title: String {
        switch self {
        case .fish: "La pesca alla trota"
        case .knot: "L’ormeggio"
        case .bath: "Un bagno nel lago"
        }
    }

    var introduction: String {
        switch self {
        case .fish: "La lenza scorre sotto l’ultima asse. Un’ombra si avvicina al galleggiante."
        case .knot: "Il legno geme a ogni onda. La cima va assicurata al palo."
        case .bath: "La riva è quieta. Ti rinfreschi nell’acqua limpida e lasci che il caldo della giornata si allontani."
        }
    }

    var outcome: String {
        switch self {
        case .fish: "La lenza si tende. Porti sul pontile una trota da 450 g e la riponi nella bisaccia. Arrostiscila al campo."
        case .knot: "La cima tiene. Il pontile è stabile per la pesca."
        case .bath: "Torni sulla riva rinfrancato. La pelle è pulita e la fatica si è allentata."
        }
    }
}

struct LakeActivityView<Portrait: View>: View {
    let activity: LakeActivity
    let portrait: Portrait
    let scouted: Bool
    let isFemale: Bool
    let complete: (WidowLakeAction) throws -> Void
    let close: () -> Void
    @Environment(GameSettings.self) private var settings
    @Environment(\.scenePhase) private var phase
    @State private var loading = true
    @State private var finished = false
    @State private var catchID = UUID()
    @State private var problem: String?

    private func finish() {
        guard !finished, phase == .active else { return }
        do {
            switch activity {
            case .fish: try complete(.fish(catchID))
            case .knot: try complete(.secure)
            case .bath: try complete(.bath)
            }
            finished = true
            HapticManager.shared.buttonTap(settings: settings)
        } catch { problem = error.localizedDescription }
    }

    var body: some View {
        ZStack {
            Color(red: 0.055, green: 0.045, blue: 0.03).ignoresSafeArea()
            Image("WidowShore")
                .resizable()
                .scaledToFill()
                .blur(radius: 24)
                .opacity(0.2)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            ScrollView {
                VStack(spacing: 12) {
                    LakeActivityHeader(portrait: portrait, title: activity.title)

                    if loading {
                        CampLoadingCard(
                            artwork: activity.artwork(for: "Intro", isFemale: isFemale),
                            heading: activity.title,
                            story: activity.introduction
                        )
                        .task {
                            do {
                                try await Task.sleep(for: .seconds(3))
                            } catch {
                                return
                            }
                            loading = false
                        }
                    } else if finished {
                        Image(activity.artwork(for: "End", isFemale: isFemale))
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(LakeActivityStyle.gold, lineWidth: 1.5))
                        Text(activity.outcome)
                            .font(.system(size: 14, weight: .semibold, design: .serif))
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    } else if let problem {
                        Text(problem)
                            .font(.system(size: 13, design: .serif))
                            .multilineTextAlignment(.leading)
                        Button("Riprova il salvataggio", action: finish)
                            .buttonStyle(LakeActivityButtonStyle())
                    } else if phase == .active {
                        switch activity {
                        case .fish: LakeFishing(scouted: scouted, finish: finish)
                        case .knot: LakeMooring(finish: finish)
                        case .bath: LakeBathing(finish: finish, isFemale: isFemale)
                        }
                    }

                    Button(action: close) {
                        Label(finished ? "Torna al lago" : "Annulla", systemImage: "arrow.uturn.left")
                            .font(.system(size: 13, weight: .bold, design: .serif))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .foregroundStyle(LakeActivityStyle.parchmentLight)
                            .background(LakeActivityStyle.darkInk, in: RoundedRectangle(cornerRadius: 6))
                    }
                    .buttonStyle(.plain)
                }
                .font(.system(.body, design: .serif))
                .foregroundStyle(LakeActivityStyle.darkInk)
                .padding(14)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [LakeActivityStyle.parchmentLight, LakeActivityStyle.parchment],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    in: RoundedRectangle(cornerRadius: 12)
                )
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(LakeActivityStyle.gold, lineWidth: 2))
                .shadow(color: .black.opacity(0.6), radius: 14, y: 6)
                .padding(16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .tint(LakeActivityStyle.gold)
        .interactiveDismissDisabled()
    }
}

private struct LakeFishing: View {
    let scouted: Bool
    let finish: () -> Void
    @Environment(GameSettings.self) private var settings
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @State private var attempt = 0
    @State private var biting = false
    @State private var hooked = false
    @State private var hint = "Attendi il guizzo, poi ferra con uno strappo verso l’alto."
    @State private var reelProgress = 0.0
    @State private var lastAngle: Double?
    @State private var reelGestureStarted = false

    private func setHook() {
        guard biting, !hooked else { return }
        hooked = true
        reelProgress = 0
        hint = "La trota è all’amo. Traccia due giri in senso orario attorno al galleggiante."
        HapticManager.shared.buttonTap(settings: settings)
    }

    private func missHook() {
        guard !hooked else { return }
        hint = "Troppo presto o troppo tardi. Aspetta il prossimo guizzo e ferra verso l’alto."
        attempt += 1
        HapticManager.shared.buttonTap(settings: settings)
    }

    private func handleDrag(_ value: DragGesture.Value, size: CGSize) {
        if !hooked {
            if value.translation.height < -max(32, size.height * 0.10) {
                if biting { setHook() } else { missHook() }
            }
            return
        }

        let center = CGPoint(x: size.width * 0.55, y: size.height * 0.36)
        let radius = min(size.width, size.height) * 0.17
        let distance = hypot(value.location.x - center.x, value.location.y - center.y)
        let angle = atan2(value.location.y - center.y, value.location.x - center.x)

        if value.translation == .zero {
            reelGestureStarted = abs(distance - radius) < radius * 0.9
            lastAngle = angle
            return
        }

        guard reelGestureStarted else { return }
        guard abs(distance - radius) < radius * 0.9 else {
            // Non attribuire al giocatore un arco percorso fuori dal mulinello.
            lastAngle = nil
            return
        }
        if let lastAngle {
            let delta = atan2(sin(angle - lastAngle), cos(angle - lastAngle))
            reelProgress = min(1, max(0, reelProgress + delta / (4 * .pi)))
        }
        lastAngle = angle
    }

    private func endDrag() {
        guard hooked else { return }
        let completed = reelGestureStarted && reelProgress >= 0.98
        reelGestureStarted = false
        lastAngle = nil
        if completed {
            HapticManager.shared.buttonTap(settings: settings)
            finish()
        } else {
            reelProgress = 0
            hint = "Segui il cerchio attorno al galleggiante in senso orario per due giri completi."
        }
    }

    private func accessibleReelTurn() {
        reelProgress += 0.5
        HapticManager.shared.buttonTap(settings: settings)
        if reelProgress >= 1 { finish() }
    }

    var body: some View {
        Text(hint)
        Image("LakeFishPlay").resizable().scaledToFit()
            .overlay {
                GeometryReader { area in
                    let side = min(area.size.width, area.size.height)
                    let center = CGPoint(x: area.size.width * 0.55, y: area.size.height * 0.36)
                    if hooked {
                        Circle()
                            .stroke(.white.opacity(0.8), style: StrokeStyle(lineWidth: 3, dash: [6, 5]))
                            .frame(width: side * 0.34, height: side * 0.34)
                            .position(center)
                            .allowsHitTesting(false)
                        Circle()
                            .trim(from: 0, to: reelProgress)
                            .stroke(LakeActivityStyle.gold, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: side * 0.34, height: side * 0.34)
                            .position(center)
                            .allowsHitTesting(false)
                    } else if biting {
                        Image(systemName: "exclamationmark")
                            .font(.title.bold()).frame(width: 54, height: 54)
                            .background(.black.opacity(0.65), in: Circle())
                            .overlay(Circle().stroke(LakeActivityStyle.gold, lineWidth: 3))
                            .position(center)
                            .allowsHitTesting(false)
                    }
                }
            }
            .overlay {
                GeometryReader { area in
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    if hooked { handleDrag(value, size: area.size) }
                                }
                                .onEnded { value in
                                    if hooked {
                                        handleDrag(value, size: area.size)
                                        endDrag()
                                    } else if value.translation.height < -max(32, area.size.height * 0.10) && biting {
                                        setHook()
                                    } else if value.translation.height < -max(32, area.size.height * 0.10) {
                                        missHook()
                                    }
                                }
                        )
                        .accessibilityHidden(true)
                }
            }
            .task(id: attempt) {
                do {
                    try await Task.sleep(for: .milliseconds(Int.random(in: 1600...3400)))
                    guard !hooked else { return }
                    biting = true
                    hint = "Ferra! Trascina il dito verso l’alto sul galleggiante."
                    HapticManager.shared.buttonTap(settings: settings)
                    if voiceOver { return }
                    try await Task.sleep(for: .milliseconds(scouted ? 2300 : 1350))
                    guard !hooked else { return }
                    biting = false
                    hint = "La trota è sfuggita. Attendi il prossimo guizzo."
                    attempt += 1
                } catch { return }
            }

        ProgressView(value: reelProgress, total: 1)
            .accessibilityLabel("Progresso del recupero")
        if voiceOver && biting && !hooked {
            Button("Ferra") { setHook() }.buttonStyle(.borderedProminent)
        }
        if voiceOver && hooked {
            Button("Gira il mulinello · \(Int(reelProgress * 2)) di 2") {
                accessibleReelTurn()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

private struct LakeBathing: View {
    let finish: () -> Void
    let isFemale: Bool
    @Environment(GameSettings.self) private var settings
    @State private var step = 0
    @State private var feedback = "Trascina verso il basso per entrare nell’acqua."
    @State private var circleProgress = 0.0
    @State private var lastAngle: Double?
    @State private var circleStartedOnFace = false

    private var artwork: String {
        LakeActivity.bath.artwork(for: step == 0 ? "Intro" : "Play", isFemale: isFemale)
    }

    private func advance() {
        HapticManager.shared.buttonTap(settings: settings)
        if step == 0 {
            withAnimation(.easeInOut(duration: 0.35)) {
                step = 1
                circleProgress = 0
                lastAngle = nil
            }
            feedback = "Fai un giro completo con il dito attorno al viso per raccogliere e versare l’acqua."
        } else {
            finish()
        }
    }

    private func handleEntry(_ value: DragGesture.Value, size: CGSize) {
        let start = value.startLocation
        let end = value.location
        let valid = start.y < size.height * 0.62 &&
            end.y > size.height * 0.68 &&
            value.translation.height > size.height * 0.18 &&
            abs(value.translation.width) < size.width * 0.42
        if valid {
            advance()
        } else {
            feedback = "Parti dalla figura sulla riva e trascina verso l’acqua."
            HapticManager.shared.buttonTap(settings: settings)
        }
    }

    private func handleRinseChange(_ value: DragGesture.Value, size: CGSize) {
        let center = CGPoint(x: size.width * 0.52, y: size.height * 0.43)
        let radius = min(size.width, size.height) * 0.20
        let point = value.location
        let distance = hypot(point.x - center.x, point.y - center.y)
        let angle = atan2(point.y - center.y, point.x - center.x)

        if value.translation == .zero {
            circleProgress = 0
            circleStartedOnFace = abs(distance - radius) < radius * 0.8
            lastAngle = angle
            return
        }

        guard circleStartedOnFace, abs(distance - radius) < radius * 0.85 else { return }
        if let lastAngle {
            let delta = atan2(sin(angle - lastAngle), cos(angle - lastAngle))
            circleProgress = min(1, max(0, circleProgress + delta / (2 * .pi)))
        }
        lastAngle = angle
    }

    private func handleRinseEnd() {
        let rinsed = circleStartedOnFace && circleProgress >= 0.78
        circleStartedOnFace = false
        lastAngle = nil
        if rinsed {
            HapticManager.shared.buttonTap(settings: settings)
            finish()
        } else {
            circleProgress = 0
            feedback = "Segui il cerchio attorno al viso, in senso orario, senza staccare il dito."
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            GeometryReader { area in
                Image(artwork)
                    .resizable()
                    .scaledToFit()
                    .overlay {
                        if step == 1 {
                            Circle()
                                .trim(from: 0, to: circleProgress)
                                .stroke(LakeActivityStyle.gold, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .frame(width: min(area.size.width, area.size.height) * 0.40,
                                       height: min(area.size.width, area.size.height) * 0.40)
                                .position(x: area.size.width * 0.52, y: area.size.height * 0.43)
                                .allowsHitTesting(false)
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                guard step == 1 else { return }
                                handleRinseChange(value, size: area.size)
                            }
                            .onEnded { value in
                                if step == 0 { handleEntry(value, size: area.size) }
                                else { handleRinseEnd() }
                            }
                    )
                    .accessibilityLabel(step == 0
                        ? "Il personaggio sulla riva davanti al lago"
                        : "Il personaggio si rinfresca nell’acqua")
            }
            .aspectRatio(3 / 2, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(LakeActivityStyle.gold.opacity(0.7)))

            Text(step == 0 ? "GESTO 1 DI 2 · ENTRA NELL’ACQUA" : "GESTO 2 DI 2 · RINFRESCATI")
                .font(.caption.bold()).tracking(1.3).foregroundStyle(LakeActivityStyle.gold)
            ProgressView(value: Double(step) + circleProgress, total: 2)
                .tint(LakeActivityStyle.gold)
                .accessibilityLabel("Progresso del bagno")
            Text(feedback).font(.callout)

            Button(step == 0 ? "Alternativa accessibile · entra nell’acqua" : "Alternativa accessibile · rinfrescati") {
                if step == 0 { advance() } else { finish() }
            }
            .buttonStyle(.bordered)
            .accessibilityHint("Completa questa fase senza usare il gesto sul dipinto")
        }
    }
}

private struct LakeMooring: View {
    let finish: () -> Void
    @State private var step = 0
    @State private var started = false
    @State private var hint = "Segui i cerchi in senso orario per due giri. Puoi trascinare o toccare."
    @Environment(GameSettings.self) private var settings

    private func anchor(_ index: Int, side: CGFloat) -> CGPoint {
        let angle = CGFloat(index) * .pi / 4
        return CGPoint(x: side * (0.49 + 0.31 * sin(angle)), y: side * (0.48 - 0.31 * cos(angle)))
    }

    private func advance() {
        guard step < 16 else { return }
        guard started else {
            started = true
            return
        }
        step += 1
        if step.isMultiple(of: 4) { HapticManager.shared.buttonTap(settings: settings) }
        if step == 8 { hint = "Un altro giro per bloccare la cima." }
        if step == 16 { hint = "Ora serra il nodo." }
    }

    var body: some View {
        Text(hint)
        Image("LakeKnotPlay").resizable().scaledToFit()
            .overlay {
                GeometryReader { area in
                    let side = area.size.width
                    Circle().trim(from: 0, to: CGFloat(step > 8 ? step - 8 : step) / 8)
                        .stroke(LakeActivityStyle.gold, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: side * 0.62, height: side * 0.62)
                        .position(x: side * 0.49, y: side * 0.48)
                    if step < 16 {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.system(size: 44)).foregroundStyle(LakeActivityStyle.parchmentLight, LakeActivityStyle.darkInk)
                            .position(anchor(started ? step + 1 : 0, side: side))
                    }
                    Color.clear.contentShape(Rectangle())
                        .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                            let target = anchor(started ? step + 1 : 0, side: side)
                            if hypot(target.x - value.location.x, target.y - value.location.y) < max(24, side * 0.10) {
                                advance()
                            } else if step < 16 && value.translation == .zero {
                                hint = "Parti dal cerchio bianco e segui la freccia in senso orario."
                            }
                        })
                        .accessibilityElement().accessibilityLabel("Avvolgi la cima")
                        .accessibilityValue("\(step) di 16")
                        .accessibilityHidden(step == 16)
                        .accessibilityAddTraits(.isButton).accessibilityAction { advance() }
                }
            }
        ProgressView(value: Double(step), total: 16)
        if step == 16 { Button("Serra il nodo", action: finish).buttonStyle(.bordered) }
    }
}

#Preview("Widow’s Lake · Pesca") {
    LakeActivityView(
        activity: .fish,
        portrait: Image(systemName: "person.crop.square"),
        scouted: true,
        isFemale: true,
        complete: { _ in },
        close: {}
    )
    .environment(GameSettings())
}
