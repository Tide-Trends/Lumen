import SwiftUI
import Combine

/// Tracks which music services are linked and exposes the imported playlists.
/// The connect flow is presented as a native sheet (see `ConnectSheet`). The
/// streaming services use an OAuth-style handoff; UG Pro uses a credential
/// gateway. Real MusicKit/Spotify SDKs can drop in behind this interface.
@MainActor
final class ConnectionStore: ObservableObject {
    @Published private(set) var connected: Set<MusicService> = []

    private let defaultsKey = "lumen.connectedServices"

    init() {
        load()
    }

    func isConnected(_ service: MusicService) -> Bool {
        connected.contains(service)
    }

    func markConnected(_ service: MusicService) {
        connected.insert(service)
        persist()
    }

    func disconnect(_ service: MusicService) {
        connected.remove(service)
        persist()
    }

    /// Playlists available from every linked service.
    var importedPlaylists: [Playlist] {
        SampleLibrary.shared.playlists.filter { connected.contains($0.service) }
    }

    func playlists(for service: MusicService) -> [Playlist] {
        SampleLibrary.shared.playlists.filter { $0.service == service }
    }

    private func persist() {
        let ids = connected.map(\.rawValue)
        UserDefaults.standard.set(ids, forKey: defaultsKey)
    }

    private func load() {
        guard let ids = UserDefaults.standard.array(forKey: defaultsKey) as? [String] else { return }
        connected = Set(ids.compactMap(MusicService.init(rawValue:)))
    }
}
