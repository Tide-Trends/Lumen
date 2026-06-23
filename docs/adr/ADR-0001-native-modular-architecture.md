# ADR-0001: Native Modular Architecture Across Apple Platforms

- **Status:** Accepted
- **Date:** 2026-06-21

## Context

Lumen must deliver high-performance synchronized notation, haptics, AR overlays, and deep platform integration across iOS, iPadOS, macOS, and watchOS.  
A monolithic app target increases coupling and slows feature velocity.

## Decision

Use a modular architecture with shared Swift packages for domain systems:

- Design system
- Notation core
- Player engine
- Audio/haptics
- Integrations
- Data/sync
- Practice intelligence

Platform apps compose these modules and implement platform-specific UI shells.

## Consequences

### Positive

- Better testability and isolation by subsystem.
- Faster parallel development.
- Clear API boundaries for high-risk systems (timing, sync, AR).

### Tradeoffs

- More upfront package and dependency management.
- Requires strict versioning discipline across modules.
