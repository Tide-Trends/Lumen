# Lumen: Native Repo and Implementation Blueprint

## 1. Target Repository Structure

```text
Lumen/
  Apps/
    Lumen-iOS/
    Lumen-iPadOS/
    Lumen-macOS/
    Lumen-Watch/
  Packages/
    LumenDesignSystem/
    LumenPlayerEngine/
    LumenNotationCore/
    LumenAudioCore/
    LumenHaptics/
    LumenAROverlay/
    LumenIntegrations/
    LumenPracticeIntelligence/
    LumenData/
    LumenAnalytics/
  Services/
    SyncGateway/
    MetadataResolver/
  Docs/
    Product/
    UX/
    Architecture/
    ADR/
```

---

## 2. Module Boundaries

## 2.1 LumenDesignSystem

- Tokens, typography scales, spacing, motion curves, glass styles.
- Shared UI primitives: cards, pills, timeline highlights, onboarding shells.

## 2.2 LumenNotationCore

- Native parser abstractions for `.gp` and provider formats.
- Internal canonical model for measures, beats, chords, lyrics, techniques.
- Layout engine for chord-over-lyric and tab staff synchronization.

## 2.3 LumenPlayerEngine

- Timeline authority and synchronized view model state.
- Playhead management, section loop, speed ramp, count-in.
- Adapter layer for backing track/stem playback.

## 2.4 LumenAudioCore

- Input capture, pitch detection, latency calibration.
- Metronome audio generator and silent-mode hooks.

## 2.5 LumenHaptics

- Haptic tuner and metronome pattern synthesis.
- Device capability detection + graceful fallback.

## 2.6 LumenAROverlay

- Front camera ingest.
- Fretboard detection + tracking stabilization.
- Coordinate transforms for note/chord guide projection.

## 2.7 LumenIntegrations

- Account linking clients (MusicKit, Spotify, UG, fallback providers).
- OAuth token handling and refresh orchestration.
- Unified playlist and library import pipelines.

## 2.8 LumenPracticeIntelligence

- Easy Play simplification.
- Transpose/capo recommendation engine.
- Standard tuning conversion logic.
- Skill scoring and adaptive drill recommendations.

## 2.9 LumenData

- Local persistence schema.
- Sync queue, conflict resolution, cache lifecycle.
- Offline pinning and asset eviction strategy.

## 2.10 LumenAnalytics

- Session events, playback health, feature adoption metrics.
- Privacy-safe instrumentation boundaries.

---

## 3. Integration Architecture

## 3.1 Canonical Song Identity Graph

All imports resolve into a canonical song identity:

- metadata fingerprinting (artist/title/duration/isrc when available)
- fuzzy matching fallback
- confidence scoring + manual correction UI

This enables one Now Playing experience across Apple Music, Spotify, and tab providers.

## 3.2 Provider Adapter Contract

```swift
protocol TabProviderAdapter {
    func searchSong(_ query: SongQuery) async throws -> [ProviderSongMatch]
    func fetchTabDocument(songID: String) async throws -> TabDocument
    func fetchPlaybackAssets(songID: String) async throws -> PlaybackAssets?
    func fetchUserLibrary() async throws -> ProviderLibrarySnapshot
}
```

## 3.3 Resilience

- Adapter-level circuit breakers.
- Retry with jitter for transient provider failures.
- Ranked fallback provider selection when primary misses.

---

## 4. Data Schema (High-Level)

- `songs`
- `song_versions`
- `tab_documents`
- `provider_links`
- `playback_assets`
- `practice_sessions`
- `user_preferences`
- `device_calibrations`
- `sync_jobs`

Each write path includes `updated_at`, source-of-truth markers, and merge strategy tags.

---

## 5. Build Sequence (Technical)

## Phase A: Foundation

- Initialize multi-target native app workspace.
- Ship design system tokens and typography scaffolding.
- Build local data layer and account/auth shell.

## Phase B: Core Player v1

- Implement canonical notation model.
- Deliver synchronized chord+lyric timeline.
- Add transport, looping, tempo, and metronome basics.

## Phase C: Integrations + Library

- Apple Music + Spotify playlist import.
- UG Pro account linking and tab metadata pull.
- Canonical song matching and Now Playing mapping.

## Phase D: Intelligence + Advanced Practice

- Easy Play simplification.
- Capo recommendations.
- Standard tuning conversion.
- Progress and recommendations.

## Phase E: AR + Hands-Free + Watch

- AR fretboard overlay calibration and projection.
- Acoustic/gaze-driven auto-scroll.
- watchOS metronome relay and remote controls.

## Phase F: Polish and Certification

- Accessibility hardening.
- Performance optimization.
- Privacy reviews and provider compliance checks.

---

## 6. QA and Testing Strategy

## 6.1 Unit Tests

- Notation parser correctness
- Timeline synchronization math
- Easy Play and tuning conversion logic
- Provider adapter response mapping

## 6.2 Integration Tests

- OAuth and token refresh flows
- Playlist import and song matching pipeline
- Offline playback and cache restore paths

## 6.3 UI and Snapshot Tests

- Core player alignment snapshots (chords over lyrics)
- Dynamic type and accessibility variants
- Light/dark appearance consistency

## 6.4 Performance Tests

- Large-tab rendering throughput
- Scroll latency benchmarks
- AR tracking frame stability

---

## 7. Operational Guardrails

- Feature flags for risky modules (AR, auto-scroll variants).
- Remote config for provider priority weighting.
- Crash triage tags by subsystem.
- Automatic diagnostics bundles (user opt-in only).

---

## 8. MVP Cut Line (Premium but Focused)

MVP must include:

- Native synchronized player (lyrics/chords/tab)
- Apple Music + Spotify import
- UG Pro integration
- Easy Play + capo + standard tuning assist
- Haptic tuner and haptic metronome
- Now Playing-first home

Later releases can expand community features, deeper coaching AI, and collaborative practice.
