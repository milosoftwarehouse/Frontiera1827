import AVFoundation

@MainActor
final class WidowLakeAudio {
    private var waves: AVAudioPlayer?
    private var bell: AVAudioPlayer?

    private func player(_ name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }

    func update(volume: Float, inside: Bool) {
        guard volume > 0 else { stop(); return }
        if waves == nil { waves = player("WidowLake") }
        waves?.numberOfLoops = -1
        waves?.volume = volume * (inside ? 0.16 : 0.52)
        if waves?.isPlaying == false { waves?.play() }
        bell?.volume = volume
    }

    func ring(volume: Float) {
        guard volume > 0 else { return }
        if bell == nil { bell = player("WidowBell") }
        bell?.volume = volume
        bell?.currentTime = 0
        bell?.play()
    }

    func stop() {
        waves?.stop()
        bell?.stop()
    }
}
