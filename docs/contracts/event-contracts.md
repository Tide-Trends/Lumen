# Lumen Event Contract v1

This document defines event payloads emitted from app clients and backend services for analytics and reliability monitoring.

## Event Envelope

```json
{
  "event_name": "string",
  "event_version": 1,
  "event_id": "uuid",
  "occurred_at": "2026-06-21T17:00:00Z",
  "user_id_hash": "sha256",
  "session_id": "uuid",
  "platform": "ios|ipados|macos|watchos|backend",
  "payload": {}
}
```

## Core Events

## 1) `playlist_import_completed`

```json
{
  "provider": "apple_music|spotify|ug_pro",
  "tracks_imported": 120,
  "tracks_matched": 102,
  "tabs_resolved": 90,
  "duration_ms": 45000
}
```

## 2) `song_match_result`

```json
{
  "provider": "apple_music|spotify",
  "matched": true,
  "confidence": 0.93,
  "fallback_used": false
}
```

## 3) `player_sync_drift`

```json
{
  "song_id": "string",
  "drift_ms": 18,
  "line_id": "string",
  "mode": "lyrics_chords|tab"
}
```

## 4) `easy_play_applied`

```json
{
  "song_id": "string",
  "original_key": "E",
  "target_key": "D",
  "capo_fret": 2,
  "complexity_reduction_pct": 27.1
}
```

## 5) `tuning_standard_conversion_applied`

```json
{
  "song_id": "string",
  "source_tuning": "DADGAD",
  "target_tuning": "EADGBE",
  "capo_fret": 3,
  "conversion_viability": "high|medium|low"
}
```

## 6) `haptic_tuner_lock`

```json
{
  "string_name": "E2",
  "time_to_lock_ms": 1750,
  "attempt_count": 3
}
```

## 7) `ar_overlay_tracking_confidence`

```json
{
  "confidence": 0.94,
  "device_model": "string",
  "lighting": "low|medium|high"
}
```

## PII and Privacy Constraints

- Do not include raw microphone audio data in events.
- Do not include camera frames in analytics events.
- User IDs must be hashed and irreversible in event streams.
- Region-specific data retention and deletion policies must be honored.
