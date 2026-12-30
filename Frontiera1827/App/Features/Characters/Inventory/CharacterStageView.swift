import SwiftUI
import RealityKit
import UIKit

private enum FigurePose: String, Identifiable {
    case rest = "Riposo"
    case wave = "Saluta"
    case watch = "Scruta"
    case walk = "Cammina"
    case bow = "Inchino"
    case hat = "Tocca il cappello"
    case bag = "Sistema lo zaino"
    case belt = "Mani alla cintura"
    case scarf = "Sistema il foulard"

    var id: Self { self }

    var symbol: String {
        switch self {
        case .rest: "figure.stand"
        case .wave: "hand.wave"
        case .watch: "eye"
        case .walk: "figure.walk"
        case .bow: "figure.mind.and.body"
        case .hat: "hat.widebrim"
        case .bag: "backpack"
        case .belt: "rectangle.split.3x1"
        case .scarf: "scarf"
        }
    }
}

private struct FigureOutfit {
    let ids: [WorldObjectCatalogID]
    let female: Bool
    let complexion: String
    let hair: String
    let iris: String

    init(_ character: PlayerCharacter, objects: [WorldObject]) {
        let worn = objects.filter { $0.location.kind == .onBody }
        ids = worn.compactMap { item in
            switch item.customProperties["storageClass"] {
            case "backpack": return .backpack
            case "satchel": return .satchel
            default: return WorldObjectCatalog.entry(for: item)?.id
            }
        }
        let gender = character.gender.lowercased()
        female = gender.contains("female") || gender.contains("donna")
        iris = character.eyeColor.lowercased()
        complexion = character.skinColor.lowercased()
        hair = character.hairColor?.lowercased() ?? ""
    }

    var actions: [FigurePose] {
        var result: [FigurePose] = []
        if ids.contains(.hat) { result.append(.hat) }
        if ids.contains(.scarf) { result.append(.scarf) }
        if ids.contains(.backpack) { result.append(.bag) }
        if ids.contains(.belt) { result.append(.belt) }
        return result
    }
}

struct CharacterStageView: View {
    let character: PlayerCharacter
    let objects: [WorldObject]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var phase
    @State private var pose = FigurePose.rest
    @State private var reset = 0

    var body: some View {
        let outfit = FigureOutfit(character, objects: objects)
        let paper = Color(red: 0.97, green: 0.88, blue: 0.72)
        VStack(spacing: 10) {
            HStack {
                Button("Centra", systemImage: "arrow.counterclockwise") {
                    reset += 1
                    pose = .rest
                }
                .labelStyle(.iconOnly)
                .frame(width: 44, height: 44)
                Spacer()
                Text("\(character.firstName) \(character.lastName)")
                    .font(.system(.title3, design: .serif).bold())
                    .multilineTextAlignment(.center)
                Spacer()
                Button("Chiudi", systemImage: "xmark.circle.fill") { dismiss() }
                    .labelStyle(.iconOnly)
                    .frame(width: 44, height: 44)
            }
            .padding(.horizontal)
            FigureViewport(outfit: outfit, pose: $pose, reset: reset,
                           reduceMotion: reduceMotion, active: phase == .active)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(RadialGradient(colors: [Color(red: 0.48, green: 0.32, blue: 0.19),
                                                     Color(red: 0.15, green: 0.09, blue: 0.055)],
                                           center: .center, startRadius: 12, endRadius: 340))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(FrontierPalette.gold.opacity(0.6)))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 12)
                .accessibilityLabel("Personaggio tridimensionale, posa \(pose.rawValue)")
            Text("Trascina per ruotare o muovere le braccia. Tocca il corpo per cambiare posa. Usa due dita per lo zoom.")
                .font(.system(.footnote, design: .serif))
                .foregroundStyle(paper.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 9) {
                    let poses: [FigurePose] = [.rest, .wave, .watch, .walk, .bow]
                    ForEach(poses + outfit.actions) { action in
                        Button {
                            pose = action == pose ? .rest : action
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: action.symbol).font(.title3)
                                Text(action.rawValue).font(.system(.caption, design: .serif).bold())
                            }
                            .padding(.horizontal, 12)
                            .frame(minWidth: 74, minHeight: 65)
                            .foregroundStyle(pose == action ? Color.black : paper)
                            .background(pose == action ? paper : paper.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(FrontierPalette.gold.opacity(0.5)))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(pose == action ? .isSelected : [])
                    }
                }
                .padding(.horizontal, 14)
            }
            .padding(.bottom, 8)
        }
        .foregroundStyle(paper)
        .background(Color(red: 0.115, green: 0.068, blue: 0.04).ignoresSafeArea())
    }
}

