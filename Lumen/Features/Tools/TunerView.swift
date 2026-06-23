import SwiftUI

struct TunerView: View {
    @StateObject private var tuner = TunerEngine()

    private var strings: [String] { Tuning.standard.strings }

    var body: some View {
        VStack(spacing: Theme.Space.xl) {
            Spacer()

            ZStack {
                Circle()
                    .strokeBorder(tuner.inTune ? Theme.Palette.positive : Theme.Palette.hairline, lineWidth: 2)
                    .frame(width: 220, height: 220)
                    .shadow(color: tuner.inTune ? Theme.Palette.positive.opacity(0.4) : .clear, radius: 28)
                Circle()
                    .frame(width: 200, height: 200)
                    .glassSurface(
                        tuner.inTune ? Theme.GlassStyle.tinted(Theme.Palette.positive.opacity(0.12)) : Theme.GlassStyle.card,
                        in: Circle()
                    )
                VStack(spacing: 4) {
                    Text(tuner.hasSignal ? tuner.noteName : "—")
                        .font(.system(size: 72, weight: .bold))
                        .foregroundStyle(Theme.Palette.label)
                        .contentTransition(.numericText())
                    Text(tuner.hasSignal ? "\(Int(tuner.frequency)) Hz" : "Play a string")
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.Palette.secondary)
                }
            }

            centsMeter

            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    ForEach(Array(strings.enumerated()), id: \.offset) { _, name in
                        let active = tuner.noteName == name && tuner.hasSignal
                        Text(name)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(active ? Theme.Palette.canvas : Theme.Palette.label)
                            .frame(width: 40, height: 40)
                            .background {
                                if active {
                                    Circle().fill(Theme.Palette.accent)
                                } else {
                                    Color.clear.glassEffect(Theme.GlassStyle.interactive, in: Circle())
                                }
                            }
                    }
                }
            }

            Spacer()

            if tuner.permissionDenied {
                Text("Microphone access is needed to tune. Enable it in Settings.")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.Palette.warning)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Space.lg)
            }

            Toggle(isOn: $tuner.hapticsEnabled) {
                Text("Haptic feedback").font(.system(size: 15)).foregroundStyle(Theme.Palette.label)
            }
            .tint(Theme.Palette.positive)
            .padding(.horizontal, Theme.Space.xl)

            Spacer()
        }
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Tuner")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { tuner.start() }
        .onDisappear { tuner.stop() }
    }

    private var centsMeter: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let clamped = max(-50, min(50, tuner.cents))
            let x = w / 2 + (clamped / 50) * (w / 2 - 12)
            ZStack {
                Rectangle().fill(Theme.Palette.fill).frame(height: 3)
                Rectangle().fill(Theme.Palette.quaternary).frame(width: 1, height: 16).position(x: w / 2, y: 8)
                Capsule()
                    .fill(tuner.inTune ? Theme.Palette.positive : Theme.Palette.accent)
                    .frame(width: 4, height: 28)
                    .position(x: tuner.hasSignal ? x : w / 2, y: 8)
                    .animation(.easeOut(duration: 0.12), value: tuner.cents)
            }
        }
        .frame(height: 28)
        .padding(.horizontal, Theme.Space.xl)
    }
}
