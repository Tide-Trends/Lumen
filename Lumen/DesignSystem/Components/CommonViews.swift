import SwiftUI

// MARK: - Pill badge

struct PillBadge: View {
    var text: String
    var systemImage: String? = nil
    var tint: Color = Theme.Palette.secondary
    var filled: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if let systemImage {
                Image(systemName: systemImage).font(.system(size: 10, weight: .bold))
            }
            Text(text)
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(filled ? Theme.Palette.canvas : tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background {
            if filled {
                Capsule(style: .continuous).fill(tint)
            } else {
                Color.clear.glassEffect(Theme.GlassStyle.tinted(tint.opacity(0.08)), in: .capsule)
            }
        }
    }
}

// MARK: - Section header

struct SectionHeader: View {
    var title: String
    var action: (() -> Void)? = nil
    var actionLabel: String = "See All"

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Theme.Palette.label)
            Spacer()
            if let action {
                Button(action: action) {
                    Text(actionLabel)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.Palette.accent)
                }
            }
        }
    }
}

// MARK: - Buttons

struct PrimaryButtonStyle: ButtonStyle {
    var tint: Color = Theme.Palette.label
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.Palette.canvas)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(tint, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.Palette.label)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .glassSurface(Theme.GlassStyle.interactive, in: RoundedRectangle(cornerRadius: Theme.Radius.md, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Service glyph

struct ServiceGlyph: View {
    var service: MusicService
    var size: CGFloat = 44

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
            .fill(service.tint.opacity(0.18))
            .overlay(
                Image(systemName: service.symbol)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(service.tint)
            )
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .strokeBorder(service.tint.opacity(0.25), lineWidth: 0.75)
            )
            .frame(width: size, height: size)
    }
}

// MARK: - Toggle row

struct ToggleRow: View {
    var title: String
    var subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: Theme.Space.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Theme.Palette.label)
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.Palette.secondary)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(Theme.Palette.positive)
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Stepper control

struct StepControl: View {
    var label: String
    var value: String
    var onDecrement: () -> Void
    var onIncrement: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Text(label.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.Palette.tertiary)
                .tracking(0.5)
            HStack(spacing: 12) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.Palette.label)
                        .frame(width: 34, height: 34)
                        .glassSurface(Theme.GlassStyle.interactive, in: Circle())
                }
                Text(value)
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.Palette.label)
                    .frame(minWidth: 52)
                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.Palette.label)
                        .frame(width: 34, height: 34)
                        .glassSurface(Theme.GlassStyle.interactive, in: Circle())
                }
            }
        }
    }
}

// MARK: - Icon button

struct GlassIconButton: View {
    var systemImage: String
    var size: CGFloat = 36
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: size * 0.44, weight: .semibold))
                .foregroundStyle(Theme.Palette.label)
                .frame(width: size, height: size)
                .glassSurface(Theme.GlassStyle.interactive, in: Circle())
        }
    }
}
