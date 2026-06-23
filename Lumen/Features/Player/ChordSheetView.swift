import SwiftUI

/// One line of the synchronized sheet: a section marker (optional), then a
/// wrapping row of syllables where each chord sits exactly above its word.
struct ChordSheetLine: View {
    let line: SongLine
    let isActiveLine: Bool
    let activeToken: Int
    let highlightWords: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let section = line.section {
                Text(section.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(Theme.Palette.accent)
                    .padding(.top, Theme.Space.sm)
            }

            FlowLayout(spacing: 0, lineSpacing: 8) {
                ForEach(Array(line.tokens.enumerated()), id: \.offset) { idx, token in
                    ChordSyllable(
                        token: token,
                        isActive: isActiveLine && highlightWords && idx == activeToken
                    )
                }
            }
            .padding(.horizontal, isActiveLine ? Theme.Space.sm : 0)
            .padding(.vertical, isActiveLine ? Theme.Space.sm : 4)
            .liveGlow(isActiveLine)
        }
    }
}

private struct ChordSyllable: View {
    let token: ChordToken
    let isActive: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(token.chord ?? " ")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(token.chord == nil ? .clear : (isActive ? Theme.Palette.accent : Theme.Palette.label.opacity(0.85)))
                .frame(height: 16, alignment: .leading)
            Text(token.lyric.isEmpty ? " " : token.lyric)
                .font(.system(size: 19, weight: .medium))
                .foregroundStyle(isActive ? Theme.Palette.label : Theme.Palette.secondary)
                .shadow(color: isActive ? Theme.Palette.label.opacity(0.25) : .clear, radius: 8)
                .fixedSize(horizontal: true, vertical: false)
        }
    }
}
