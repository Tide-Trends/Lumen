import SwiftUI

/// Renders a block of tab notation with crisp monospaced strings, scrolled
/// horizontally so wide passages never wrap awkwardly.
struct TabBlockView: View {
    let block: TabBlock

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let section = block.section {
                Text(section.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(Theme.Palette.accent)
            }

            ScrollView(.horizontal) {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Array(block.rows.enumerated()), id: \.offset) { _, row in
                        Text(row)
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.Palette.label.opacity(0.9))
                    }
                }
            }
            .scrollIndicators(.hidden)

            if let caption = block.caption {
                Text(caption)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.Palette.secondary)
            }
        }
        .padding(Theme.Space.md)
        .glassCard(radius: Theme.Radius.md, padding: Theme.Space.md)
    }
}
