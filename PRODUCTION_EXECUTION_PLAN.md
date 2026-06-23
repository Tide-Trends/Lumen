# Lumen Production Execution Plan

This plan translates Lumen's specification into execution-ready production streams.

## 1. Stream Map

## Stream A: Native App Foundation

- Scaffold iOS/iPadOS/macOS/watchOS targets
- Implement design system tokens and shared components
- Establish navigation shell and Now Playing-first launch behavior

## Stream B: Player and Notation Core

- Build canonical notation model and parser pipeline
- Implement synchronized chord/lyric/tab renderer
- Add transport, loop, metronome, silent play

## Stream C: Integrations and Sync

- Implement Apple Music, Spotify, UG Pro linking
- Build playlist import + canonical song matcher
- Implement provider fallback and cache strategy

## Stream D: Practice Intelligence

- Easy Play simplification
- Capo/transposition assistant
- Standard tuning conversion

## Stream E: Device Intelligence

- Haptic tuner + haptic metronome
- AR front-camera fretboard overlay
- watchOS metronome/controls companion
- Hands-free scroll variants

## Stream F: Production Operations

- CI/CD pipelines and release gating
- SLO dashboarding and alerting
- Incident response and rollback operations

## 2. Implementation Sequencing

1. Stream A + B baseline
2. Stream C integration and data pipelines
3. Stream D feature intelligence
4. Stream E advanced hardware features
5. Stream F operational hardening throughout

## 3. Definition of Production-Ready

Lumen can be considered production-ready when:

- All release checklist requirements are complete
- SLOs are measured and stable in staging and pre-prod
- Security/privacy controls are tested and signed off
- Core flows pass QA gates on iOS, iPadOS, macOS, and watchOS

## 4. Immediate Next Actions

1. Create native workspace and module skeletons from `LUMEN_REPO_BLUEPRINT.md`.
2. Stand up Sync Gateway and validate OpenAPI contracts.
3. Implement end-to-end "import playlist -> match songs -> open tab in player".
4. Integrate release gates from `docs/production/QA_RELEASE_GATES.md`.
