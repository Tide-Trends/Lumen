import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var model: AppModel
    @State private var query = ""

    private var results: [Song] {
        guard !query.isEmpty else { return [] }
        let q = query.lowercased()
        return model.library.songs.filter {
            $0.title.lowercased().contains(q) || $0.artist.lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.lg) {
                    if query.isEmpty {
                        SectionHeader(title: "Browse")
                        chordOfDay
                        SectionHeader(title: "Popular")
                        list(model.library.songs)
                    } else if results.isEmpty {
                        noResults
                    } else {
                        list(results)
                    }
                }
                .padding(.horizontal, Theme.Space.lg)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
            .navigationTitle("Search")
            .searchable(text: $query, prompt: "Songs, artists, tabs")
        }
    }

    private func list(_ songs: [Song]) -> some View {
        VStack(spacing: 2) {
            ForEach(songs) { song in
                Button { model.open(song) } label: { SongRow(song: song) }
                    .buttonStyle(.plain)
                if song.id != songs.last?.id { Divider().overlay(Theme.Palette.hairline) }
            }
        }
    }

    private var noResults: some View {
        VStack(spacing: Theme.Space.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Theme.Palette.tertiary)
            Text("No matches for “\(query)”")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Theme.Palette.secondary)
            Text("Lumen also checks backup tab sources when your services come up empty.")
                .font(.system(size: 13))
                .foregroundStyle(Theme.Palette.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Space.xxl)
    }

    private var chordOfDay: some View {
        GlassEffectContainer(spacing: Theme.Space.md) {
            HStack(spacing: Theme.Space.md) {
                ForEach(["Cmaj7", "Am7", "G/B", "Dsus4"], id: \.self) { chord in
                    ChordDiagramView(name: chord, shape: ChordLibrary.shape(for: chord), compact: true)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(Theme.Space.md)
            .glassCard()
        }
    }
}
