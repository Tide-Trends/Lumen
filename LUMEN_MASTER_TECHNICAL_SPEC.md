# Lumen: Master Technical Specification

## 1. Product Vision

Lumen is a premium native guitar practice system for iOS, iPadOS, macOS, and watchOS.  
It combines precision tab playback, synchronized lyrics/chords, tactile guidance, and camera-assisted fretboard coaching in an interface that feels unmistakably Apple-native: minimal, intelligent, and deeply legible.

Lumen is not a generic tab viewer. It is a real-time musician companion.

---

## 2. Product Pillars

1. **Native first, no webview core paths**  
   Playback, notation, timing, and interaction are built with native rendering engines (SwiftUI + Metal/CoreAnimation where needed).

2. **Calm visual system, high information density**  
   Large negative space, strict typographic hierarchy, low-noise chrome, subtle reactive motion.

3. **Precision timing and synchronization**  
   Chords, lyrics, tablature, transport, metronome, haptics, and scrolling all share a single timing graph.

4. **Cross-library integration without clutter**  
   Deep account linking and playlist sync for Apple Music, Spotify, and Ultimate Guitar Pro, with graceful fallback providers.

5. **Practice outcomes over content browsing**  
   Every workflow pushes toward measurable progress: repetition loops, simplification, speed ramps, and session analytics.

---

## 3. Platform Scope

## 3.1 Supported Platforms

- **iOS (primary):** full feature set including AR front camera overlay and haptic tuner/metronome.
- **iPadOS:** full feature set with split-view and stage-oriented practice layout.
- **macOS:** full player engine, library management, gaze-based look-to-scroll.
- **watchOS:** companion controls and tactile timing support.

## 3.2 Framework Stack (Native)

- **UI:** SwiftUI with AppKit/UIKit bridges only where required.
- **Rendering:** CoreText + Metal-backed custom drawing for notation and overlays.
- **Audio:** AVAudioEngine, Core Audio, AudioKit-compatible architecture.
- **Haptics:** Core Haptics (iPhone/iPad), WatchKit haptics on watchOS.
- **Vision/AR:** ARKit + Vision + front camera pose estimation pipeline.
- **Data:** SwiftData/SQLite local cache + background sync.
- **Cloud:** CloudKit for preferences/session continuity (optional account).

---

## 4. Core User Experience

## 4.1 Entry Experience (First Open + Daily Open)

Home opens to **Now Playing Center**:

- Large current song card is visually dominant.
- One-tap resume into Player.
- Secondary surfaces: recent songs, recommended drills, pending sync items.
- If playback is active externally (Apple Music/Spotify), show live state and jump-in action.

## 4.2 Primary Surfaces

1. **Home / Now Playing**
2. **Library (Playlists, Songs, Tabs)**
3. **Player (Unified Chord + Lyric + Tab surface)**
4. **Practice Lab (drills, simplification, timing, tuning tools)**
5. **Profile / Integrations / Devices**

---

## 5. Feature Specification

## 5.1 Unified Chord + Lyric + Tab Player

### Requirements

- Chord symbols render directly above exact lyric token anchors.
- Lyrics/chords/tab are time-bound to a common timeline graph.
- Active line receives fluid edge glow; active words glow subtly in sequence.
- Top region displays all chords used in-song as tappable compact pills.
- Full notation mode keeps lyric/chord alignment below active staff lines.

### Engine Model

- `SongTimeline` is canonical source of measure, beat, sub-beat events.
- `LyricToken`, `ChordEvent`, `TabEvent`, `StemEvent` link via timestamp + measure offsets.
- Rendering pipeline resolves visible window every frame without web scrolling containers.

## 5.2 Easy Play + Tuning Intelligence

### Easy Play Toggle

- Generates simplified chord set using voicing complexity score.
- Selects transposition key minimizing barre-chord density and stretch distance.
- Computes capo suggestion preserving original pitch center where possible.
- Shows side-by-side: original chords vs simplified + capo.

### Standard Tuning Assist

- Detects non-standard source tuning metadata.
- Offers "Play in Standard" conversion:
  - transposed chord map
  - capo placement recommendation
  - fretboard shape remapping
- Warns when conversion exceeds playable ergonomic threshold.

## 5.3 Timing and Silent Practice

- Silent Play mode keeps full timeline motion with optional muted backing.
- Haptic metronome:
  - Beat 1: deep accent pulse.
  - Other beats: lighter click pulses.
- Visual glow progression substitutes for audible cues when audio is off.

## 5.4 Haptic Tuner

- Incoming pitch analyzed per string target frequency.
- Flat/sharp error maps to pulse cadence and intensity.
- In-tune lock triggers clean single "confirmation click" haptic.
- Optional visual-only mode for low-haptic environments.

## 5.5 AR Front-Camera Fretboard Overlay (iOS/iPadOS)

