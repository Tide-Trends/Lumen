import SwiftUI
import Combine
import QuartzCore
#if canImport(AVFoundation)
import AVFoundation
#endif

/// "Feel the pitch" tuner. Captures the mic, estimates pitch via autocorrelation,
/// and maps it to the nearest note + cents. Haptics pulse while off and lock
/// with a crisp click when perfectly in tune.
final class TunerEngine: ObservableObject {
    @Published var isActive = false
    @Published var frequency: Double = 0
    @Published var noteName: String = "—"
    @Published var cents: Double = 0
    @Published var inTune = false
    @Published var hasSignal = false
    @Published var permissionDenied = false
    @Published var hapticsEnabled = true

    private let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    private var wasInTune = false
    private var lastPulse: CFTimeInterval = 0

    #if canImport(AVFoundation)
    private let engine = AVAudioEngine()
    #endif

    func start() {
        #if canImport(AVFoundation)
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                guard let self else { return }
                if granted {
                    self.permissionDenied = false
                    self.beginCapture()
                } else {
                    self.permissionDenied = true
                }
            }
        }
        #else
        isActive = true
        #endif
    }

    func stop() {
        #if canImport(AVFoundation)
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
        isActive = false
        hasSignal = false
    }

    #if canImport(AVFoundation)
    private func beginCapture() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: [])
            try session.setActive(true)
        } catch {
            // Non-fatal: keep the UI alive even if the session can't start.
        }

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0 else { isActive = true; return }
        let sampleRate = format.sampleRate

        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            let result = Self.analyze(buffer: buffer, sampleRate: sampleRate)
            DispatchQueue.main.async {
                self.apply(result)
            }
        }

        do {
            engine.prepare()
            try engine.start()
            isActive = true
        } catch {
            isActive = true
        }
    }

    private func apply(_ result: (freq: Double, signal: Bool)?) {
        guard let result, result.signal, result.freq > 0 else {
            hasSignal = false
            return
        }
        hasSignal = true
        frequency = result.freq

        let midi = 69 + 12 * log2(result.freq / 440.0)
        let nearest = (midi).rounded()
        let centsOff = (midi - nearest) * 100
        let idx = ((Int(nearest) % 12) + 12) % 12
        noteName = noteNames[idx]
        cents = centsOff

        let nowInTune = abs(centsOff) < 5
        inTune = nowInTune

        let now = CACurrentMediaTime()
        if hapticsEnabled {
            if nowInTune, !wasInTune {
                HapticEngine.shared.lock()
            } else if !nowInTune {
                // Pulse faster as we approach pitch.
                let cadence = 0.12 + min(abs(centsOff), 50) / 50 * 0.5
                if now - lastPulse > cadence {
                    lastPulse = now
                    HapticEngine.shared.pulse(intensity: 0.5)
                }
            }
        }
        wasInTune = nowInTune
    }

    /// Autocorrelation pitch estimate. Runs off the main thread.
    private static func analyze(buffer: AVAudioPCMBuffer, sampleRate: Double) -> (freq: Double, signal: Bool)? {
        guard let data = buffer.floatChannelData?[0] else { return nil }
        let n = Int(buffer.frameLength)
        guard n > 2048 else { return (0, false) }

        var rms: Float = 0
        for i in 0..<n { rms += data[i] * data[i] }
        rms = (rms / Float(n)).squareRoot()
        if rms < 0.01 { return (0, false) }

        let minFreq = 60.0
        let maxFreq = 1000.0
        let minLag = Int(sampleRate / maxFreq)
        let maxLag = min(n - 1, Int(sampleRate / minFreq))
        guard maxLag > minLag else { return (0, false) }

        var bestLag = -1
        var bestCorr: Float = 0
        for lag in minLag...maxLag {
            var sum: Float = 0
            var i = 0
            let limit = n - lag
            while i < limit {
                sum += data[i] * data[i + lag]
                i += 1
            }
            if sum > bestCorr {
                bestCorr = sum
                bestLag = lag
            }
        }
        guard bestLag > 0, bestCorr > 0 else { return (0, false) }
        return (sampleRate / Double(bestLag), true)
    }
    #endif
}
