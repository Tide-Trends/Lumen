# Lumen Incident Response Runbook

## 1. Severity Levels

- **SEV-1:** Core practice flow unavailable or major data/security impact.
- **SEV-2:** Significant degradation with workaround.
- **SEV-3:** Partial degradation in non-core systems.

## 2. Initial Response (First 15 Minutes)

1. Acknowledge incident in on-call channel.
2. Assign incident commander.
3. Freeze non-essential deployments.
4. Capture scope:
   - affected platforms
   - provider integrations impacted
   - user segment impact

## 3. Triage by Domain

## Player Drift / Rendering

- Check recent timeline engine changes.
- Roll back feature flags affecting synchronization/glow pipeline.
- Validate cache corruption indicators.

## Integration Outage

- Identify provider-specific failures (Apple Music, Spotify, UG).
- Shift resolver ranking to healthy fallback providers.
- Degrade gracefully: cached/offline tabs first.

## Auth Failures

- Validate OAuth callback health and state verification.
- Check token refresh failure spikes.
- Rotate compromised credentials if required.

## 4. Mitigation Actions

- Feature flag rollback
- Partial traffic shedding
- Provider fallback enforcement
- Emergency app config update

## 5. Communication Cadence

- Internal updates every 15 minutes for SEV-1.
- Customer-facing status updates as defined by comms policy.

## 6. Recovery and Verification

- Confirm key SLOs return to baseline.
- Verify no latent queue backlog remains.
- Monitor for 2 full alert windows before incident closure.

## 7. Post-Incident Requirements

- Publish blameless postmortem within 48 hours.
- Create remediation tasks with owners.
- Add or update tests/alerts preventing recurrence.
