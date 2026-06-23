import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var model: AppModel
    @State private var index = 0
    @State private var instrument: Instrument = .acoustic
    @State private var connectService: MusicService?

    private let pageCount = 10

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $index) {
                welcome.tag(0)
                rig.tag(1)
                sound.tag(2)
                tuner.tag(3)
                connect.tag(4)
                librarySync.tag(5)
                performance.tag(6)
                handsFree.tag(7)
                spatial.tag(8)
                ready.tag(9)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: index)

            controls
        }
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .sheet(item: $connectService) { service in
            ConnectSheet(service: service, connections: model.connections)
        }
    }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: Theme.Space.md) {
            GlassEffectContainer(spacing: 6) {
                HStack(spacing: 6) {
                    ForEach(0..<pageCount, id: \.self) { i in
                        Capsule()
                            .fill(i == index ? Theme.Palette.label : Theme.Palette.quaternary)
                            .frame(width: i == index ? 22 : 6, height: 6)
                            .animation(.spring(response: 0.3), value: index)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassCapsule()
            }

            Button(index == pageCount - 1 ? "Start Playing" : "Continue") {
                HapticEngine.shared.select()
                if index == pageCount - 1 {
                    model.completeOnboarding(instrument: instrument)
                } else {
                    withAnimation { index += 1 }
                }
            }
            .buttonStyle(PrimaryButtonStyle())

            Button(index == pageCount - 1 ? " " : "Skip") {
                if index < pageCount - 1 { model.completeOnboarding(instrument: instrument) }
            }
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(index == pageCount - 1 ? .clear : Theme.Palette.secondary)
            .disabled(index == pageCount - 1)
        }
        .padding(.horizontal, Theme.Space.lg)
        .padding(.bottom, Theme.Space.lg)
    }

    // MARK: Pages

    private func scaffold<V: View>(title: String, subtitle: String, @ViewBuilder visual: () -> V) -> some View {
        VStack(spacing: Theme.Space.xl) {
            Spacer()
            visual()
            VStack(spacing: Theme.Space.sm) {
                Text(title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(Theme.Palette.label)
                    .multilineTextAlignment(.center)
                Text(subtitle)
                    .font(.system(size: 16))
                    .foregroundStyle(Theme.Palette.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
            Spacer()
        }
        .padding(.horizontal, Theme.Space.lg)
    }

    private var welcome: some View {
        VStack(spacing: Theme.Space.xl) {
            Spacer()
            GuitarOutline()
                .stroke(Theme.Palette.secondary, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .frame(width: 130, height: 240)
            VStack(spacing: Theme.Space.xs) {
                Text("Lumen")
                    .font(.system(size: 52, weight: .bold))
                    .foregroundStyle(Theme.Palette.label)
                Text("Practice, perfected.")
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.Palette.secondary)
            }
            Spacer()
        }
    }

    private var rig: some View {
        scaffold(title: "Your Rig", subtitle: "Pick the instrument you play most.") {
            GlassEffectContainer(spacing: 12) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    ForEach(Instrument.allCases) { item in
                        Button {
                            HapticEngine.shared.select()
                            instrument = item
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: item.symbol)
                                    .font(.system(size: 30, weight: .regular))
                                    .foregroundStyle(instrument == item ? Theme.Palette.accent : Theme.Palette.secondary)
                                Text(item.title)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Theme.Palette.label)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Theme.Space.lg)
                            .glassSurface(
                                instrument == item
                                    ? Theme.GlassStyle.tinted(Theme.Palette.accent.opacity(0.2))
                                    : Theme.GlassStyle.card,
                                in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous),
                                interactive: true
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                                    .strokeBorder(instrument == item ? Theme.Palette.accent : .clear, lineWidth: 1.5)
                            )
                        }
                    }
                }
            }
            .frame(maxWidth: 360)
        }
    }

    private var sound: some View {
        scaffold(title: "Sound Check", subtitle: "Lumen listens for tuning and hands-free scrolling.") {
            WaveformView()
                .frame(maxWidth: 320)
                .padding(Theme.Space.lg)
                .glassCard()
                .frame(maxWidth: 360)
        }
    }

    private var tuner: some View {
        scaffold(title: "Feel the Pitch", subtitle: "Haptics pulse when you're off and lock with a crisp click in tune.") {
            ZStack {
                Circle().strokeBorder(Theme.Palette.positive, lineWidth: 2)
                    .frame(width: 180, height: 180)
                    .shadow(color: Theme.Palette.positive.opacity(0.3), radius: 24)
                VStack(spacing: 4) {
                    Text("E").font(.system(size: 56, weight: .bold)).foregroundStyle(Theme.Palette.label)
                    Text("In tune").font(.system(size: 14)).foregroundStyle(Theme.Palette.positive)
                }
            }
        }
    }

    private var connect: some View {
        scaffold(title: "Connect Music", subtitle: "Link a service to import playlists and matching tabs.") {
            VStack(spacing: 10) {
                ForEach(MusicService.allCases) { service in
                    Button { connectService = service } label: {
                        HStack(spacing: 14) {
                            ServiceGlyph(service: service, size: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(service.title).font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.Palette.label)
                                Text(model.connections.isConnected(service) ? "Connected" : "Tap to connect")
                                    .font(.system(size: 13))
                                    .foregroundStyle(model.connections.isConnected(service) ? Theme.Palette.positive : Theme.Palette.secondary)
                            }
                            Spacer()
                            Image(systemName: model.connections.isConnected(service) ? "checkmark.circle.fill" : "chevron.right")
                                .foregroundStyle(model.connections.isConnected(service) ? Theme.Palette.positive : Theme.Palette.tertiary)
                        }
                        .padding(Theme.Space.md)
                        .glassSurface(
                            Theme.GlassStyle.tinted(service.tint.opacity(0.1)),
                            in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous),
                            interactive: true
                        )
                    }
                }
            }
            .frame(maxWidth: 360)
        }
    }

    private var librarySync: some View {
        scaffold(title: "Library Synced", subtitle: "Your playlists and tabs are cached for offline practice.") {
            SongStackView(colors: [
                [Color(hex: 0x3A2E80), Color(hex: 0x6E63FF)],
                [Color(hex: 0x0E5A2E), Color(hex: 0x1ED760)],
                [Color(hex: 0x7A2E00), Color(hex: 0xFF7A00)]
            ])
        }
    }

    private var performance: some View {
        scaffold(title: "Performance Hacks", subtitle: "Simplify hard voicings and capo to play any song easier.") {
            VStack(spacing: 14) {
                hackRow(label: "Original", chords: ["F#m", "Bm", "C#7"], tint: Theme.Palette.secondary)
                Image(systemName: "arrow.down").foregroundStyle(Theme.Palette.accent)
                hackRow(label: "Easy · Capo 2", chords: ["Em", "Am", "B7"], tint: Theme.Palette.positive)
            }
            .padding(Theme.Space.lg)
            .glassCard()
            .frame(maxWidth: 360)
        }
    }

    private func hackRow(label: String, chords: [String], tint: Color) -> some View {
        VStack(spacing: 8) {
            Text(label).font(.system(size: 12, weight: .semibold)).foregroundStyle(tint)
            HStack(spacing: 8) {
                ForEach(chords, id: \.self) { c in
                    Text(c)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Theme.Palette.label)
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Theme.Palette.fill, in: Capsule())
                }
            }
        }
    }

    private var handsFree: some View {
        scaffold(title: "Hands-Free", subtitle: "Lumen scrolls the sheet as you play — no taps needed.") {
            Image(systemName: "waveform")
                .font(.system(size: 56, weight: .regular))
                .foregroundStyle(Theme.Palette.accent)
                .frame(width: 160, height: 120)
                .glassCard()
        }
    }

    private var spatial: some View {
        scaffold(title: "Spatial Alignment", subtitle: "Align your guitar neck to overlay note guides with the camera.") {
            FretboardOverlayPreview()
                .frame(maxWidth: 340, maxHeight: 150)
        }
    }

    private var ready: some View {
        scaffold(title: "You're Ready", subtitle: "Everything's tuned up. Let's play.") {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 84))
                .foregroundStyle(Theme.Palette.positive)
                .shadow(color: Theme.Palette.positive.opacity(0.3), radius: 24)
        }
    }
}
