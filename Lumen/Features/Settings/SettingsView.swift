import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @State private var connectService: MusicService?
    @AppStorage("lumen.hapticsEnabled") private var hapticsEnabled = true

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.lg) {
                    servicesSection
                    practiceSection
                    devicesSection
                    aboutSection
                }
                .padding(.horizontal, Theme.Space.lg)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
            .navigationTitle("Settings")
            .sheet(item: $connectService) { service in
                ConnectSheet(service: service, connections: model.connections)
            }
            .onChange(of: hapticsEnabled) { _, value in HapticEngine.shared.enabled = value }
            .onAppear { HapticEngine.shared.enabled = hapticsEnabled }
        }
    }

    private func group<V: View>(_ title: String, @ViewBuilder content: () -> V) -> some View {
        VStack(alignment: .leading, spacing: Theme.Space.sm) {
            Text(title.uppercased())
                .font(.system(size: 12, weight: .bold)).tracking(0.6)
                .foregroundStyle(Theme.Palette.tertiary)
            VStack(spacing: 0) { content() }
                .padding(.horizontal, Theme.Space.md)
                .glassCard(radius: Theme.Radius.md, padding: 0)
        }
    }

    private var servicesSection: some View {
        group("Connected Services") {
            ForEach(Array(MusicService.allCases.enumerated()), id: \.offset) { idx, service in
                HStack(spacing: Theme.Space.md) {
                    ServiceGlyph(service: service, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(service.title).font(.system(size: 16, weight: .medium)).foregroundStyle(Theme.Palette.label)
                        Text(model.connections.isConnected(service) ? "Connected" : "Not connected")
                            .font(.system(size: 13))
                            .foregroundStyle(model.connections.isConnected(service) ? Theme.Palette.positive : Theme.Palette.secondary)
                    }
                    Spacer()
                    if model.connections.isConnected(service) {
                        Button("Disconnect") { model.connections.disconnect(service) }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.Palette.warning)
                    } else {
                        Button("Connect") { connectService = service }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.Palette.accent)
                    }
                }
                .padding(.vertical, 12)
                if idx < MusicService.allCases.count - 1 { Divider().overlay(Theme.Palette.hairline) }
            }
        }
    }

    private var practiceSection: some View {
        group("Practice") {
            HStack {
                Text("Primary instrument").font(.system(size: 16)).foregroundStyle(Theme.Palette.label)
                Spacer()
                Picker("", selection: Binding(get: { model.instrument }, set: { model.instrument = $0 })) {
                    ForEach(Instrument.allCases) { Text($0.title).tag($0) }
                }
                .tint(Theme.Palette.secondary)
            }
            .padding(.vertical, 6)
            Divider().overlay(Theme.Palette.hairline)
            ToggleRow(title: "Haptics", subtitle: "Tuner, metronome, and timing cues", isOn: $hapticsEnabled)
        }
    }

    private var devicesSection: some View {
        group("Devices") {
            row(icon: "applewatch", title: "Apple Watch", detail: "Metronome relay paired", tint: Theme.Palette.label)
            Divider().overlay(Theme.Palette.hairline)
            row(icon: "camera.viewfinder", title: "AR Neck Alignment", detail: "Calibrated", tint: Theme.Palette.label)
            Divider().overlay(Theme.Palette.hairline)
            row(icon: "waveform", title: "Hands-Free Scroll", detail: "Acoustic", tint: Theme.Palette.label)
        }
    }

    private var aboutSection: some View {
        group("About") {
            HStack {
                Text("Version").font(.system(size: 16)).foregroundStyle(Theme.Palette.label)
                Spacer()
                Text("1.0").font(.system(size: 15)).foregroundStyle(Theme.Palette.secondary)
            }
            .padding(.vertical, 12)
            Divider().overlay(Theme.Palette.hairline)
            Button { model.resetOnboarding() } label: {
                HStack {
                    Text("Replay Onboarding").font(.system(size: 16)).foregroundStyle(Theme.Palette.accent)
                    Spacer()
                    Image(systemName: "arrow.counterclockwise").font(.system(size: 14)).foregroundStyle(Theme.Palette.accent)
                }
                .padding(.vertical, 12)
            }
        }
    }

    private func row(icon: String, title: String, detail: String, tint: Color) -> some View {
        HStack(spacing: Theme.Space.md) {
            Image(systemName: icon).font(.system(size: 18)).foregroundStyle(tint).frame(width: 26)
            Text(title).font(.system(size: 16)).foregroundStyle(Theme.Palette.label)
            Spacer()
            Text(detail).font(.system(size: 14)).foregroundStyle(Theme.Palette.secondary)
        }
        .padding(.vertical, 12)
    }
}
