import SwiftUI
import Combine
#if canImport(MediaPlayer)
import MediaPlayer
#endif

/// Surfaces the user's currently playing track so it can sit front-and-center
/// on launch. On device it reads the system Music player; otherwise it falls
/// back to a featured song so the home screen is never empty.
@MainActor
final class NowPlayingService: ObservableObject {
    /// The track to feature. Always resolves to a playable Lumen song
    /// (matched by title when possible, else the featured fallback).
    @Published var featured: Song
    /// The raw system track title/artist when one is detected.
    @Published var systemTrack: (title: String, artist: String)?

    private let library = SampleLibrary.shared
    #if canImport(MediaPlayer)
    private var player: MPMusicPlayerController { MPMusicPlayerController.systemMusicPlayer }
    #endif

    init() {
        featured = SampleLibrary.shared.featured
    }

    func refresh() {
        #if canImport(MediaPlayer) && !targetEnvironment(simulator)
        let status = MPMediaLibrary.authorizationStatus()
        guard status == .authorized else { return }
        if let item = player.nowPlayingItem {
            let title = item.title ?? ""
            let artist = item.artist ?? ""
            systemTrack = (title, artist)
            if let match = library.match(title: title, artist: artist) {
                featured = match
            }
        }
        #endif
    }

    func beginObserving() {
        #if canImport(MediaPlayer) && !targetEnvironment(simulator)
        MPMediaLibrary.requestAuthorization { [weak self] _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        player.beginGeneratingPlaybackNotifications()
        NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        #endif
    }
}
