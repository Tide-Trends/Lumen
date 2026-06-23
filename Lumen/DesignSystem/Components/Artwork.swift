import SwiftUI

/// Generated album artwork. Avoids network images while staying crisp and
/// premium — a soft diagonal gradient with the title monogram.
struct Artwork: View {
    var colors: [Color]
    var monogram: String
    var cornerRadius: CGFloat = Theme.Radius.md
    var showsMonogram: Bool = true

    var body: some View {
        GeometryReader { geo in
            let dim = min(geo.size.width, geo.size.height)
            ZStack {
                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                LinearGradient(
                    colors: [Color.white.opacity(0.18), .clear],
                    startPoint: .top,
                    endPoint: .center
                )
                if showsMonogram {
                    Text(monogram)
                        .font(.system(size: dim * 0.34, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.92))
                        .shadow(color: .black.opacity(0.2), radius: 6, y: 2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 0.5)
            )
        }
    }
}

extension String {
    /// Two-letter monogram from a title.
    var monogram: String {
        let words = split(separator: " ").prefix(2)
        let letters = words.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}
