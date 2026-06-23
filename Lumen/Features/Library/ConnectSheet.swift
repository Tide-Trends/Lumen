import SwiftUI

/// The native connection gateway. Streaming services use an OAuth-style
/// handoff; UG Pro uses a credential login. This is the dialog that links an
/// account and pulls the user's playlists into Lumen.
struct ConnectSheet: View {
    let service: MusicService
    @ObservedObject var connections: ConnectionStore
    @Environment(\.dismiss) private var dismiss

    private enum Phase { case intro, connecting, done }
    @State private var phase: Phase = .intro
    @State private var username = ""
    @State private var password = ""

    private var playlistCount: Int { connections.playlists(for: service).count }

    var body: some View {
        VStack(spacing: 0) {
            Capsule().fill(Theme.Palette.quaternary)
                .frame(width: 36, height: 5)
                .padding(.top, 10)

            ScrollView {
                VStack(spacing: Theme.Space.lg) {
                    header
                    switch phase {
                    case .intro: introContent
                    case .connecting: connectingContent
                    case .done: doneContent
                    }
                }
                .padding(Theme.Space.lg)
            }

            footer
                .padding(Theme.Space.lg)
                .background {
                    Rectangle()
                        .glassEffect(.regular, in: Rectangle())
                        .ignoresSafeArea(edges: .bottom)
                }
        }
        .background(Theme.Palette.canvasRaised.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    private var header: some View {
        VStack(spacing: Theme.Space.md) {
            ServiceGlyph(service: service, size: 68)
                .padding(.top, Theme.Space.sm)
            VStack(spacing: 6) {
                Text(phase == .done ? "Connected" : "Connect \(service.title)")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Theme.Palette.label)
                Text(phase == .done
                     ? "Imported \(playlistCount) playlist\(playlistCount == 1 ? "" : "s")."
                     : service.blurb)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.Palette.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var introContent: some View {
        VStack(spacing: Theme.Space.sm) {
            ForEach(scopes, id: \.self) { scope in
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(service.tint)
                    Text(scope)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.Palette.label)
                    Spacer()
                }
            }

            if service.requiresLogin {
                VStack(spacing: 10) {
                    field(icon: "person.fill", placeholder: "Username or email", text: $username, secure: false)
                    field(icon: "lock.fill", placeholder: "Password", text: $password, secure: true)
                }
                .padding(.top, Theme.Space.sm)
            }
        }
    }

    private var connectingContent: some View {
        VStack(spacing: Theme.Space.md) {
            ProgressView()
                .controlSize(.large)
                .tint(service.tint)
            Text(service.requiresLogin ? "Signing in securely…" : "Authorizing with \(service.title)…")
                .font(.system(size: 14))
                .foregroundStyle(Theme.Palette.secondary)
        }
        .padding(.vertical, Theme.Space.xl)
    }

    private var doneContent: some View {
        VStack(spacing: Theme.Space.sm) {
            ForEach(connections.playlists(for: service)) { playlist in
                HStack(spacing: 12) {
                    Artwork(colors: playlist.artColors, monogram: playlist.name.monogram, cornerRadius: 8, showsMonogram: false)
                        .frame(width: 36, height: 36)
                    Text(playlist.name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.Palette.label)
                    Spacer()
                    Image(systemName: "arrow.down.circle.fill")
                        .foregroundStyle(Theme.Palette.positive)
                }
                .padding(.vertical, 4)
            }
        }
    }

    @ViewBuilder
    private var footer: some View {
        switch phase {
        case .intro:
            Button(service.requiresLogin ? "Log In" : "Continue") { connect() }
                .buttonStyle(PrimaryButtonStyle(tint: service.tint))
                .disabled(service.requiresLogin && (username.isEmpty || password.isEmpty))
                .opacity(service.requiresLogin && (username.isEmpty || password.isEmpty) ? 0.5 : 1)
        case .connecting:
            Button("Continue") {}.buttonStyle(PrimaryButtonStyle()).disabled(true).opacity(0.4)
        case .done:
            Button("Done") { dismiss() }.buttonStyle(PrimaryButtonStyle(tint: Theme.Palette.label))
        }
    }

    private func field(icon: String, placeholder: String, text: Binding<String>, secure: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(Theme.Palette.tertiary).frame(width: 18)
            Group {
                if secure { SecureField(placeholder, text: text) }
                else { TextField(placeholder, text: text).textInputAutocapitalization(.never) }
            }
            .foregroundStyle(Theme.Palette.label)
        }
        .padding(14)
        .glassSurface(Theme.GlassStyle.card, in: RoundedRectangle(cornerRadius: Theme.Radius.sm, style: .continuous))
    }

    private var scopes: [String] {
        switch service {
        case .appleMusic: return ["Your library and playlists", "Now playing track", "Recently played"]
        case .spotify: return ["Your playlists", "Saved albums", "Listening history"]
        case .ultimateGuitar: return ["Official interactive tabs", "Favorites and custom playlists", "Backing tracks and stems"]
        }
    }

    private func connect() {
        HapticEngine.shared.select()
        withAnimation(.easeInOut(duration: 0.25)) { phase = .connecting }
        Task {
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            await MainActor.run {
                connections.markConnected(service)
                HapticEngine.shared.lock()
                withAnimation(.easeInOut(duration: 0.3)) { phase = .done }
            }
        }
    }
}
