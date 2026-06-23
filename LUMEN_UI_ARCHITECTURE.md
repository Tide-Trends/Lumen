# Lumen: UI Architecture and Design System

## 1. Design Intent

Lumen should feel like a current-generation Apple flagship app:

- Quiet and clinical, never sterile
- Minimal chrome, maximal clarity
- Motion that communicates state, never decoration
- Visually stable across all songs and providers

---

## 2. Visual Language Rules

## 2.1 Constant Base Chrome (Non-Negotiable)

- Base background, navigation shell, and typographic contrast stay constant globally.
- Song/album color influence is limited to controlled micro-zones only:
  - top title capsule tint (2-6% opacity)
  - tiny progress accents
  - optional glow edge hue for active line
- Never full-screen recolor, full-screen blur, or saturated gradient wash.

## 2.2 Spatial System

- 8-pt baseline spacing scale with large-step jumps (8, 12, 16, 24, 32, 48, 64).
- Cards and containers use intentional breathing room with high margin-to-content ratios.
- Grid anchoring is strict; no floating misaligned text blocks.

## 2.3 Typography

- SF Pro Display for headings, SF Pro Text for dense reading zones.
- Dynamic Type supported across all practical ranges.
- Chord symbols use medium weight with consistent cap height alignment.
- Lyric text uses a quieter color layer than chords when idle.

## 2.4 Liquid Glass + Edge Glow

- Surfaces: subtle glass translucency at structural boundaries only.
- Active playback state: Siri-like edge glow constrained to line container.
- Glow intensity tied to actual timeline progression and confidence score.

---

## 3. Navigation Architecture

## 3.1 Root Information Architecture

### iPhone Tab Layout

1. **Now Playing**
2. **Library**
3. **Practice**
4. **Tools**
5. **Profile**

### iPadOS/macOS Sidebar Layout

- Persistent left rail with same five roots.
- Secondary inspector panes for song metadata, chord inventory, and queue.

## 3.2 Launch Priority

App launch always resolves to **Now Playing** with one prominent entry point into the active or last-active song.

---

## 4. Screen-by-Screen Architecture

## 4.1 Now Playing (Home)

### Layout

- Hero current-song module at top (largest element on screen).
- Below hero:
  - Continue practicing
  - Recently imported playlists
  - Suggested warmups (tempo/chord-targeted)

### Behaviors

- If Apple Music/Spotify currently playing item maps to known song, hero card updates live.
- One-tap deep link enters Player at matching section.

## 4.2 Library

- Segmented sources: All, Apple Music, Spotify, UG Pro, Offline.
- Playlist import status banners are quiet and dismissible.
- Tabs from multiple providers display unified cards with provider badges.

## 4.3 Player (Unified Surface)

### Vertical Composition

1. **Top utility bar**
   - song title
   - provider badge
   - tuning/key/capo pills
2. **Chord inventory strip**
   - all song chords as compact, tappable pills
3. **Active reading canvas**
   - synchronized chord row + lyric row
   - optional tab staff layer
4. **Transport + practice controls**
   - play/pause, loop, tempo, simplify, transpose, tuning mode

### Synchronization Rules

- Chords are anchored above exact lyric token boundaries.
- In tab mode, lyric/chord row remains tied to active measure context.
- Focus mode hides non-essential controls but keeps timeline certainty indicators.

## 4.4 Practice Lab

- Easy Play, One-Tap Capo, standard-tuning conversion.
- Loop builder with drag handles.
- Target tempo ladder and streak tracking.

## 4.5 Tools

- Tuner, metronome, fretboard trainer, chord dictionary, scale maps.
- Tools are instantly accessible without entering a full song.

## 4.6 Profile + Integrations

- Account cards for Apple Music, Spotify, UG Pro, backup providers.
- Device management (watch pairing, haptics calibration, camera alignment).
- Privacy controls and permissions status.

---

## 5. Onboarding UI Blueprint (10 Scenes)

1. Welcome hero
2. Instrument rig chooser
3. Microphone calibration
4. Haptic tuner calibration
5. Service linking cards
6. Library sync animation
7. Simplify + capo interaction demo
8. Hands-free calibration
9. AR neck alignment
10. Play entry

Each page has one primary action only, with optional secondary skip where safe.

---

## 6. Component System

## 6.1 Core Components

- `LumenGlassCard`
- `SongHeroCard`
- `ChordPill`
- `ProviderBadgePill`
- `TimelineGlowLine`
- `SyncedLyricChordBlock`
- `TabStaffCanvas`
- `HapticStateDial`
- `CalibrationWaveformView`

## 6.2 Interaction Components

- `EasyPlayToggle`
- `CapoSuggestionChip`
- `TuningConversionSheet`
- `LoopRangeHandle`
- `HandsFreeConfidenceIndicator`

## 6.3 Motion Components

- `SongStackTransition`
- `EdgeGlowPulse`
- `MeasureAdvanceMorph`
- `NowPlayingHeroExpand`

---

## 7. Design Tokens (Initial)

## 7.1 Color

- `bg/base`: near-neutral, high-contrast capable
- `fg/primary`: primary text
- `fg/secondary`: metadata and helper text
- `accent/system`: app-level accent
- `accent/songTint`: constrained per-song tint channel
- `state/activeGlow`: timeline active state

## 7.2 Radius + Shape

- Small: 10
- Medium: 16
- Large: 24
- Hero: 32

## 7.3 Elevation

- Level 0: flat base
- Level 1: structural card
- Level 2: focused interaction
- Level 3: transient overlay

---

## 8. Accessibility and Legibility

- WCAG AA contrast minimum in all core views.
- VoiceOver labels for every chord symbol and timeline event.
- Reduced Motion mode swaps glows for static emphasis rings.
- Haptics can be disabled globally or per subsystem.
- Left-handed and mirrored player layout option.

---

## 9. Apple Watch UX

- Default face: metronome pulse + beat index.
- Crown adjusts BPM in large increments with subtle snapping.
- Section skip gestures map to haptic feedback confirmation.
- Emergency "screen lock while practicing" avoids accidental taps.

---

## 10. Anti-Patterns (Do Not Ship)

- Overdecorated gradients or noisy color fields.
- Dense toolbar rows with tiny controls.
- Full-screen blur as a style substitute.
- Webview-scrolling tab panes.
- Any UI state where chord and lyric anchors can drift visually.
