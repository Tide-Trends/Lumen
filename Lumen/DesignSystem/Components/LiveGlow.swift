import SwiftUI

/// The iOS-Siri-style fluid edge glow used to mark the live/active line.
/// Contained to the element's border — never floods the screen.
struct LiveGlowBorder: ViewModifier {
    var active: Bool
    var radius: CGFloat = Theme.Radius.md
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Theme.Palette.fill.opacity(active ? 1 : 0))
            )
            .overlay {
                if active {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            AngularGradient(
                                gradient: Gradient(colors: Theme.Palette.glow + [Theme.Palette.glow[0]]),
                                center: .center,
                                angle: .degrees(Double(phase))
                            ),
                            lineWidth: 1.5
                        )
                        .shadow(color: Theme.Palette.glow[0].opacity(0.35), radius: 12)
                        .blur(radius: 0.2)
                }
            }
            .onAppear {
                if active { startAnimating() }
            }
            .onChange(of: active) { _, isActive in
                if isActive { startAnimating() }
            }
    }

    private func startAnimating() {
        phase = 0
        withAnimation(.linear(duration: 3.5).repeatForever(autoreverses: false)) {
            phase = 360
        }
    }
}

extension View {
    func liveGlow(_ active: Bool, radius: CGFloat = Theme.Radius.md) -> some View {
        modifier(LiveGlowBorder(active: active, radius: radius))
    }
}
