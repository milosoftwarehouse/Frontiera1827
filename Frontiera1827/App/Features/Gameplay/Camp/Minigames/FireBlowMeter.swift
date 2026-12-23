import AVFAudio
import Observation

/// Misura l’intensità del soffio al microfono durante l’accensione del fuoco.
@MainActor
@Observable
final class FireBlowMeter {
    private(set) var progress = 0.0
    private(set) var inputLevel = 0.0
    private(set) var isListening = false
    private(set) var isComplete = false
    private(set) var errorMessage: String?

    private let engine = AVAudioEngine()
    private var hasInputTap = false

    func start() async {
        guard !isListening, !isComplete else { return }
        errorMessage = nil

        guard await AVAudioApplication.requestRecordPermission() else {
            errorMessage = "Per soffiare sulla brace, abilita il microfono nelle Impostazioni di iPhone."
            return
        }

        guard !Task.isCancelled, !isListening, !isComplete else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playAndRecord,
                mode: .measurement,
                options: [.defaultToSpeaker, .mixWithOthers]
            )
            try session.setActive(true)

            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.channelCount > 0, format.sampleRate > 0 else {
                throw FireBlowMeterError.microphoneUnavailable
            }

            input.installTap(onBus: 0, bufferSize: 1_024, format: format) { [weak self] buffer, _ in
                guard let samples = buffer.floatChannelData?[0] else { return }
                let sampleCount = Int(buffer.frameLength)
                guard sampleCount > 0 else { return }

                var squaredSum = 0.0
                for index in 0..<sampleCount {
                    let sample = Double(samples[index])
                    squaredSum += sample * sample
                }
                let level = (squaredSum / Double(sampleCount)).squareRoot()

                Task { @MainActor [weak self] in
                    self?.consumeMicrophoneLevel(level)
                }
            }
            hasInputTap = true
            engine.prepare()
            try engine.start()
            isListening = true
        } catch {
            stopAudioCapture()
            errorMessage = "Non riesco ad attivare il microfono. Controlla che sia disponibile e riprova."
        }
    }

    func stop() {
        guard isListening || hasInputTap else { return }
        stopAudioCapture()
        isListening = false
    }

    private func consumeMicrophoneLevel(_ level: Double) {
        guard isListening, !isComplete else { return }

        inputLevel = min(level / 0.12, 1)
        if level >= 0.035 {
            progress = min(progress + 0.008, 1)
            if progress >= 1 {
                isComplete = true
                stop()
            }
        } else {
            progress = max(progress - 0.0008, 0)
        }
    }

    private func stopAudioCapture() {
        if hasInputTap {
            engine.inputNode.removeTap(onBus: 0)
            hasInputTap = false
        }
        engine.stop()
        try? AVAudioSession.sharedInstance().setCategory(
            .ambient,
            mode: .default,
            options: [.mixWithOthers]
        )
        try? AVAudioSession.sharedInstance().setActive(true)
    }
}

private enum FireBlowMeterError: Error {
    case microphoneUnavailable
}