private struct FigureViewport: UIViewRepresentable {
    let outfit: FigureOutfit
    @Binding var pose: FigurePose
    let reset: Int
    let reduceMotion: Bool
    let active: Bool

    func makeCoordinator() -> FigureRig { FigureRig() }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(frame: .zero, cameraMode: .nonAR, automaticallyConfigureSession: false)
        view.environment.background = .color(.clear)
        view.isOpaque = false
        context.coordinator.install(in: view, outfit: outfit)
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        let rig = context.coordinator
        rig.choose = { pose = $0 }
        rig.configure(pose, reset: reset, reduced: reduceMotion, active: active)
    }

    static func dismantleUIView(_ view: ARView, coordinator: FigureRig) {
        coordinator.dismantle()
        view.scene.anchors.removeAll()
    }
}

@MainActor
private final class FigureRig: NSObject {
    typealias V = SIMD3<Float>
    private weak var view: ARView?
    private let stage = AnchorEntity(world: .zero)
    private let pivot = Entity()
    private let chest = Entity()
    private let head = Entity()
    private let camera = PerspectiveCamera()
    private var arms: [Entity] = []
    private var elbows: [Entity] = []
    private var legs: [Entity] = []
    private var knees: [Entity] = []
    private var eyes: [Entity] = []
    private var studioTask: Task<Void, Never>?
    private var studioActive = false
    private var studioColors: [String: Int] = [:]
    private var proxies: [ModelEntity] = []
    private var keepSurface = false
    private var garments: [StageGarment] = []
    private var airTime: Float = 0
    private var poses: [FigurePose] = []
    private var link: CADisplayLink?
    private var pose = FigurePose.rest
    private var reduced = false
    private var reset = 0
    private var yaw: Float = -0.18
    private var zoom: Float = 1
    private var dragArm: Int?
    private var dragOffset = SIMD2<Float>.zero
    private var time: Float = 0
    private var previous: CFTimeInterval = 0
    var choose: (FigurePose) -> Void = { _ in }

    private static let sphere = MeshResource.generateSphere(radius: 0.5)
    private static let box = MeshResource.generateBox(size: 1, cornerRadius: 0.13)
    private var materials: [Int: SimpleMaterial] = [:]

    @discardableResult
    private func part(_ parent: Entity, _ position: V, _ size: V, _ color: Int,
                      box: Bool = false, tilt: Float = 0) -> Entity {
        if materials[color] == nil {
            let shade = UIColor(red: CGFloat(color >> 16) / 255, green: CGFloat((color >> 8) & 255) / 255,
                                blue: CGFloat(color & 255) / 255, alpha: 1)
            materials[color] = SimpleMaterial(color: shade, roughness: 0.82, isMetallic: false)
        }
        let node = ModelEntity(mesh: box ? Self.box : Self.sphere, materials: materials[color].map { [$0] } ?? [])
        node.position = position
        node.scale = size
        node.orientation = simd_quatf(angle: tilt, axis: [0, 0, 1])
        parent.addChild(node)
        if parent !== stage && !keepSurface { proxies.append(node) }
        return node
    }

    private func joint(_ parent: Entity, _ position: V, _ name: String) -> Entity {
        let node = Entity()
        node.name = name
        node.position = position
        parent.addChild(node)
        return node
    }

