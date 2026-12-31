import AVFoundation
import Foundation

/// Un ciclo di quattro appoggi al passo, con risonanza diversa per terreno.
@MainActor
final class TrailHoofbeats {
    private var player: AVAudioPlayer?
    private var hardSurface: Bool?
    private static let cycleDuration = 4.0 / 3.0
    private static let softSound = render(hard: false)
    private static let hardSound = render(hard: true)

    func stop() {
        player?.stop()
        player = nil
    }

    func synchronize(on landscape: TrailLandscape?, rapid: Bool, volume: Double) {
        guard let landscape, volume > 0 else {
            stop()
            return
        }
        let hard = landscape == .bridge || landscape == .pass || landscape == .canyon
        if hardSurface != hard || player?.isPlaying != true {
            // Conserva la cadenza al cambio di fondo, riparti sul primo appoggio dopo una pausa.
            let phase = player?.currentTime ?? 0
            let data = hard ? Self.hardSound : Self.softSound
            stop()
            player = try? AVAudioPlayer(data: data)
            hardSurface = hard
            player?.numberOfLoops = -1
            player?.enableRate = true
            player?.prepareToPlay()
            player?.currentTime = phase
        }
        player?.volume = Float(volume) * 0.38
        player?.rate = rapid ? 1.5 : 1
        if player?.isPlaying != true { player?.play() }
    }

    private static func render(hard: Bool) -> Data {
        let rate = 22050
        let frames = Int(Double(rate) * cycleDuration)
        var pcm = [Double](repeating: 0, count: frames)
        var seed: UInt32 = 1827
        let onsets = [0.0, 0.30, 0.67, 0.97]
        for (index, onset) in onsets.enumerated() {
            let start = Int(onset * Double(rate))
            let pitch = (hard ? 143.0 : 98.0) + Double(index % 4) * 7
            var low = 0.0
            for offset in 0..<(rate / 4) {
                let t = Double(offset) / Double(rate)
                seed = 1664525 &* seed &+ 1013904223
                low += (Double(seed) / Double(UInt32.max) * 2 - 1 - low) * 0.35
                let attack = low * exp(-t * (hard ? 100 : 55))
                let body = sin(2 * .pi * pitch * t) * exp(-t * 35)
                let ring = sin(2 * .pi * pitch * 3.1 * t) * exp(-t * 60)
                let amplitude = index.isMultiple(of: 2) ? 0.75 : 0.55
                pcm[start + offset] = amplitude * (attack + body * 0.5 + ring * (hard ? 0.35 : 0.09))
            }
        }
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: "RIFF".utf8)
        append(UInt32(36 + frames * 2))
        data.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(UInt32(rate))
        append(UInt32(rate * 2))
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: "data".utf8)
        append(UInt32(frames * 2))
        for sample in pcm { append(Int16(max(-1, min(1, sample)) * 24000)) }
        return data
    }
}
