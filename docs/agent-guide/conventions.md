# Coding Conventions

Standards for all code changes in this codebase.

> **This file is a starter template.** Replace the example commands below with the actual commands and conventions your project uses, then commit it as the source of truth that the engineer / QA agents will read before each iteration.

## Before Every Commit

1. Run the project's lint/format gate (e.g. `pnpm check`, `npm run lint`, `cargo fmt && cargo clippy`) — must pass clean
2. Run structural / boundary tests if the project has them (e.g. `pnpm test:structural`)
3. Type check the affected app(s)

## Code Style

- Whatever auto-formatter the project uses (Prettier, Biome, gofmt, rustfmt, etc.) — don't fight it, don't override
- Follow existing patterns in the codebase
- Keep changes minimal and focused

## Testing

- New features: write tests alongside implementation
- Bug fixes: write a regression test that fails without the fix
- Refactors: ensure existing tests still pass
- Structural / boundary tests: add new rules when new boundaries are discovered
- Every workspace package should define `test` and `typecheck` (or equivalent) scripts so CI actually runs them. Packages without tests may opt out explicitly — but the absence must be a conscious decision, not a missing script.

## Dependencies

- Shared code goes in dedicated shared packages, not duplicated across apps
- Apps import shared code via the shared package's published name
- No direct database driver imports in apps — use the shared persistence layer

## Branches

- Feature work: `feature/<description>` or `claude/<description>`
- Iteration work: `iteration/<number>`
- Configure your CI deployments to auto-trigger on the branches you choose (e.g. `master`, `iteration/**`, `feature/**`, `claude/**`)

## Commits

- One logical change per commit
- Descriptive messages: what changed and why
- Run checks before committing (pre-commit hooks should enforce this)
