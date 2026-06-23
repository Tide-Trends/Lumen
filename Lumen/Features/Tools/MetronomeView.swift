import SwiftUI

struct MetronomeView: View {
    @StateObject private var metro = MetronomeEngine()

    var body: some View {
        VStack(spacing: Theme.Space.xl) {
            Spacer()

            Text("\(Int(metro.bpm))")
                .font(.system(size: 92, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.Palette.label)
                .contentTransition(.numericText())
            Text("BPM").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.Palette.tertiary)

            HStack(spacing: 12) {
                ForEach(0..<metro.beatsPerMeasure, id: \.self) { beat in
                    Circle()
                        .fill(metro.isRunning && metro.currentBeat == beat ? (beat == 0 ? Theme.Palette.accent : Theme.Palette.label) : Theme.Palette.quaternary)
                        .frame(width: beat == 0 ? 18 : 13, height: beat == 0 ? 18 : 13)
                        .shadow(color: metro.isRunning && metro.currentBeat == beat ? Theme.Palette.accent.opacity(0.5) : .clear, radius: 8)
                        .animation(.easeOut(duration: 0.1), value: metro.currentBeat)
                }
            }
            .frame(height: 24)

            HStack(spacing: Theme.Space.lg) {
                Button { metro.setBPM(metro.bpm - 1) } label: { stepIcon("minus") }
                Button { metro.toggle() } label: {
                    Image(systemName: metro.isRunning ? "stop.fill" : "play.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Theme.Palette.canvas)
                        .frame(width: 76, height: 76)
                        .background(Theme.Palette.label, in: Circle())
                }
                Button { metro.setBPM(metro.bpm + 1) } label: { stepIcon("plus") }
            }

            Slider(value: Binding(get: { metro.bpm }, set: { metro.setBPM($0) }), in: 40...240, step: 1)
                .tint(Theme.Palette.accent)
                .padding(.horizontal, Theme.Space.xl)

            VStack(spacing: 0) {
                HStack {
                    Text("Time signature").font(.system(size: 15)).foregroundStyle(Theme.Palette.label)
                    Spacer()
                    Picker("", selection: $metro.beatsPerMeasure) {
                        ForEach([2, 3, 4, 6], id: \.self) { Text("\($0)/4").tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 180)
                }
                .padding(.vertical, 6)
                Divider().overlay(Theme.Palette.hairline)
                ToggleRow(title: "Haptic clicks", subtitle: "Deep accent on beat 1", isOn: $metro.hapticsEnabled)
                Divider().overlay(Theme.Palette.hairline)
                ToggleRow(title: "Audible click", subtitle: "Off for silent practice", isOn: $metro.soundEnabled)
            }
            .padding(.horizontal, Theme.Space.lg)

            Spacer()
        }
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Metronome")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { metro.stop() }
    }

    private func stepIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(Theme.Palette.label)
            .frame(width: 46, height: 46)
            .background(Theme.Palette.fill, in: Circle())
    }
}
