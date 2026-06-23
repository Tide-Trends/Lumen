# Lumen Production Release Checklist

Use this checklist before each production deployment.

## 1. Product and UX Integrity

- [ ] UI behavior matches `LUMEN_UI_ARCHITECTURE.md`.
- [ ] Chord/lyric alignment verified across representative songs.
- [ ] Now Playing entry flow remains the first-screen priority.
- [ ] Easy Play + capo + standard tuning conversion validated.

## 2. Integration Health

- [ ] Apple Music integration tested (auth, import, now playing mapping).
- [ ] Spotify integration tested (auth, import, mapping).
- [ ] UG Pro integration tested (login, library sync, tab retrieval).
- [ ] Fallback provider path tested for missing UG content.

## 3. Performance Gates

- [ ] Player sync drift remains under defined threshold.
- [ ] Tab rendering FPS and memory budget pass target.
- [ ] Cold and warm launch time budgets pass target.
- [ ] AR overlay confidence benchmark passes on supported devices.

## 4. Security and Privacy

- [ ] OAuth scopes are least-privilege.
- [ ] No secrets committed or exposed in logs.
- [ ] Camera/mic permissions and disclosures verified.
- [ ] Data retention rules configured and tested.

## 5. Operations and Observability

- [ ] SLO dashboards live and green.
- [ ] Alert routing verified.
- [ ] Rollback procedure verified for this release.
- [ ] Incident runbook references current build identifiers.

## 6. QA Signoff

- [ ] Automated tests pass.
- [ ] Manual exploratory pass completed.
- [ ] Accessibility pass completed.
- [ ] watchOS companion behaviors validated.
