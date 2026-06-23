import SwiftUI

struct ToolsView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.md) {
                    NavigationLink { TunerView() } label: {
                        ToolCard(title: "Tuner", subtitle: "Feel the pitch", systemImage: "tuningfork", tint: Theme.Palette.positive)
                    }.buttonStyle(.plain)

                    NavigationLink { MetronomeView() } label: {
                        ToolCard(title: "Metronome", subtitle: "Tactile timekeeper", systemImage: "metronome.fill", tint: Theme.Palette.accent)
                    }.buttonStyle(.plain)

                    NavigationLink { ChordDictionaryView() } label: {
                        ToolCard(title: "Chord Library", subtitle: "Voicings & shapes", systemImage: "guitars.fill", tint: Theme.Palette.warning)
                    }.buttonStyle(.plain)
                }
                .padding(.horizontal, Theme.Space.lg)
                .padding(.top, Theme.Space.xs)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
            .navigationTitle("Tools")
        }
    }
}

private struct ToolCard: View {
    var title: String
    var subtitle: String
    var systemImage: String
    var tint: Color

    var body: some View {
        HStack(spacing: Theme.Space.md) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(tint.opacity(0.16))
                .frame(width: 54, height: 54)
                .overlay(Image(systemName: systemImage).font(.system(size: 22, weight: .semibold)).foregroundStyle(tint))
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 18, weight: .semibold)).foregroundStyle(Theme.Palette.label)
                Text(subtitle).font(.system(size: 14)).foregroundStyle(Theme.Palette.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.Palette.quaternary)
        }
        .padding(Theme.Space.md)
        .glassCard(padding: Theme.Space.md, interactive: true)
    }
}

struct ChordDictionaryView: View {
    private let chords = ["G", "C", "D", "Em", "Am", "Em7", "Cmaj7", "Am7", "Dm7", "G7",
                          "F", "A", "E", "Bm", "Cadd9", "Dsus4", "A7sus4", "Fmaj7"]
    private let columns = [GridItem(.adaptive(minimum: 88), spacing: 16)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 20) {
                ForEach(chords, id: \.self) { chord in
                    ChordDiagramView(name: chord, shape: ChordLibrary.shape(for: chord))
                        .padding(Theme.Space.sm)
                        .glassCard(padding: Theme.Space.sm)
                }
            }
            .padding(Theme.Space.lg)
        }
        .scrollIndicators(.hidden)
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .navigationTitle("Chord Library")
        .navigationBarTitleDisplayMode(.inline)
    }
}
