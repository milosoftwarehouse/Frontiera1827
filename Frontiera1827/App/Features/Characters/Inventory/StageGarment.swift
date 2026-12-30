import RealityKit
import UIKit
import Metal

/// Il tessuto viene simulato nello spazio della scena. Solo la cucitura segue
/// rigidamente il busto, così le estremità conservano inerzia durante le svolte.
struct GarmentGrid {
    typealias V = SIMD3<Float>

    struct Contact {
        let start: V
        let end: V
        let radius: Float

        func resolve(_ point: V) -> V {
            let axis = end - start
            let progress = simd_dot(point - start, axis) / max(0.000001, simd_length_squared(axis))
            let center = start + min(1, max(0, progress)) * axis
            let offset = point - center
            let squared = simd_length_squared(offset)
            guard squared < radius * radius else { return point }
            if squared < 0.0000001 { return center + V(0, 0, radius) }
            return center + offset * (radius / sqrt(squared))
        }
    }

    private struct Seam {
        let a: Int
        let b: Int
        let length: Float
        let stiffness: Float
    }

    private var seams: [Seam] = []
    private let columns: Int
    private let scarf: Bool
    private let pattern: [V]
    private var last: [V]
    private(set) var positions: [V]
    private(set) var indices: [UInt32] = []

    init(scarf: Bool, side: Float) {
        self.scarf = scarf
        let width = scarf ? 6 : 13
        columns = width
        let rows = scarf ? 10 : 12
        var points: [V] = []
        for row in 0..<rows {
            let v = Float(row) / Float(rows - 1)
            for column in 0..<width {
                let u = Float(column) / Float(width - 1)
                if scarf {
                    let x = (u - 0.5) * (0.105 - 0.06 * v) + 0.055 * v
                    points.append([x, 0.5 - 0.24 * v, 0.17 + 0.009 * sin(9 * u)])
                } else {
                    let angle = 0.54 + 2.61 * u
                    let fold = 0.016 * sin(23 * u) * v
                    let x = side * (0.212 + 0.074 * v + fold) * sin(angle)
                    let z = (0.175 + 0.055 * v + fold) * cos(angle)
                    points.append([x, 0.089 - v * (0.41 + 0.06 * u), z])
                }
            }
        }
        pattern = points
        positions = points
        last = points
        for row in 0..<rows {
            for column in 0..<width {
                let i = row * width + column
                func connect(_ j: Int, _ strength: Float) {
                    seams.append(Seam(a: i, b: j, length: simd_distance(points[i], points[j]), stiffness: strength))
                }
                if column > 0 { connect(i - 1, 1) }
                if row > 0 { connect(i - width, 1) }
                if column > 1 { connect(i - 2, scarf ? 0.18 : 0.47) }
                if row > 1 { connect(i - width * 2, scarf ? 0.15 : 0.42) }
                if row > 0 && column > 0 {
                    connect(i - width - 1, 0.64)
                    let a = UInt32(i - width - 1), b = UInt32(i - width)
                    let c = UInt32(i - 1), d = UInt32(i)
                    indices += side < 0 ? [a, b, c, b, d, c] : [a, c, b, b, c, d]
                }
                if row > 0 && column + 1 < width { connect(i - width + 1, 0.64) }
            }
        }
    }

    mutating func reset(_ transform: simd_float4x4) {
        positions = pattern.map { Self.world($0, transform) }
        last = positions
    }

    private static func world(_ point: V, _ transform: simd_float4x4) -> V {
        let p = transform * SIMD4<Float>(point, 1)
        return V(p.x, p.y, p.z)
    }

