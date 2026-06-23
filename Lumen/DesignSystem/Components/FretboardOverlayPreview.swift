import SwiftUI

/// A stylized representation of the AR fretboard overlay: laser-thin string and
/// fret guides with note bubbles, the same visual language used over the live
/// camera feed.
struct FretboardOverlayPreview: View {
    /// Fret index → string index (0 = low E) for the highlighted shape.
    var shape: [(fret: Int, string: Int)] = [(1, 1), (2, 3), (2, 4), (0, 5)]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let strings = 6
            let frets = 5
            let dy = h / CGFloat(strings - 1)
            let dx = w / CGFloat(frets)

            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous)
                    .fill(Color.white.opacity(0.03))

                // Strings
                ForEach(0..<strings, id: \.self) { s in
                    Path { p in
                        let y = CGFloat(s) * dy
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: w, y: y))
                    }
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.75)
                }
                // Frets
                ForEach(0..<(frets + 1), id: \.self) { f in
                    Path { p in
                        let x = CGFloat(f) * dx
                        p.move(to: CGPoint(x: x, y: 0))
                        p.addLine(to: CGPoint(x: x, y: h))
                    }
                    .stroke(Color.white.opacity(0.18), lineWidth: 0.75)
                }
                // Note bubbles
                ForEach(Array(shape.enumerated()), id: \.offset) { _, note in
                    Circle()
                        .fill(Theme.Palette.accent)
                        .frame(width: 18, height: 18)
                        .shadow(color: Theme.Palette.accent.opacity(0.6), radius: 8)
                        .position(x: (CGFloat(note.fret) + 0.5) * dx,
                                  y: CGFloat(note.string) * dy)
                }
            }
        }
    }
}
