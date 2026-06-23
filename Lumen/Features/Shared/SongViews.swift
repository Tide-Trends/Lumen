import SwiftUI

/// Compact card for horizontal carousels.
struct SongCard: View {
    let song: Song
    var width: CGFloat = 150

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Artwork(colors: song.artColors, monogram: song.title.monogram)
                .frame(width: width, height: width)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous)
                        .strokeBorder(Theme.Palette.hairline, lineWidth: 0.5)
                )
                .shadow(color: song.tint.opacity(0.25), radius: 12, y: 4)
            Text(song.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.Palette.label)
                .lineLimit(1)
            Text(song.artist)
                .font(.system(size: 13))
                .foregroundStyle(Theme.Palette.secondary)
                .lineLimit(1)
        }
        .frame(width: width)
    }
}

/// Full-width list row.
struct SongRow: View {
    let song: Song

    var body: some View {
        HStack(spacing: Theme.Space.md) {
            Artwork(colors: song.artColors, monogram: song.title.monogram, cornerRadius: 10)
                .frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 3) {
                Text(song.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.Palette.label)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(song.artist)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.Palette.secondary)
                        .lineLimit(1)
                    if song.isOfficial {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 11))
                            .foregroundStyle(song.service.tint)
                    }
                }
            }
            Spacer()
            Text(song.originalKey)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.Palette.tertiary)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .glassCapsule(Theme.GlassStyle.tinted(Theme.Palette.fillStrong))
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.Palette.quaternary)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
    }
}
