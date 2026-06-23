import SwiftUI
import Combine
import QuartzCore

/// Drives the synchronized teleprompter: a single timeline that advances the
/// active line and active syllable. Powers both Silent Play (glow + haptics)
/// and normal practice.
@MainActor
final class PlaybackEngine: ObservableObject {
    @Published var isPlaying = false
    @Published var currentLineIndex = 0
    @Published var currentTokenIndex = 0
    @Published var progress: Double = 0          // 0...1 of the whole song
    @Published var speed: Double = 1.0           // 0.5...1.5
    @Published var silentMode = false
    @Published var hapticGuide = true

    private struct Slot { let line: Int; let token: Int; let start: Double; let end: Double }

    private var slots: [Slot] = []
    private var lineStartTimes: [Int: Double] = [:]
    private var total: Double = 1
    private var elapsed: Double = 0
    private var timer: Timer?
    private var lastTick: CFTimeInterval = 0
    private var lastLineForHaptic = -1

    func load(_ song: Song) {
        stop()
        let spb = 60.0 / max(song.bpm, 30)
        var t = 0.0
        var built: [Slot] = []
        lineStartTimes = [:]
        for (li, line) in song.lines.enumerated() {
            lineStartTimes[li] = t
            let lineDuration = max(line.beats, 1) * spb
            let count = max(line.tokens.count, 1)
            let per = lineDuration / Double(count)
            for ti in 0..<count {
                built.append(Slot(line: li, token: ti, start: t, end: t + per))
                t += per
            }
        }
        slots = built
        total = max(t, 1)
        elapsed = 0
        progress = 0
        currentLineIndex = 0
        currentTokenIndex = 0
        lastLineForHaptic = -1
    }

    func toggle() { isPlaying ? pause() : play() }

    func play() {
        guard !slots.isEmpty else { return }
        if progress >= 1 { restart() }
        isPlaying = true
        lastTick = CACurrentMediaTime()
        HapticEngine.shared.prepare()
        let timer = Timer(timeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func pause() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    func stop() {
        pause()
        elapsed = 0
        progress = 0
        currentLineIndex = 0
        currentTokenIndex = 0
    }

    func restart() {
        elapsed = 0
        progress = 0
        currentLineIndex = 0
        currentTokenIndex = 0
        lastLineForHaptic = -1
    }

    func seek(toLine line: Int) {
        guard let start = lineStartTimes[line] else { return }
        elapsed = start
        progress = elapsed / total
        updateActive()
    }

    func nudge(seconds: Double) {
        elapsed = min(max(elapsed + seconds, 0), total)
        progress = elapsed / total
        updateActive()
    }

    private func tick() {
        let now = CACurrentMediaTime()
        let dt = (now - lastTick) * speed
        lastTick = now
        elapsed += dt
        if elapsed >= total {
            elapsed = total
            progress = 1
            updateActive()
            pause()
            return
        }
        progress = elapsed / total
        updateActive()
    }

    private func updateActive() {
        guard !slots.isEmpty else { return }
        // Binary search for the active slot.
        var lo = 0, hi = slots.count - 1, found = slots.count - 1
        while lo <= hi {
            let mid = (lo + hi) / 2
            if slots[mid].start <= elapsed {
                found = mid
                lo = mid + 1
            } else {
                hi = mid - 1
            }
        }
        let slot = slots[found]
        currentTokenIndex = slot.token
        if slot.line != currentLineIndex {
            currentLineIndex = slot.line
            if isPlaying, hapticGuide, slot.line != lastLineForHaptic {
                lastLineForHaptic = slot.line
                HapticEngine.shared.accent()
            }
        }
    }
}
