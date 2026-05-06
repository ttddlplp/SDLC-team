# Engineer Role — Workflow Conventions

This document supplements the `.claude/agents/` definitions with implementation conventions for engineer teammates.

## Before Every Commit

1. Run the project's lint/format gate — fix all errors
2. Run structural / boundary tests if the project has them — ensure no violations
3. Run type checking for the affected app(s)

The exact commands live in `docs/agent-guide/conventions.md`.

## Dependency Rules

- Apps in the monorepo MUST NOT import from each other directly
- Shared code goes through dedicated shared packages, not duplicated
- Apps MUST NOT import database drivers directly — use the shared persistence layer

The full set of architectural rules lives in `docs/agent-guide/architecture-rules.md`.

## Working on Changes

- Create feature branches per the project's branching convention
- Track progress inside the iteration plan file (the single source of truth) — do NOT create scratch progress files
- Report blockers and major decisions to the orchestrator via SendMessage
- If stuck for more than 2 attempts on the same approach, message the orchestrator for guidance

## Testing Expectations

- New features: write tests alongside implementation
- Bug fixes: write a regression test that fails without the fix
- Refactors: ensure existing tests still pass

## Code Style

- Follow existing patterns in the codebase
- Whatever auto-formatter the project uses (Prettier, Biome, gofmt, rustfmt, etc.) — don't fight it
- Keep changes minimal and focused on the task
