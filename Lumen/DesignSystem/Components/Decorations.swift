import SwiftUI

/// A single elegant acoustic guitar body outline, drawn as a vector.
struct GuitarOutline: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width
        let h = rect.height
        let cx = rect.midX

        // Body: two stacked lobes (upper + lower bout).
        let topY = h * 0.30
        let waistY = h * 0.56
        let bottomY = h * 0.96
        let upperWidth = w * 0.30
        let lowerWidth = w * 0.42
        let waistWidth = w * 0.24

        p.move(to: CGPoint(x: cx, y: topY))
        // Right side down to waist
        p.addCurve(to: CGPoint(x: cx + waistWidth, y: waistY),
                   control1: CGPoint(x: cx + upperWidth, y: topY + h * 0.02),
                   control2: CGPoint(x: cx + waistWidth + w * 0.06, y: waistY - h * 0.06))
        // Waist to bottom
        p.addCurve(to: CGPoint(x: cx, y: bottomY),
                   control1: CGPoint(x: cx + waistWidth + w * 0.08, y: waistY + h * 0.10),
                   control2: CGPoint(x: cx + lowerWidth, y: bottomY))
        // Bottom to left waist (mirror)
        p.addCurve(to: CGPoint(x: cx - waistWidth, y: waistY),
                   control1: CGPoint(x: cx - lowerWidth, y: bottomY),
                   control2: CGPoint(x: cx - waistWidth - w * 0.08, y: waistY + h * 0.10))
        // Left waist to top
        p.addCurve(to: CGPoint(x: cx, y: topY),
                   control1: CGPoint(x: cx - waistWidth - w * 0.06, y: waistY - h * 0.06),
                   control2: CGPoint(x: cx - upperWidth, y: topY + h * 0.02))

        // Neck
        let neckW = w * 0.07
        p.addRect(CGRect(x: cx - neckW / 2, y: h * 0.06, width: neckW, height: topY - h * 0.06))
        // Headstock
        p.addRoundedRect(in: CGRect(x: cx - neckW * 0.9, y: h * 0.01, width: neckW * 1.8, height: h * 0.06),
                         cornerSize: CGSize(width: 3, height: 3))
        return p
    }
}

/// A refined animated waveform used during mic calibration.
struct WaveformView: View {
    var color: Color = Theme.Palette.accent
    var barCount: Int = 28
    @State private var phase: CGFloat = 0

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            HStack(alignment: .center, spacing: 4) {
                ForEach(0..<barCount, id: \.self) { i in
                    let seed = Double(i) * 0.5
                    let amp = (sin(t * 3 + seed) + 1) / 2
                    let height = 8 + amp * 46
                    Capsule()
                        .fill(color.opacity(0.55 + amp * 0.45))
                        .frame(width: 4, height: height)
                }
            }
        }
        .frame(height: 64)
    }
}

/// A small stack of cards that fan in — used for the "library sync" beat.
struct SongStackView: View {
    var colors: [[Color]]
    @State private var appeared = false

    var body: some View {
        ZStack {
            ForEach(Array(colors.enumerated()), id: \.offset) { index, palette in
                Artwork(colors: palette, monogram: "", showsMonogram: false)
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(appeared ? Double(index - 1) * 9 : 0))
                    .offset(x: appeared ? CGFloat(index - 1) * 46 : 0,
                            y: CGFloat(index) * -4)
                    .shadow(color: .black.opacity(0.4), radius: 16, y: 8)
            }
        }
        .frame(height: 160)
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.2)) { appeared = true }
        }
    }
}
