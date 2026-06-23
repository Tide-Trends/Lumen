# Lumen Observability and SLOs

## 1. Golden Signals

- **Latency:** player interactions, tab load, sync API latency
- **Traffic:** daily active sessions, API request volume
- **Errors:** crash rate, API error ratio, sync failure rate
- **Saturation:** memory/CPU pressure, queue backlog

## 2. Service Level Objectives

## Player and Practice

- 99.9% of playhead updates processed without fatal error.
- 99% of chord/lyric highlight events delivered within 30 ms drift budget.
- 99% warm-cache tab open under 400 ms.

## Sync and Integrations

- 99% library sync job start latency under 10 seconds.
- 99% sync job completion success (excluding provider outages).
- 99.5% provider token refresh success.

## Stability

- Crash-free user sessions >= 99.8%.
- ANR/hang rate <= 0.2%.

## 3. Alerting Thresholds

- Critical: crash-free sessions drop below 99.5% over rolling 1h.
- High: sync job failures exceed 3% over rolling 30m.
- High: player drift events > 30 ms exceed 2% over rolling 15m.
- Medium: now-playing mapping misses exceed 10% over rolling 24h.

## 4. Dashboards

1. Player Health Dashboard
2. Provider Sync Dashboard
3. Practice Funnel Dashboard
4. watchOS Companion Health Dashboard

## 5. Tracing and Correlation

- All API calls carry `x-request-id`.
- Mobile sessions carry `session_id`.
- Sync jobs carry `job_id` and provider correlation IDs.
