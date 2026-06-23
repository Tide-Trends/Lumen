# ADR-0002: Provider Abstraction with Ranked Fallback for Tabs

- **Status:** Accepted
- **Date:** 2026-06-21

## Context

Lumen prioritizes Ultimate Guitar Pro content, but coverage gaps and transient outages are possible.  
UI consistency and playback reliability require a provider-agnostic core model.

## Decision

Implement provider adapters behind a common interface and resolve all content into a canonical `Song`/`TabDocument` model.

Fallback order:

1. UG Pro (primary)
2. Licensed provider integrations
3. Community/fallback providers with quality scoring

Provider-specific concerns (licensing, entitlement, quality confidence) are stored as metadata and never leak into core rendering logic.

## Consequences

### Positive

- Higher content availability for imported playlists.
- Stable UI and player behavior regardless of source.
- Cleaner legal/entitlement enforcement pathways.

### Tradeoffs

- More complex resolver and deduplication pipeline.
- Requires continuous quality scoring calibration.
