import SwiftUI

/// A wrapping horizontal layout. Used so each chord/lyric syllable stays a
/// single column — the chord always sits exactly above its syllable — while
/// lines wrap naturally to the available width.
struct FlowLayout: Layout {
    var spacing: CGFloat = 0
    var lineSpacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubviews.Element]] = [[]]
        var rowWidths: [CGFloat] = [0]
        var rowHeights: [CGFloat] = [0]

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            let needed = rowWidths[rows.count - 1] + (rowWidths[rows.count - 1] > 0 ? spacing : 0) + size.width
            if needed > maxWidth, rowWidths[rows.count - 1] > 0 {
                rows.append([view])
                rowWidths.append(size.width)
                rowHeights.append(size.height)
            } else {
                rows[rows.count - 1].append(view)
                rowWidths[rows.count - 1] = needed
                rowHeights[rows.count - 1] = max(rowHeights[rows.count - 1], size.height)
            }
        }

        let totalHeight = rowHeights.reduce(0, +) + CGFloat(max(rows.count - 1, 0)) * lineSpacing
        let totalWidth = rowWidths.max() ?? 0
        return CGSize(width: min(totalWidth, maxWidth), height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let maxWidth = bounds.width
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.minX + maxWidth, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
