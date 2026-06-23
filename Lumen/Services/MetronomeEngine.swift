import SwiftUI
import Combine
#if canImport(AudioToolbox)
import AudioToolbox
#endif

/// Tactile-first metronome: deep accent on beat 1, snappier clicks on the
/// remaining beats. Audio is optional; haptics are the default timekeeper.
@MainActor
final class MetronomeEngine: ObservableObject {
    @Published var bpm: Double = 100
    @Published var beatsPerMeasure: Int = 4
    @Published var currentBeat: Int = 0
    @Published var isRunning = false
    @Published var hapticsEnabled = true
    @Published var soundEnabled = false

    private var timer: Timer?

    func toggle() { isRunning ? stop() : start() }

    func start() {
        stop(resetBeat: false)
        isRunning = true
        currentBeat = 0
        fire(initial: true)
        scheduleNext()
    }

    func stop(resetBeat: Bool = true) {
        isRunning = false
        timer?.invalidate()
        timer = nil
        if resetBeat { currentBeat = 0 }
    }

    func setBPM(_ value: Double) {
        bpm = min(max(value, 40), 240)
        if isRunning { start() }
    }

    private func scheduleNext() {
        let interval = 60.0 / max(bpm, 40)
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.fire() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func fire(initial: Bool = false) {
        if !initial {
            currentBeat = (currentBeat + 1) % max(beatsPerMeasure, 1)
        }
        let isAccent = currentBeat == 0
        if hapticsEnabled {
            isAccent ? HapticEngine.shared.accent() : HapticEngine.shared.tick()
        }
        #if canImport(AudioToolbox)
        if soundEnabled {
            AudioServicesPlaySystemSound(isAccent ? 1057 : 1103)
        }
        #endif
    }
}
