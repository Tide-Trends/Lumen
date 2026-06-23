# ADR-0003: Local-First Sync and Offline Playback

- **Status:** Accepted
- **Date:** 2026-06-21

## Context

Practice sessions often happen in unreliable network conditions.  
Real-time playback and notation rendering cannot depend on network availability.

## Decision

Adopt a local-first model:

- Cached canonical song metadata
- Cached tab render snapshots
- Background sync queue with retries and conflict markers
- Entitlement-aware asset refresh

Cloud sync is eventually consistent and never blocks playback UI or timeline progression.

## Consequences

### Positive

- Reliable offline practice.
- Faster resume and reduced launch latency.
- Better resilience under provider outages.

### Tradeoffs

- Requires robust cache invalidation and eviction strategy.
- Additional complexity in conflict resolution and reconciliation telemetry.
