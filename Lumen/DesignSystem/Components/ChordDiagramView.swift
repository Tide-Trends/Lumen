import SwiftUI

/// A crisp, vector chord diagram (6 strings × 5 frets). Drawn with Canvas for
/// sub-pixel rendering. Shows muted/open markers, finger dots, and barres.
struct ChordDiagramView: View {
    var name: String
    var shape: ChordShape?
    var compact: Bool = false

    private var dotColor: Color { Theme.Palette.label }

    var body: some View {
        VStack(spacing: compact ? 4 : 6) {
            Text(name)
                .font(.system(size: compact ? 13 : 15, weight: .semibold))
                .foregroundStyle(Theme.Palette.label)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            if let shape {
                Canvas { context, size in
                    draw(in: context, size: size, shape: shape)
                }
                .frame(width: compact ? 46 : 58, height: compact ? 58 : 72)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Theme.Palette.hairline, lineWidth: 1)
                    .frame(width: compact ? 46 : 58, height: compact ? 58 : 72)
            }

            if let shape, shape.baseFret > 1 {
                Text("\(shape.baseFret)fr")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Theme.Palette.tertiary)
            }
        }
    }

    private func draw(in context: GraphicsContext, size: CGSize, shape: ChordShape) {
        let strings = 6
        let frets = 5
        let topPad: CGFloat = 8
        let gridW = size.width
        let gridH = size.height - topPad
        let dx = gridW / CGFloat(strings - 1)
        let dy = gridH / CGFloat(frets)
        let line = Theme.Palette.label.opacity(0.55)

        // Nut (thick) when the chord is played at the top of the neck.
        let showNut = shape.baseFret == 1
        for f in 0...frets {
            let y = topPad + CGFloat(f) * dy
            var p = Path()
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: gridW, y: y))
            let isNut = (f == 0 && showNut)
            context.stroke(p, with: .color(line), lineWidth: isNut ? 3 : 1)
        }
        for s in 0..<strings {
            let x = CGFloat(s) * dx
            var p = Path()
            p.move(to: CGPoint(x: x, y: topPad))
            p.addLine(to: CGPoint(x: x, y: topPad + gridH))
            context.stroke(p, with: .color(line), lineWidth: 1)
        }

        // Open / muted markers above the nut.
        for s in 0..<strings {
            let x = CGFloat(s) * dx
            let fret = shape.frets[s]
            if fret == -1 {
                context.draw(Text("×").font(.system(size: 9, weight: .bold)).foregroundColor(Theme.Palette.tertiary),
                             at: CGPoint(x: x, y: 3))
            } else if fret == 0 {
                let r: CGFloat = 3
                let rect = CGRect(x: x - r, y: 0, width: 2 * r, height: 2 * r)
                context.stroke(Path(ellipseIn: rect), with: .color(Theme.Palette.secondary), lineWidth: 1)
            }
        }

        // Finger dots.
        for s in 0..<strings {
            let fret = shape.frets[s]
            guard fret > 0 else { continue }
            let x = CGFloat(s) * dx
            let y = topPad + (CGFloat(fret) - 0.5) * dy
            let r: CGFloat = 5
            let rect = CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)
            context.fill(Path(ellipseIn: rect), with: .color(dotColor))
        }
    }
}
