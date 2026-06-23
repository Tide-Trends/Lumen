# Lumen Security and Privacy Model (v1)

## 1. Security Objectives

1. Protect account linking and media provider credentials.
2. Prevent unauthorized content access and entitlement abuse.
3. Protect user practice data and device telemetry.
4. Ensure resilient and auditable production operations.

## 2. Trust Boundaries

- Client apps (iOS/iPadOS/macOS/watchOS)
- Sync Gateway/API services
- Third-party providers (Apple Music, Spotify, UG Pro, fallback)
- Analytics pipeline
- Local persistent storage

## 3. Authentication and Authorization

- OAuth with PKCE for third-party account linking.
- Short-lived access tokens + refresh lifecycle controls.
- Scope minimization by provider and feature.
- Device identity and session-bound tokens for sensitive operations.

## 4. Data Classification

- **Sensitive:** provider tokens, account identifiers, user notes.
- **Moderate:** practice metrics, progression data.
- **Low:** non-identifying telemetry.

## 5. Storage and Encryption

- Tokens in platform secure storage (Keychain/Secure Enclave-backed where possible).
- Sensitive at-rest data encrypted.
- Encrypted transport (TLS 1.2+).

## 6. Privacy Controls

- Explicit opt-in for diagnostics.
- Explicit permission prompts for mic/camera.
- User-accessible data deletion controls.
- Minimized event payloads with hashed user IDs.

## 7. Threat Scenarios and Controls

1. **Token leakage in logs**  
   Control: redaction middleware + log scanning.

2. **Provider API abuse via replay**  
   Control: nonce/state validation and anti-replay checks.

3. **Unauthorized tab access**  
   Control: entitlement checks + signed asset URLs + expiry.

4. **Over-collection of sensor data**  
   Control: strict event contracts and no raw media persistence by default.

## 8. Operational Security

- Mandatory dependency and vulnerability scanning in CI/CD.
- Release signing and provenance verification.
- Incident response runbook maintained in repo.
