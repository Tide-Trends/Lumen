import SwiftUI

/// Lumen design system. The base chrome stays constant across every song;
/// only a very faint per-song tint is allowed, and only in small surfaces.
enum Theme {

    // MARK: Color

    enum Palette {
        /// True near-black canvas. Never recolored by song art.
        static let canvas = Color(hex: 0x000000)
        static let canvasRaised = Color(hex: 0x0C0C0E)

        static let label = Color.white
        static let secondary = Color.white.opacity(0.58)
        static let tertiary = Color.white.opacity(0.34)
        static let quaternary = Color.white.opacity(0.16)

        static let hairline = Color.white.opacity(0.08)
        static let fill = Color.white.opacity(0.06)
        static let fillStrong = Color.white.opacity(0.10)

        static let accent = Color(hex: 0x8A7BFF)
        static let positive = Color(hex: 0x32D74B)
        static let warning = Color(hex: 0xFF9F0A)

        /// Iridescent gradient used only for the live "active line" edge glow,
        /// inspired by the iOS Siri surface. Kept low-opacity and contained.
        static let glow: [Color] = [
            Color(hex: 0x6E63FF),
            Color(hex: 0xB266FF),
            Color(hex: 0xFF6FD8),
            Color(hex: 0x55C2FF)
        ]
    }

    // MARK: Spacing

    enum Space {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: Radius

    enum Radius {
        static let sm: CGFloat = 12
        static let md: CGFloat = 18
        static let lg: CGFloat = 26
        static let xl: CGFloat = 34
        static let pill: CGFloat = 999
    }

    // MARK: Typography

    enum Font {
        static func display(_ size: CGFloat) -> SwiftUI.Font {
            .system(size: size, weight: .bold, design: .default)
        }
    }

    // MARK: Liquid Glass

    enum GlassStyle {
        /// Standard card / panel material.
        static var card: Glass { .regular }

        /// Tappable chips, buttons, and controls.
        static var interactive: Glass { .regular.interactive() }

        /// Faint song-tinted hero surfaces.
        static func tinted(_ color: Color) -> Glass { .regular.tint(color) }

        /// Prominent call-to-action glass.
        static func prominent(_ color: Color = Palette.accent) -> Glass {
            .regular.tint(color).interactive()
        }
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

// MARK: - Liquid Glass surfaces

struct GlassCard: ViewModifier {
    var radius: CGFloat = Theme.Radius.lg
    var padding: CGFloat = Theme.Space.md
    var material: Glass = Theme.GlassStyle.card
    var interactive: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        let glass = interactive ? material.interactive() : material

        content
            .padding(padding)
            .glassEffect(glass, in: shape)
    }
}

extension View {
    func glassCard(
        radius: CGFloat = Theme.Radius.lg,
        padding: CGFloat = Theme.Space.md,
        material: Glass = Theme.GlassStyle.card,
        interactive: Bool = false
    ) -> some View {
        modifier(GlassCard(radius: radius, padding: padding, material: material, interactive: interactive))
    }

    func glassSurface<S: Shape>(
        _ material: Glass = Theme.GlassStyle.card,
        in shape: S,
        interactive: Bool = false
    ) -> some View {
        glassEffect(interactive ? material.interactive() : material, in: shape)
    }

    func glassCapsule(_ material: Glass = Theme.GlassStyle.card, interactive: Bool = false) -> some View {
        glassEffect(interactive ? material.interactive() : material, in: .capsule)
    }
}
