# Security Policy

## Supported Scope

This repository stores production architecture, contracts, and implementation guidance for Lumen.  
Security defects in these artifacts can create downstream risk in mobile and backend systems.

## Reporting a Vulnerability

- Do not open public issues for sensitive vulnerabilities.
- Report privately to the repository maintainers with:
  - affected file(s)
  - risk summary
  - potential exploit path
  - remediation proposal

## Security Requirements for Changes

All changes that touch integrations, auth, data handling, camera/microphone access, or analytics must include:

1. Threat impact statement
2. Least-privilege scope evaluation
3. Data retention and deletion expectations
4. Logging and redaction behavior

## Secret Handling

- Never commit credentials, API keys, access tokens, or signing material.
- Use platform key stores and secret managers in implementation repos.

## Privacy Baseline

- Minimize personal data collection.
- Prefer on-device processing where possible.
- Require explicit consent for camera/microphone and diagnostics sharing.
