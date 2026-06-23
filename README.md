# Lumen

A premium, native **SwiftUI** guitar practice app for iPhone and iPad (iOS 26+), built around a synchronized chord/lyric/tab player, deep music-service integration, and tactile practice tools — designed with Apple's **Liquid Glass** material system.

## Run it in the iPhone Simulator

**Requirements:** macOS with Xcode 26+ (iOS 26 SDK).

```bash
open Lumen.xcodeproj
```

1. Select the **Lumen** scheme.
2. Choose an iPhone simulator (e.g. iPhone 17 Pro).
3. Press **Run** (⌘R).

No packages, CocoaPods, or extra setup — it's a pure SwiftUI app target using only system frameworks. The project uses an Xcode file-system–synchronized group, so every file under `Lumen/` is compiled automatically.

## What's inside

- **Onboarding** — a 10-page cinematic flow (rig, sound check, tuner, service linking, library sync, performance hacks, hands-free, spatial alignment).
- **Home** — your now-playing track, front and center, with one tap into the player.
- **Player** — the unified surface:
  - chords sit exactly above their lyric syllable (`FlowLayout`)
  - tappable vector chord diagrams for every chord used
  - live "active line" edge glow + auto-scroll teleprompter
  - **Transpose**, **Easy Play** (auto capo + simpler shapes), **Standard tuning** conversion
  - **Chords / Tab** views, **Silent Play**, speed control, haptic timing guide
  - **AR fretboard** overlay (live front camera + note guides)
- **Library** — connect Apple Music, Spotify, and Ultimate Guitar Pro, import playlists, browse tabs.
- **Search** — find songs/tabs with graceful backup-source messaging.
- **Tools** — a real autocorrelation **Tuner** ("feel the pitch" haptics), tactile **Metronome**, and a **Chord Library**.
- **Settings** — manage connected services, instrument, haptics, and devices.

## Architecture

```
Lumen/
  LumenApp.swift            App entry
  App/RootView.swift        Onboarding ↔ tabs ↔ full-screen player
  DesignSystem/             Theme tokens + Liquid Glass components
  Models/                   Song, lines, chords, playlists
  Music/                    Transposer + chord shape library
  Data/                     SampleLibrary (demo content)
  Services/                 AppModel, PlaybackEngine, MetronomeEngine,
                            TunerEngine, HapticEngine, ConnectionStore,
                            NowPlayingService
  Features/                 Onboarding, Home, Player, Library, Search,
                            Tools, Settings
```

Music-service connections are modeled behind `ConnectionStore` so real MusicKit /
Spotify / UG SDKs can drop in behind the same interface. `NowPlayingService`
reads the system Music player on device and falls back to a featured track
elsewhere.

## Design system notes

The base chrome stays constant across every song. A song's color appears only as
a very faint tint in the player's top title bar and the home hero — never as a
full-screen wash. Surfaces use iOS 26 **Liquid Glass** (`.glassEffect`, `GlassEffectContainer`) for cards, controls, and the tab bar. See `docs/` for the full product and architecture specs.
