import SwiftUI
import Combine

enum AppTab: Hashable {
    case home, library, search, tools, settings
}

/// Central app state and navigation. Owns the shared engines/services and is
/// injected as an `@EnvironmentObject`.
@MainActor
final class AppModel: ObservableObject {
    @Published var hasOnboarded: Bool
    @Published var instrument: Instrument
    @Published var selectedTab: AppTab = .home
    @Published var openedSong: Song?

    let connections = ConnectionStore()
    let nowPlaying = NowPlayingService()
    let library = SampleLibrary.shared

    private let onboardKey = "lumen.hasOnboarded"
    private let instrumentKey = "lumen.instrument"
    private var cancellables = Set<AnyCancellable>()

    init() {
        let defaults = UserDefaults.standard
        hasOnboarded = defaults.bool(forKey: onboardKey)
        if let raw = defaults.string(forKey: instrumentKey), let inst = Instrument(rawValue: raw) {
            instrument = inst
        } else {
            instrument = .acoustic
        }

        // Re-publish nested service changes so views observing AppModel refresh.
        connections.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
        nowPlaying.objectWillChange
            .sink { [weak self] in self?.objectWillChange.send() }
            .store(in: &cancellables)
    }

    func completeOnboarding(instrument: Instrument) {
        self.instrument = instrument
        hasOnboarded = true
        UserDefaults.standard.set(true, forKey: onboardKey)
        UserDefaults.standard.set(instrument.rawValue, forKey: instrumentKey)
    }

    func resetOnboarding() {
        hasOnboarded = false
        UserDefaults.standard.set(false, forKey: onboardKey)
    }

    func open(_ song: Song) {
        openedSong = song
    }

    func closePlayer() {
        openedSong = nil
    }

    func startObserving() {
        nowPlaying.beginObserving()
    }
}
