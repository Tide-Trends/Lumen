import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var model: AppModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Space.xl) {
                    nowPlayingHero
                    continueSection
                    librarySection
                }
                .padding(.horizontal, Theme.Space.lg)
                .padding(.top, Theme.Space.xs)
                .padding(.bottom, Theme.Space.xxl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.Palette.canvas.ignoresSafeArea())
            .navigationTitle("Home")
        }
    }

    // MARK: Now playing hero

    private var hero: Song { model.nowPlaying.featured }

    private var nowPlayingHero: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let track = model.nowPlaying.systemTrack {
                Label("Now playing · \(track.artist)", systemImage: "music.note")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.Palette.tertiary)
                    .padding(.bottom, 10)
            }

            VStack(alignment: .leading, spacing: Theme.Space.md) {
                HStack(spacing: Theme.Space.md) {
                    Artwork(colors: hero.artColors, monogram: hero.title.monogram, cornerRadius: 14)
                        .frame(width: 92, height: 92)
                        .shadow(color: hero.tint.opacity(0.35), radius: 16, y: 6)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(hero.title)
                            .font(.system(size: 26, weight: .bold))
                            .foregroundStyle(Theme.Palette.label)
                            .lineLimit(2)
                        Text(hero.artist)
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.Palette.secondary)
                    }
                    Spacer(minLength: 0)
                }

                HStack(spacing: 8) {
                    PillBadge(text: hero.service.shortTitle, systemImage: hero.service.symbol, tint: hero.service.tint)
                    PillBadge(text: hero.originalKey)
                    PillBadge(text: "\(Int(hero.bpm)) BPM")
                    if hero.isOfficial { PillBadge(text: "Official", systemImage: "checkmark.seal.fill", tint: hero.service.tint) }
                }

                Button {
                    HapticEngine.shared.select()
                    model.open(hero)
                } label: {
                    Label("Open Player", systemImage: "play.fill")
                }
                .buttonStyle(PrimaryButtonStyle(tint: hero.tint))
            }
            .padding(Theme.Space.lg)
            .glassSurface(
                Theme.GlassStyle.tinted(hero.tint.opacity(0.14)),
                in: RoundedRectangle(cornerRadius: Theme.Radius.xl, style: .continuous)
            )
        }
    }

    // MARK: Continue

    private var continueSection: some View {
        VStack(alignment: .leading, spacing: Theme.Space.md) {
            SectionHeader(title: "Recently Played")
            ScrollView(.horizontal) {
                GlassEffectContainer(spacing: Theme.Space.md) {
                    HStack(spacing: Theme.Space.md) {
                        ForEach(model.library.songs) { song in
                            Button { model.open(song) } label: { SongCard(song: song) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    // MARK: Library shortcut

    private var librarySection: some View {
        VStack(alignment: .leading, spacing: Theme.Space.md) {
            SectionHeader(title: "From Your Library") { model.selectedTab = .library }
            VStack(spacing: 0) {
                ForEach(model.library.songs.prefix(4)) { song in
                    Button { model.open(song) } label: { SongRow(song: song) }
                        .buttonStyle(.plain)
                    if song.id != model.library.songs.prefix(4).last?.id {
                        Divider().overlay(Theme.Palette.hairline).padding(.leading, 64)
                    }
                }
            }
            .glassCard(radius: Theme.Radius.md, padding: Theme.Space.sm)
        }
    }
}