    func install(in view: ARView, outfit: FigureOutfit) {
        self.view = view
        poses = outfit.actions
        view.scene.addAnchor(stage)
        stage.addChild(camera)
        camera.camera.fieldOfViewInDegrees = 36
        stage.addChild(pivot)
        pivot.addChild(chest)
        chest.name = "body"
        chest.position.y = 0.91
        chest.addChild(head)
        head.name = "head"
        head.position.y = 0.67
        let key = DirectionalLight()
        key.light.intensity = 1950
        key.light.color = UIColor(red: 1, green: 0.88, blue: 0.73, alpha: 1)
        key.look(at: .zero, from: [-2, 4, 3], relativeTo: nil)
        stage.addChild(key)
        let rim = DirectionalLight()
        rim.light.intensity = 1450
        rim.look(at: .zero, from: [2, 2, -3], relativeTo: nil)
        stage.addChild(rim)
        part(stage, [0, -0.025, 0], [1.32, 0.08, 1.04], 0x563724)
        part(stage, [0, -0.045, 0], [1.34, 0.06, 1.06], 0xb58a4d)
        build(outfit)
        if outfit.ids.contains(.coat) {
            for side: Float in [-1, 1] {
                addGarment(scarf: false, side: side, color: UIColor(red: 0.60, green: 0.38, blue: 0.22, alpha: 1))
            }
        }
        if outfit.ids.contains(.scarf) {
            addGarment(scarf: true, side: 1, color: UIColor(red: 0.64, green: 0.20, blue: 0.13, alpha: 1))
        }
        pivot.generateCollisionShapes(recursive: true)
        loadStudio(outfit)
        view.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(pan(_:))))
        view.addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:))))
        view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tap(_:))))
    }

    // Il file contiene superfici nella posa di riposo in metri, con Y verso l'alto.
    // Ogni superficie segue lo stesso giunto che guida i gesti e le collisioni.
    private func loadStudio(_ outfit: FigureOutfit) {
        guard !outfit.female else { return }
        studioTask = Task { [weak self] in
            do {
                guard let asset = NSDataAsset(name: "FrontieraStudio03") else { return }
                let url = FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString).appendingPathExtension("usdz")
                defer { try? FileManager.default.removeItem(at: url) }
                try asset.data.write(to: url, options: .atomic)
                let model = try await Entity(contentsOf: url)
                try Task.checkCancellation()
                self?.attachStudio(model, outfit: outfit)
            } catch is CancellationError {
                return
            } catch {
                print("Frontiera 3D · modello di riserva attivo", error)
            }
        }
    }

    private func attachStudio(_ model: Entity, outfit: FigureOutfit) {
        let mandatory = [
            "Body_Lino", "Body_Pelle", "Face_Incarnato", "Hair_Castano", "Eyes_Avorio", "Pelvis_Tela",
            "ArmL_Daino", "ArmR_Daino", "ForeL_Daino", "ForeR_Daino", "HandL_Pelle", "HandR_Pelle",
            "ThighL_Tela", "ThighR_Tela", "ShinL_Tela", "ShinR_Tela"
        ]
        guard mandatory.allSatisfy({ model.findEntity(named: $0) != nil }) else { return }

        // Gli occhi ruotano con la testa ma si chiudono attorno alla propria altezza.
        let blink = joint(head, [0, 0.0683, 0.0747], "")
        eyes.append(blink)
        let coat = outfit.ids.contains(.coat)
        let boots = outfit.ids.contains(.boots)
        var bindings: [String: (Entity, V)] = [
            "Body": (chest, [0, 0.91, 0]), "Pelvis": (pivot, .zero),
            "Face": (head, [0, 1.58, 0]), "Hair": (head, [0, 1.58, 0]),
            "Eyes": (blink, [0, 1.6483, 0.0747])
        ]
        if outfit.ids.contains(.hat) { bindings["Hat"] = (head, [0, 1.58, 0]) }
        if outfit.ids.contains(.belt) { bindings["Belt"] = (chest, [0, 0.91, 0]) }
        if outfit.ids.contains(.scarf) { bindings["Scarf"] = (chest, [0, 0.91, 0]) }
        if outfit.ids.contains(.satchel) { bindings["Strap"] = (chest, [0, 0.91, 0]) }
        if coat { bindings["Coat"] = (chest, [0, 0.91, 0]) }
        for i in 0..<2 {
            let suffix = i == 0 ? "L" : "R"
            let shoulder = arms[i].position + V(0, 0.91, 0)
            let elbow = shoulder + elbows[i].position
            let knee = legs[i].position + knees[i].position
            bindings["Arm" + suffix] = (arms[i], shoulder)
            bindings["Fore" + suffix] = (elbows[i], elbow)
            bindings["Hand" + suffix] = (elbows[i], elbow)
            bindings["Thigh" + suffix] = (legs[i], legs[i].position)
            bindings["Shin" + suffix] = (knees[i], knee)
            if boots { bindings["Boot" + suffix] = (knees[i], knee) }
            if coat { bindings["Fringe" + suffix] = (arms[i], shoulder) }
        }

        // Mantieni i volumi di contatto, lo zaino e gli accessori privi di una mesh dedicata.
        for proxy in proxies { proxy.model = nil }
        proxies.removeAll()
        func installParts(_ node: Entity) {
            let fields = node.name.split(separator: "_")
            guard fields.count == 2, let target = bindings[String(fields[0])] else {
                for child in Array(node.children) { installParts(child) }
                return
            }
            let group = String(fields[0])
            let surface = String(fields[1])
            var color = studioColors[surface]
            if !coat && (group.hasPrefix("Arm") || group.hasPrefix("Fore")) {
                color = 0xe3cba4
            }
            // Mantieni l'albedo inclusa nell'USDZ e modula la carnagione senza perdere la trama.
            if surface == "Incarnato", var component = node.components[ModelComponent.self],
               var material = component.materials.first as? PhysicallyBasedMaterial {
                let tint: UIColor
                if outfit.complexion.contains("scur") {
                    tint = UIColor(red: 0.68, green: 0.61, blue: 0.56, alpha: 1)
                } else if outfit.complexion.contains("chiar") {
                    tint = .white
                } else {
                    tint = UIColor(red: 0.88, green: 0.82, blue: 0.77, alpha: 1)
                }
                material.baseColor.tint = tint
                component.materials = [material]
                node.components.set(component)
            } else if let color, var component = node.components[ModelComponent.self] {
                let tint = UIColor(red: CGFloat(color >> 16) / 255, green: CGFloat((color >> 8) & 255) / 255,
                                   blue: CGFloat(color & 255) / 255, alpha: 1)
                component.materials = [SimpleMaterial(color: tint, roughness: 0.76, isMetallic: false)]
                node.components.set(component)
            }
            target.0.addChild(node)
            node.position = -target.1
        }
        installParts(model)
        studioActive = true
    }

    func dismantle() {
        studioTask?.cancel()
        stop()
    }

    private func addGarment(scarf: Bool, side: Float, color: UIColor) {
        do {
            let garment = try StageGarment(scarf: scarf, side: side, color: color)
            garments.append(garment)
            stage.addChild(garment.model)
        } catch {
            // Conserva almeno il lembo dell'accessorio se il dispositivo non crea il buffer.
            if scarf { part(chest, [0.035, 0.42, 0.167], [0.086, 0.2, 0.039], 0xa63c26, box: true, tilt: 0.38) }
        }
    }

    private func animateCloth(dt: Float) {
        guard !garments.isEmpty else { return }
        airTime += dt
        let transform = chest.transformMatrix(relativeTo: stage)
        func point(_ node: Entity, _ local: V) -> V {
            node.convert(position: local, to: stage)
        }
        var torso = [GarmentGrid.Contact(start: point(chest, [0, 0.13, 0]),
                                        end: point(chest, [0, 0.4, 0]), radius: 0.161)]
        var lower = [GarmentGrid.Contact]()
        for i in 0..<2 {
            lower.append(.init(start: point(legs[i], .zero), end: point(knees[i], .zero), radius: 0.119))
            let hand = GarmentGrid.Contact(start: point(elbows[i], [0, -0.22, 0]),
                                           end: point(elbows[i], [0, -0.32, 0]), radius: 0.06)
            torso.append(hand)
            lower.append(hand)
        }
        let breeze = V(1.3 * sin(airTime * 1.7) + 0.55 * sin(airTime * 3.9), 0, 0.65 * cos(airTime * 1.2))
        for garment in garments {
            garment.update(transform: transform, contacts: garment.scarf ? torso : lower,
                           air: breeze, dt: dt, reduced: reduced)
        }
    }

    private func build(_ outfit: FigureOutfit) {
        let skin = outfit.complexion.contains("scur") ? 0x774832 : outfit.complexion.contains("chiar") ? 0xae795a : 0x966147
        let hair: Int
        switch outfit.hair {
        case let h where h.contains("biond"): hair = 0xb18a50
        case let h where h.contains("ross"): hair = 0x873e24
        case let h where h.contains("ner"): hair = 0x211c1a
        case let h where h.contains("grig") || h.contains("bianc"): hair = 0xaca59c
        case let h where h.contains("chiar"): hair = 0x835630
        default: hair = 0x43291c
        }
        let iris: Int
        switch outfit.iris {
        case let c where c.contains("verd"): iris = 0x50684a
        case let c where c.contains("azzurr") || c.contains("blu"): iris = 0x537b95
        case let c where c.contains("grig"): iris = 0x717e86
        case let c where c.contains("nocciola"): iris = 0x896338
        default: iris = 0x543322
        }
        let leather = 0x633822, brass = 0xc49953, canvas = 0x9b6239, linen = 0xe3cba4
        studioColors = ["Pelle": skin, "Iris": iris, "Castano": hair, "Barba": hair]
        let coat = outfit.ids.contains(.coat)
        let cloth = coat ? canvas : linen
        let width: Float = outfit.female ? 0.39 : 0.44
        part(chest, [0, 0.27, 0], [width, 0.59, 0.28], cloth)
        part(chest, [0, 0.09, 0], [width * 0.83, 0.29, 0.25], cloth, box: true)
        part(chest, [0, 0.5, 0], [0.14, 0.21, 0.14], skin)
        part(chest, [0, 0.30, 0.135], [0.12, 0.40, 0.025], linen, box: true)
        for i in 0..<4 {
            part(chest, [0, 0.15 + Float(i) * 0.08, 0.152], [0.018, 0.018, 0.01], brass)
        }
        part(pivot, [0, 0.91, 0], [0.37, 0.24, 0.26], 0x3c4650)
        if outfit.ids.contains(.belt) {
            part(chest, [0, 0.035, 0], [0.4, 0.075, 0.29], leather, box: true)
            part(chest, [0, 0.035, 0.15], [0.105, 0.07, 0.018], brass, box: true)
            part(chest, [0, 0.035, 0.162], [0.069, 0.038, 0.01], leather, box: true)
        }
        keepSurface = true
        if outfit.ids.contains(.backpack) {
            part(chest, [0, 0.29, -0.215], [0.39, 0.46, 0.22], leather, box: true)
            part(chest, [0, 0.4, -0.33], [0.37, 0.16, 0.04], canvas, box: true)
            part(chest, [0, 0.33, -0.36], [0.065, 0.067, 0.02], brass, box: true)
            part(chest, [0, 0.56, -0.21], [0.53, 0.14, 0.15], 0x697053, box: true)
        }
        if outfit.ids.contains(.satchel) {
            part(chest, [0.22, -0.04, 0.06], [0.17, 0.21, 0.14], leather, box: true)
            part(chest, [0.22, 0, 0.136], [0.17, 0.1, 0.025], canvas, box: true)
            part(chest, [0.22, -0.03, 0.152], [0.028, 0.028, 0.015], brass)
            keepSurface = false
            part(chest, [0.01, 0.27, 0.166], [0.043, 0.59, 0.021], leather, box: true, tilt: 0.66)
        }
        keepSurface = false
        if outfit.ids.contains(.scarf) {
            part(chest, [0, 0.505, 0.035], [0.29, 0.105, 0.26], 0x9b3525)
            part(chest, [0.017, 0.486, 0.167], [0.099, 0.064, 0.062], 0x84311e, tilt: 0.32)
        }
        part(head, [0, 0.023, 0], [0.29, 0.346, 0.285], skin)
        part(head, [0, -0.045, 0.041], [0.23, 0.2, 0.199], skin)
        part(head, [0, 0.093, -0.039], [0.32, 0.27, 0.297], hair)
        part(head, [0, -0.012, 0.146], [0.046, 0.076, 0.048], skin)
        part(head, [0, -0.069, 0.137], [0.078, 0.009, 0.012], 0x763d30)
        if outfit.female {
            for i in 0..<7 {
                let t = Float(i)
                part(head, [0.11 + 0.012 * sin(t * 3), 0.04 - t * 0.051, -0.107],
                     [0.098 - t * 0.006, 0.11, 0.093], hair)
            }
        }
        if outfit.ids.contains(.hat) {
            let hat = joint(head, [0, 0.157, 0], "hat")
            part(hat, .zero, [0.565, 0.046, 0.49], 0x724427)
            part(hat, [0, 0.068, 0], [0.32, 0.154, 0.304], 0x81502e, box: true)
            part(hat, [0, 0.04, 0], [0.329, 0.04, 0.313], 0x39211a, box: true)
        }
        for side: Float in [-1, 1] {
            part(head, [side * 0.138, 0.005, 0], [0.043, 0.086, 0.053], skin)
            part(head, [side * 0.126, 0.085, -0.031], [0.062, 0.18, 0.178], hair)
            let eye = joint(head, [side * 0.055, 0.019, 0.131], "")
            eye.orientation = simd_quatf(angle: side * 0.34, axis: [0, 1, 0])
            eyes.append(eye)
            part(eye, .zero, [0.053, 0.022, 0.012], 0xded1b9)
            part(eye, [0, 0, 0.005], [0.022, 0.022, 0.007], iris)
            part(eye, [0, 0, 0.009], [0.011, 0.014, 0.003], 0x171311)
            part(eye, [-0.004, 0.004, 0.011], [0.004, 0.004, 0.002], 0xfff6df)
            part(head, [side * 0.054, 0.034, 0.133], [0.052, 0.011, 0.014], skin, tilt: side * 0.05)
            part(head, [side * 0.063, -0.017, 0.107], [0.088, 0.049, 0.049], skin)
            part(head, [side * 0.018, -0.033, 0.15], [0.021, 0.016, 0.02], skin)
            part(head, [side * 0.058, 0.057, 0.131], [0.067, 0.013, 0.016], hair, tilt: side * 0.13)
            part(chest, [side * 0.081, 0.422, 0.121], [0.072, 0.201, 0.04], cloth, box: true, tilt: -side * 0.38)
            if outfit.ids.contains(.backpack) {
                keepSurface = true
                part(chest, [side * 0.154, 0.334, 0.105], [0.047, 0.374, 0.055], leather, box: true)
                part(chest, [side * 0.154, 0.309, 0.137], [0.058, 0.044, 0.018], brass, box: true)
            }
            keepSurface = false
            let arm = joint(chest, [side * width * 0.505, 0.434, 0], side < 0 ? "arm0" : "arm1")
            arms.append(arm)
            part(arm, [0, -0.12, 0], [0.144, 0.376, 0.158], cloth)
            let elbow = joint(arm, [0, -0.275, 0], "")
            elbows.append(elbow)
            part(elbow, [0, -0.113, 0], [0.119, 0.309, 0.128], cloth)
            part(elbow, [0, -0.219, 0], [0.122, 0.059, 0.124], coat ? leather : 0xb9a682, box: true)
            part(elbow, [0, -0.302, 0], [0.096, 0.154, 0.105], skin)
            part(elbow, [-side * 0.043, -0.286, 0.035], [0.041, 0.083, 0.047], skin)
            let thigh = joint(pivot, [side * 0.105, 0.899, 0], "")
            legs.append(thigh)
            part(thigh, [0, -0.194, 0], [0.195, 0.51, 0.223], 0x414c56)
            let knee = joint(thigh, [0, -0.411, 0], "")
            knees.append(knee)
            part(knee, [0, -0.145, 0], [0.153, 0.405, 0.178], 0x3c4650)
            let boots = outfit.ids.contains(.boots)
            keepSurface = !boots
            part(knee, [0, -0.304, 0], [0.155, 0.276, 0.174], boots ? leather : 0x3c4650, box: true)
            if boots { part(knee, [0, -0.19, 0], [0.164, 0.046, 0.184], canvas, box: true) }
            part(knee, [0, -0.405, 0.055], [0.169, 0.125, 0.31], boots ? leather : 0x463c32, box: true)
            part(knee, [0, -0.46, 0.055], [0.175, 0.034, 0.317], 0x30231d, box: true)
            keepSurface = false
        }
    }

    func configure(_ next: FigurePose, reset: Int, reduced: Bool, active: Bool) {
        if self.reset != reset {
            self.reset = reset
            yaw = -0.18
            zoom = 1
            dragArm = nil
        }
        if pose != next { time = 0 }
        pose = next
        self.reduced = reduced
        if !active { stop() }
        else if link == nil {
            let display = CADisplayLink(target: self, selector: #selector(frame(_:)))
            display.preferredFramesPerSecond = 30
            display.add(to: .main, forMode: .common)
            link = display
        }
    }

    func stop() {
        link?.invalidate()
        link = nil
        previous = 0
    }

    private func region(_ gesture: UIGestureRecognizer) -> String {
        var node = view?.entity(at: gesture.location(in: view))
        while let current = node {
            if !current.name.isEmpty { return current.name }
            node = current.parent
        }
        return ""
    }

    @objc private func tap(_ gesture: UITapGestureRecognizer) {
        let next: FigurePose
        switch region(gesture) {
        case "hat": next = .hat
        case "head": next = .watch
        case "arm0", "arm1": next = .wave
        case "body": next = poses.first(where: { $0 != .hat }) ?? .bow
        default: next = .rest
        }
        choose(next == pose ? .rest : next)
    }

    @objc private func pan(_ gesture: UIPanGestureRecognizer) {
        if gesture.state == .began {
            let hit = region(gesture)
            dragArm = hit == "arm0" ? 0 : hit == "arm1" ? 1 : nil
            dragOffset = .zero
        }
        let delta = gesture.translation(in: view)
        gesture.setTranslation(.zero, in: view)
        if dragArm == nil {
            yaw += Float(delta.x) * 0.012
        } else {
            dragOffset += SIMD2(Float(delta.x), Float(delta.y)) * 0.016
        }
        if [.ended, .failed, .cancelled].contains(gesture.state) { dragArm = nil }
    }

    @objc private func pinch(_ gesture: UIPinchGestureRecognizer) {
        zoom = min(2.6, max(0.8, zoom * Float(gesture.scale)))
        gesture.scale = 1
    }

    // Risolve il triangolo spalla-gomito-mano nello spazio del busto.
    // La direzione esterna del gomito evita che l'avambraccio attraversi il torace.
    private func reach(_ index: Int, toward point: V, blend: Float) {
        let arm = arms[index]
        let delta = point - arm.position
        let distance = min(0.576, max(0.03, simd_length(delta)))
        let direction = simd_normalize(delta)
        let upper: Float = 0.275
        let lower: Float = 0.302
        let along = (upper * upper - lower * lower + distance * distance) / (2 * distance)
        let outward = V(index == 0 ? -1 : 1, -0.7, 0.55)
        let pole = simd_normalize(outward - direction * simd_dot(outward, direction))
        let elbow = direction * along + pole * sqrt(max(0, upper * upper - along * along))
        let down = V(0, -1, 0)
        let shoulder = simd_quatf(from: down, to: simd_normalize(elbow))
        let forearm = simd_quatf(from: down, to: simd_normalize(direction * distance - elbow))
        arm.orientation = simd_slerp(arm.orientation, shoulder, blend)
        let joint = elbows[index]
        joint.orientation = simd_slerp(joint.orientation, shoulder.inverse * forearm, blend)
    }

    @objc private func frame(_ display: CADisplayLink) {
        guard let view, view.bounds.width > 0 else { return }
        let dt = min(0.05, Float(display.timestamp - previous))
        previous = display.timestamp
        time += dt
        let t: Float = reduced ? 0.3 : time
        let blend: Float = reduced ? 1 : 1 - exp(-10 * dt)
        func turn(_ node: Entity, _ x: Float, _ y: Float, _ z: Float) {
            let target = simd_quatf(angle: y, axis: [0, 1, 0])
                * simd_quatf(angle: z, axis: [0, 0, 1])
                * simd_quatf(angle: x, axis: [1, 0, 0])
            node.orientation = simd_slerp(node.orientation, target, blend)
        }
        let aspect = Float(view.bounds.height / view.bounds.width)
        camera.position = [0, 1 + (zoom - 1) * 0.33, max(3.55, aspect * 2.05) / zoom]
        turn(pivot, 0, yaw, 0)
        let stride: Float = pose == .walk ? sin(t * 5) : 0
        let breath: Float = reduced ? 0 : sin(t * 2)
        chest.position.y = 0.91 + breath * 0.006 + abs(stride) * 0.012
        turn(chest, pose == .bow ? 0.55 : 0.015 * breath, stride * 0.12, breath * 0.012)
        turn(head, pose == .hat || pose == .bow ? 0.21 : -0.025 * breath,
             pose == .watch ? 0.58 * sin(t * 1.4) : 0.11 * sin(t * 0.83), 0)
        let blink = abs(t.truncatingRemainder(dividingBy: 4.3) - 4.14)
        for eye in eyes { eye.scale.y = reduced ? 1 : min(1, max(0.055, blink / 0.095)) }
        for i in 0..<2 {
            let side: Float = i == 0 ? -1 : 1
            var target: V?
            switch pose {
            case .wave where i == 0:
                target = [-0.39 + 0.095 * sin(t * 6), 0.79, 0.17]
            case .hat where i == 0:
                target = studioActive ? [-0.13, 0.817, 0.115] : [-0.16, 0.78, 0.19]
            case .watch where i == 0:
                target = studioActive ? [0.063 * sin(t * 1.4) - 0.04, 0.776, 0.13] : [0.19 * sin(t * 1.4) * 0.56 - 0.04, 0.756, 0.191]
            case .scarf where i == 0:
                target = [0.024, 0.46 + 0.025 * sin(t * 4), 0.208]
            case .bag:
                target = [side * 0.164, 0.364 + 0.036 * sin(t * 4), 0.163]
            case .belt:
                target = [side * 0.142, 0.055, 0.16]
            default: break
            }
            if dragArm == i {
                let lift = max(-2.8, min(0.5, dragOffset.y))
                let spread = max(-2, min(2, dragOffset.x + side * 0.17))
                turn(arms[i], lift, 0, spread)
                turn(elbows[i], -0.35, 0, 0)
            } else if let target {
                reach(i, toward: target, blend: blend)
            } else {
                turn(arms[i], 0.04 + stride * side * 0.39, 0, side * 0.13)
                turn(elbows[i], -0.19, 0, 0)
            }
            let swing = side * stride
            turn(legs[i], swing * 0.4, 0, side * 0.056)
            turn(knees[i], max(0, swing) * 0.4, 0, 0)
        }
        animateCloth(dt: dt)
    }
}

#Preview {
    CharacterStageView(character: PlayerCharacter(
        firstName: "John", lastName: "Morgan", gender: "male", origin: "northAmerica",
        country: "Stati Uniti", skinColor: "Medio-chiara", eyeColor: "Marrone",
        hairColor: "Castano scuro", attributes: [:], abilities: [:]
    ), objects: [])
}
