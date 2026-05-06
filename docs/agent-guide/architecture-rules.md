# Architecture Rules (Hard Constraints)

> **This file is a starter template.** Replace the placeholders below with your project's actual rules. Aim for rules that can be enforced by tests or lint rules, not just convention. The tech-lead and engineer agents read this file at the start of every iteration.

These rules are enforced by structural tests. Violations fail CI.

## Dependency Rules

1. **No cross-app imports**: apps in the monorepo MUST NOT import from each other directly
2. **Use the shared layer**: apps MUST NOT import database drivers (or other infrastructure libraries) directly — go through the shared package
3. **No secrets in code**: no connection strings, API keys, or tokens in source files

## Enforcement

These rules should be tested automatically. Suggested test files:

- `tests/structural/no-cross-app-imports.test.ts` — fails CI if any app imports from another app
- `tests/structural/persistence-boundary.test.ts` — fails CI if an app imports a database driver directly
- `tests/structural/no-secrets-in-code.test.ts` — scans for committed secrets

Lint rules can provide additional enforcement at commit time.

## Full Architecture Reference

For the complete architecture — data flow, component responsibilities, deployment model — link to a single source-of-truth doc here (e.g. `docs/systems.md`). Do NOT duplicate that content in this file. If it needs updating, update it there.
