import AVFoundation
import Foundation

/// Genera i segnali sonori che accompagnano la battuta di caccia.
@MainActor
final class HuntingSounds {
    enum Cue { case shot, rustle, step, wood }
    private var players: [Cue: AVAudioPlayer] = [:]

    func play(_ cue: Cue, settings: GameSettings) {
        guard settings.soundEffectsEnabled, settings.soundEffectsVolume > 0 else { return }
        if players[cue] == nil {
            players[cue] = try? AVAudioPlayer(data: waveform(cue))
        }
        guard let player = players[cue] else { return }
        player.volume = Float(settings.soundEffectsVolume)
        player.currentTime = 0
        player.play()
    }

    // Sintesi mono PCM. Un breve impulso, un corpo grave e un eco per lo sparo.
    private func waveform(_ cue: Cue) -> Data {
        let rate = 22050
        let count = cue == .shot ? rate : rate / 3
        var data = Data()
        func append<T: FixedWidthInteger>(_ number: T) {
            withUnsafeBytes(of: number.littleEndian) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: "RIFF".utf8)
        append(UInt32(36 + count * 2))
        data.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(UInt32(rate))
        append(UInt32(rate * 2))
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: "data".utf8)
        append(UInt32(count * 2))
        var low = 0.0
        var seed: UInt32 = 1827
        for i in 0..<count {
            seed = 1664525 &* seed &+ 1013904223
            let noise = Double(seed) / Double(UInt32.max) * 2 - 1
            low += (noise - low) * 0.17
            let t = Double(i) / Double(rate)
            let sample: Double
            switch cue {
            case .shot:
                let echo = max(0, t - 0.18)
                let tail = echo > 0 ? 0.34 * exp(-echo * 6) : 0
                let bass = 0.48 * sin(490 * t + 5 * sin(26 * t)) * exp(-t * 15)
                sample = noise * 0.65 * exp(-t * 46) + low * (exp(-t * 8) + tail) + bass
            case .rustle:
                let flutter = 0.5 + 0.5 * sin(54 * t)
                sample = (noise - low) * flutter * sin(t * 3 * .pi) * 0.12
            case .wood:
                // Attacco secco della lama e breve risonanza del legno.
                let impact = noise * 0.64 * exp(-t * 95)
                let ring = sin(1120 * t) + 0.45 * sin(2380 * t)
                sample = impact + ring * 0.48 * exp(-t * 24) + low * exp(-t * 12)
            case .step:
                sample = (low + 0.15 * sin(380 * t)) * exp(-t * 23) * 0.55
            }
            append(Int16(max(-1, min(1, sample)) * 26000))
        }
        return data
    }
}
