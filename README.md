# SDLC-team

A drop-in **iteration-loop** SDLC team for [Claude Code](https://claude.com/claude-code).

Takes a high-level feature requirement through:

> **PM planning → Tech-lead technical plan → Joint review (with lessons check) → Engineer implementation → QA & Design verification → Docs cleanup**

…coordinated by a single orchestrator skill that spawns six specialised agents.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## What you get

| Piece | What it does |
|---|---|
| `skills/iteration-loop/SKILL.md` | The orchestrator. Slash-invokable as `/iteration-loop`. Drives every stage. |
| `agents/pm.md` | Writes the iteration plan from the user's requirement. |
| `agents/tech-lead.md` | Reviews the plan, appends the technical implementation section. Rejects vague or oversized plans. |
| `agents/engineer.md` | Implements the plan with tests on a feature branch. |
| `agents/designer.md` | Adds the Design section, then verifies shipped UI for visual consistency. |
| `agents/qa.md` | Plan-review gate + post-implementation acceptance verification (lint, tests, build, CI). |
| `agents/doc-gardener.md` | Closes out: moves the plan to `completed/`, copies forward lessons, fixes stale docs. |
| `docs/agent-guide/` | Architecture-rules and conventions starter docs, lessons log, role docs. |
| `docs/iterations/` | Where in-progress (`active/`) and shipped (`completed/`) iteration plans live. |
| `templates/design-context.md` | Starter for the designer's design-context file. |
| `install.sh` | One-shot installer — copies everything into a target project. |

---

## Quick start

```bash
git clone https://github.com/ttddlplp/SDLC-team.git
cd SDLC-team
./install.sh /path/to/your/project
```

Pass `--force` to overwrite existing files. Existing files are skipped by default.

The installer writes:

| Source | → Destination in your project |
|---|---|
| `skills/iteration-loop/` | `.claude/skills/iteration-loop/` |
| `agents/*.md` | `.claude/agents/` |
| `docs/agent-guide/` | `docs/agent-guide/` |
| `templates/design-context.md` | `docs/templates/design-context.md` |
| (creates) | `docs/iterations/active/` and `docs/iterations/completed/` |

After install, in Claude Code:

```
/iteration-loop add a "Save draft" button to the editor
```

The orchestrator handles the rest — writes the plan, runs reviews in parallel, gates on your approval, dispatches the engineer, then verifies before closing out.

---

## How the loop works

```
                     ┌──────────────────────────────────────┐
                     │  docs/iterations/active/             │
                     │     iteration_NNN_plan.md            │ ← single source of truth
                     │  (every agent reads & appends here)  │
                     └──────────────────────────────────────┘
                                    ▲
   1. PM writes plan ───────────────┤
   2. Tech-lead appends tech impl ──┤
   2b. Designer appends design ─────┤  (if UI-touching)
   3. Joint review (parallel) ──────┤  PM + Tech-lead + QA + Designer
                                    │  reads docs/agent-guide/lessons.md first
   4. Engineer implements ──────────┤  on a feature branch with tests
   5. Acceptance (parallel) ────────┤  QA + Designer + PM
   6. Lessons captured ─────────────┤
   7. Doc-gardener closes out ──────┘  moves plan → completed/, updates docs
```

Hard rules baked into the skill:

- **No tmp files.** All plan content lives in one file per iteration. No scratch markdown, no `notes.md`, no draft files. Every agent prompt repeats this.
- **Plan-mode gating.** Implementation never starts without explicit human approval at the end of Stage 3.
- **Lessons feed back in.** Stage 3 reads `docs/agent-guide/lessons.md`. Stage 6 captures new ones. Stage 7 copies them forward.
- **Splits oversized work.** If the tech-lead says the plan is too big, it's split into multiple tracked iterations and the loop runs once per piece.
- **Escalates clean.** If anything is vague, ambiguous, or stuck, the orchestrator stops and asks the user instead of guessing.

---

## Customise after installing

The bundle is intentionally generic — agent prompts say "the project's lint command" and "your CI workflow names" rather than naming a specific stack. To make the agents smarter for your project, fill these in:

1. **`docs/agent-guide/architecture-rules.md`** — list your hard architectural constraints (cross-app import bans, persistence boundaries, etc.). Tech-lead and engineer agents read this on every iteration.

2. **`docs/agent-guide/conventions.md`** — list your actual commands (lint, test, typecheck, build) and conventions. Engineer and QA agents read this before running checks.

3. **`design-context.md`** at the repo root — copy from `docs/templates/design-context.md` and fill in your product's design context (audience, brand personality, design system, principles). Designer agent reads this on every iteration.

4. **Browser tool for visual QA / design verification** — the agents look for `agent-browser` first, then fall back to whatever browser-automation tool you have. Install one or update the references inside `agents/qa.md` and `agents/designer.md`.

5. **CI-status command** — the engineer/QA agents call `/verify-ci` after pushing. Either install a `verify-ci` skill or replace the references with your own.

---

## Dependencies you'll want

These aren't bundled but the agents assume they exist:

- **Claude Code** with skills enabled.
- **Git**, since several agents reference `git diff`, branches, and CI.
- **`gh` CLI** for the QA agent's CI verification.
- **A browser tool** for the visual QA / designer acceptance steps. The agents look for `agent-browser` first, then fall back to whatever browser-automation tool you have. Install one, replace the references with your tool, or strip the visual checks and run source-only review.
- **A `verify-ci` skill** (or equivalent). The engineer/QA agents call `/verify-ci` after pushing — wire in your own CI-status command if you don't have it.

---

## Contributing

Issues and PRs welcome. Useful contributions:

- A `setup.sh` that prompts for your stack (`pnpm` / `npm` / `yarn` / `cargo` / `go`) and rewrites the conventions doc with concrete commands
- Variants for different stack conventions (monorepo vs flat, different test runners)
- Adapters for non-Claude Code agent runtimes
- Additional architectural-rules templates for common stacks (Next.js, Rails, FastAPI, etc.)

---

## License

MIT — see [LICENSE](LICENSE).
