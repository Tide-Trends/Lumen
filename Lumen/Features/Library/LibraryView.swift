import SwiftUI

struct LibraryView: View {
    @EnvironmentObject private var model: AppModel
    @State private var connectService: MusicService?

    private var connectedAny: Bool { !model.connections.connected.isEmpty }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.xl) {
                    services
                    if connectedAny {
                        playlists
                        songs
                    } else {
                        emptyState
                    }
                }
                .padding(.horizontal, Theme.Space.lg)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
            .navigationTitle("Library")
            .sheet(item: $connectService) { service in
                ConnectSheet(service: service, connections: model.connections)
            }
        }
    }

    private var services: some View {
        ScrollView(.horizontal) {
            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    ForEach(MusicService.allCases) { service in
                        Button { connectService = service } label: {
                            HStack(spacing: 8) {
                                Image(systemName: service.symbol).font(.system(size: 13, weight: .bold))
                                Text(service.shortTitle).font(.system(size: 13, weight: .semibold))
                                Image(systemName: model.connections.isConnected(service) ? "checkmark.circle.fill" : "plus.circle")
                                    .font(.system(size: 13))
                            }
                            .foregroundStyle(model.connections.isConnected(service) ? service.tint : Theme.Palette.secondary)
                            .padding(.horizontal, 14).padding(.vertical, 10)
                            .glassCapsule(
                                model.connections.isConnected(service)
                                    ? Theme.GlassStyle.tinted(service.tint.opacity(0.15))
                                    : Theme.GlassStyle.card,
                                interactive: true
                            )
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
        .scrollIndicators(.hidden)
    }

    private var emptyState: some View {
        VStack(spacing: Theme.Space.md) {
            Image(systemName: "square.stack.3d.up.slash")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Theme.Palette.tertiary)
            Text("No music linked yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Theme.Palette.label)
            Text("Connect a service to import your playlists and matching tabs.")
                .font(.system(size: 14))
                .foregroundStyle(Theme.Palette.secondary)
                .multilineTextAlignment(.center)
            Button("Connect a Service") { connectService = .appleMusic }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, Theme.Space.xs)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Space.xxl)
    }

    private var playlists: some View {
        VStack(alignment: .leading, spacing: Theme.Space.md) {
            SectionHeader(title: "Playlists")
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Space.md) {
                    ForEach(model.connections.importedPlaylists) { playlist in
                        NavigationLink {
                            PlaylistDetailView(playlist: playlist)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Artwork(colors: playlist.artColors, monogram: playlist.name.monogram, showsMonogram: false)
                                    .frame(width: 150, height: 150)
                                    .overlay(alignment: .bottomLeading) {
                                        Image(systemName: playlist.service.symbol)
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundStyle(.white)
                                            .padding(8)
                                    }
                                Text(playlist.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(Theme.Palette.label).lineLimit(1)
                                Text("\(playlist.songIDs.count) songs")
                                    .font(.system(size: 13)).foregroundStyle(Theme.Palette.secondary)
                            }
                            .frame(width: 150)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private var songs: some View {
        VStack(alignment: .leading, spacing: Theme.Space.md) {
            SectionHeader(title: "Songs")
            VStack(spacing: 2) {
                ForEach(model.library.songs) { song in
                    Button { model.open(song) } label: { SongRow(song: song) }
                        .buttonStyle(.plain)
                    if song.id != model.library.songs.last?.id {
                        Divider().overlay(Theme.Palette.hairline)
                    }
                }
            }
        }
    }
}

struct PlaylistDetailView: View {
    let playlist: Playlist
    @EnvironmentObject private var model: AppModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Space.lg) {
                HStack(spacing: Theme.Space.md) {
                    Artwork(colors: playlist.artColors, monogram: playlist.name.monogram, showsMonogram: false)
                        .frame(width: 96, height: 96)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(playlist.name).font(.system(size: 24, weight: .bold)).foregroundStyle(Theme.Palette.label)
                        PillBadge(text: playlist.service.shortTitle, systemImage: playlist.service.symbol, tint: playlist.service.tint)
                    }
                    Spacer()
                }
                VStack(spacing: 2) {
                    ForEach(model.library.songs(in: playlist)) { song in
                        Button { model.open(song) } label: { SongRow(song: song) }
                            .buttonStyle(.plain)
                        Divider().overlay(Theme.Palette.hairline)
                    }
                }
            }
            .padding(Theme.Space.lg)
        }
        .scrollIndicators(.hidden)
        .background(Theme.Palette.canvas.ignoresSafeArea())
        .navigationTitle(playlist.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