    // Passo fisso a 60 Hz. I vincoli diagonali limitano la deformazione di taglio.
    mutating func step(_ transform: simd_float4x4, contacts: [Contact], air: V) {
        for i in positions.indices {
            let goal = Self.world(pattern[i], transform)
            if i < columns {
                positions[i] = goal
                last[i] = goal
                continue
            }
            let point = positions[i]
            let velocity = (point - last[i]) * (scarf ? 0.954 : 0.915)
            let force = V(0, -9.81, 0) + air * (scarf ? 1 : 0.34)
            positions[i] += velocity + force / 3600 + (goal - point) * (scarf ? 0.009 : 0.028)
            last[i] = point
        }
        for pass in 0..<5 {
            for seam in seams {
                let delta = positions[seam.b] - positions[seam.a]
                let distance = max(0.000001, simd_length(delta))
                let correction = delta * (seam.stiffness * (1 - seam.length / distance))
                if seam.b < columns {
                    if seam.a >= columns { positions[seam.a] += correction }
                } else {
                    positions[seam.a] += correction * 0.5
                    positions[seam.b] -= correction * 0.5
                }
            }
            if pass == 2 || pass == 4 {
                for i in columns..<positions.count {
                    for contact in contacts { positions[i] = contact.resolve(positions[i]) }
                }
            }
        }
    }
}

@MainActor
final class StageGarment {
    typealias V = SIMD3<Float>
    private struct Vertex {
        var position: V
        var normal: V
    }

    private var grid: GarmentGrid
    private let mesh: LowLevelMesh
    private var normals: [V]
    private var previousTransform: simd_float4x4?
    private var remainder: Float = 0
    let scarf: Bool
    let model: ModelEntity

    init(scarf: Bool, side: Float, color: UIColor) throws {
        self.scarf = scarf
        let grid = GarmentGrid(scarf: scarf, side: side)
        self.grid = grid
        normals = Array(repeating: .zero, count: grid.positions.count)
        let descriptor = LowLevelMesh.Descriptor(
            vertexCapacity: grid.positions.count,
            vertexAttributes: [
                .init(semantic: .position, format: .float3, offset: 0),
                .init(semantic: .normal, format: .float3, offset: MemoryLayout<V>.stride)
            ],
            vertexLayouts: [.init(bufferIndex: 0, bufferStride: MemoryLayout<Vertex>.stride)],
            indexCapacity: grid.indices.count, indexType: .uint32
        )
        let mesh = try LowLevelMesh(descriptor: descriptor)
        self.mesh = mesh
        mesh.withUnsafeMutableIndices { bytes in
            grid.indices.withUnsafeBytes { bytes.copyMemory(from: $0) }
        }
        mesh.parts.replaceAll([.init(indexCount: grid.indices.count, topology: .triangle, materialIndex: 0,
                                     bounds: BoundingBox(min: [-1, 0, -1], max: [1, 2, 1]))])
        var material = PhysicallyBasedMaterial()
        material.baseColor = .init(tint: color)
        material.roughness = .init(floatLiteral: scarf ? 0.78 : 0.94)
        material.faceCulling = .none
        model = ModelEntity(mesh: try MeshResource(from: mesh), materials: [material])
    }

    func update(transform: simd_float4x4, contacts: [GarmentGrid.Contact], air: V, dt: Float, reduced: Bool) {
        if previousTransform == nil || reduced {
            grid.reset(transform)
            remainder = 0
        }
        let start = previousTransform ?? transform
        remainder += min(dt, 0.05)
        let steps = min(3, Int(remainder * 60))
        if steps > 0 {
            for i in 0..<steps {
                let fraction = Float(i + 1) / Float(steps)
                let interpolated = start + (transform - start) * fraction
                grid.step(interpolated, contacts: contacts, air: reduced ? .zero : air)
            }
            remainder = max(0, remainder - Float(steps) / 60)
            previousTransform = transform
        }
        for i in normals.indices { normals[i] = .zero }
        for i in stride(from: 0, to: grid.indices.count, by: 3) {
            let a = Int(grid.indices[i]), b = Int(grid.indices[i + 1]), c = Int(grid.indices[i + 2])
            let normal = simd_cross(grid.positions[b] - grid.positions[a], grid.positions[c] - grid.positions[a])
            normals[a] += normal
            normals[b] += normal
            normals[c] += normal
        }
        mesh.withUnsafeMutableBytes(bufferIndex: 0) { bytes in
            let vertices = bytes.bindMemory(to: Vertex.self)
            for i in normals.indices {
                let n = normals[i]
                let normal = simd_length_squared(n) > 1e-12 ? simd_normalize(n) : V(0, 0, 1)
                vertices[i] = Vertex(position: grid.positions[i], normal: normal)
            }
        }
    }
}
