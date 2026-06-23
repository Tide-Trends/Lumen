# Contributing to Lumen Architecture Workspace

## Branching

- Create feature branches from `main` using `cursor/<topic>-7535`.
- Keep changes scoped to one architectural concern per pull request.

## Commit Standards

- Use clear, imperative commit messages.
- Include context when changing contracts, security controls, or ADRs.

## Pull Request Requirements

1. Fill out the PR template completely.
2. Run:
   - `npm run typecheck`
   - `npm run build`
3. Update docs whenever architecture, API contracts, or operational behavior changes.

## Architecture Changes

- Significant design changes must include a new ADR in `docs/adr/`.
- Contract changes must update `docs/contracts/` and note backward compatibility.

## Security and Privacy

- Never commit secrets or tokens.
- Follow `SECURITY.md` for vulnerability handling and disclosure.

## Definition of Done

- Technical changes merged with validation evidence.
- Operational impact documented.
- Release and rollback implications defined.
