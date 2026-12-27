import AVFoundation
import Foundation

/// Un ciclo di quattro appoggi al passo, con risonanza diversa per terreno.
@MainActor
final class TrailHoofbeats {
    private var player: AVAudioPlayer?

    func stop() {
        player?.stop()
        player = nil
    }

    func update(on landscape: TrailLandscape, phase: TimeInterval, settings: GameSettings) {
        guard settings.soundEffectsEnabled, settings.soundEffectsVolume > 0 else {
            stop()
            return
        }
        guard player?.isPlaying == true else {
            play(on: landscape, phase: phase, settings: settings)
            return
        }
        player?.volume = Float(settings.soundEffectsVolume) * 0.38
    }

    func play(on landscape: TrailLandscape, phase: TimeInterval = 0, settings: GameSettings) {
        stop()
        guard settings.soundEffectsEnabled, settings.soundEffectsVolume > 0 else { return }
        let rate = 22050
        let cycleDuration = 7.0
        let frames = Int(Double(rate) * cycleDuration)
        let hard = landscape == .bridge || landscape == .pass || landscape == .canyon
        var pcm = [Double](repeating: 0, count: frames)
        var seed: UInt32 = 1827
        let onsets = (0..<21).map { Double($0) * cycleDuration / 21 }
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
        player = try? AVAudioPlayer(data: data)
        player?.numberOfLoops = -1
        player?.volume = Float(settings.soundEffectsVolume) * 0.38
        player?.prepareToPlay()
        player?.currentTime = phase.truncatingRemainder(dividingBy: cycleDuration)
        player?.play()
    }
}
