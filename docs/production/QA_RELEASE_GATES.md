# Lumen QA and Release Gates

## 1. Automated Gate Requirements

- Typecheck must pass.
- Build must pass.
- Contract files validate syntax (OpenAPI and SQL parse checks in downstream CI).

## 2. Functional Gate Matrix

## Core Playback

- Chord-over-lyric anchoring across multiple songs and languages.
- Tab + lyric synchronization under tempo changes.
- Looping and section jump correctness.

## Practice Intelligence

- Easy Play conversion correctness.
- Capo suggestion deterministic behavior.
- Standard tuning conversion warning/viability handling.

## Integrations

- Apple Music import and now playing mapping.
- Spotify import and mapping.
- UG login + library sync + tab fetch.
- Fallback provider resolution when UG misses.

## Device Features

- Haptic tuner feedback progression.
- Haptic metronome beat accent pattern.
- AR overlay calibration and stability.
- watchOS control relay and pulse consistency.

## 3. Accessibility Gate

- Dynamic Type support
- VoiceOver labels for key player controls and chord symbols
- Reduced Motion behavior verification
- Contrast compliance checks

## 4. Release Exit Criteria

- No open SEV-1 or SEV-2 defects.
- Crash-free metrics within SLO.
- Rollback plan verified and documented for candidate release.