- Front camera feed captures guitar neck region.
- Neck plane is detected and tracked with temporal smoothing.
- Digital guide layer projects note bubbles/chord shapes on physical fretboard.
- Continues tracking under modest head/neck movement.
- Includes calibration wizard and confidence indicator.

## 5.6 Look-to-Scroll / Hands-Free

- **iOS/iPadOS:** microphone-based acoustic progression detection for auto-scroll.
- **macOS:** gaze threshold near lower reading zone triggers smooth scroll advance.
- Safety behavior: auto-scroll pauses if confidence drops.

## 5.7 Integrations

### Ultimate Guitar Pro

- Native account login gateway (embedded auth flow only for sign-in).
- Sync favorites, saved tabs, playlists, and owned library entitlements.
- Fetch official tab metadata, playback assets, backing/stem links.
- Cache with offline pinning and entitlement-aware decryption/expiry.

### Apple Music (Deep Integration Priority)

- MusicKit account linking.
- Import playlists/albums/tracks.
- Identify currently playing song and map to tab candidate set.
- "Play from Apple Music -> Jump to Tab" bridge with timestamp sync.

### Spotify

- Spotify auth + playlist import.
- Track matching pipeline to canonical song identity graph.
- Playback state reflection and "open in Spotify" continuity when required.

### Backup Tab Providers

- Provider abstraction layer with ranked fallback:
  - UG Pro (priority)
  - Licensed tab APIs / publisher feeds
  - Community tab source adapters (moderated quality score)
- Unified metadata schema avoids provider-specific UI leakage.

---

## 6. Data and Domain Model

## 6.1 Core Entities

- `UserProfile`
- `ConnectedAccount` (AppleMusic, Spotify, UG, others)
- `Song`
- `SongVersion` (arrangement, key, tuning, capo)
- `TabDocument` (GP source, provider source, licensing metadata)
- `PracticeSession`
- `DeviceProfile` (haptic strength, watch pair, camera calibration)

## 6.2 Local-First Data Rules

- Critical playback assets and parsed notation snapshots are cached locally.
- Sync engine performs background reconciliation and conflict-aware merges.
- Sensitive tokens stored in Keychain only.

---

## 7. Performance Targets

- Player frame stability: 60 fps minimum; 120 fps preferred on ProMotion.
- Scroll/jump latency: < 25 ms median.
- Chord/lyric highlight drift: < 30 ms from timeline source.
- Initial tab open from warm cache: < 400 ms.
- AR overlay steady-state tracking confidence > 0.9 on supported devices.

---

## 8. Security, Privacy, and Compliance

- OAuth PKCE for all third-party account links.
- Least-privilege token scopes.
- Per-provider ToS-compliant content usage and entitlement checks.
- Camera/microphone processing disclosures with explicit consent flow.
- On-device analysis preferred; upload only when user-enabled diagnostics are active.

---

## 9. Apple Watch Companion (watchOS)

1. **Haptic Metronome Relay**  
   Mirrors song BPM and time signature with watch-optimized pulse patterns.

2. **Setlist Stepper**  
   Wrist taps to advance song sections without touching phone/iPad.

3. **Silent Count-in**  
   1-bar/2-bar tactile count-in before playback start.

4. **Quick Actions Complication**  
   Start/stop metronome, recent tempo presets, tuner quick-launch.

5. **Session Health Snapshot**  
   Short post-practice summary: duration, consistency, tempo ceiling reached.

---

## 10. Cinematic Onboarding (10 Pages)

1. Welcome (minimal title + guitar outline)
2. Rig Profile (acoustic/electric/bass/classical)
3. Sound Setup (mic calibration waveform)
4. Tuner Calibration (feel-the-pitch intro)
5. Music Connection (Apple Music, Spotify, UG cards)
6. Library Sync (song stack animation)
7. Performance Hacks (Simplify + One-Tap Capo demo)
8. Hands-Free Setup (look-to-scroll calibration)
9. Spatial Alignment (AR neck alignment)
10. Let's Play (launch into now playing)

Onboarding can be partially skipped, but calibration-dependent features remain gated until completed.

---

## 11. Core Guitar App Basics (Required Foundation)

- Chromatic tuner + alternate tuning presets.
- Metronome with subdivisions and swing.
- Section looping and tempo ramp.
- Chord dictionary and fingering variants.
- Scale trainer and fretboard note trainer.
- Practice history, streaks, and skill heatmap.
- Offline mode for downloaded tabs/playlists.
- Export/share setlists and custom practice routines.

---

## 12. Success Metrics

- D1/D7/D30 retention for connected-account users.
- Percentage of imported playlist tracks with matched playable tabs.
- Practice minutes per active user per week.
- Easy Play usage and completion rates.
- Silent Play adoption and long-session completion.
- Crash-free sessions and median player latency.

---

## 13. Non-Goals (for v1)

- Desktop DAW editing suite.
- Social feed mechanics.
- Open tab authoring marketplace.
- Full live effects pedalboard simulation.

Lumen v1 prioritizes elite practice flow and native execution quality over breadth.
