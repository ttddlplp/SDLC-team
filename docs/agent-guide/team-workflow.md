# Agent Team Workflow

How the iteration-loop agent team coordinates to ship a feature.

## The Iteration Loop

Invoke with `/iteration-loop <feature description>`. The cycle:

1. **PM PLAN** — `pm` agent writes the iteration plan file (problem, user stories, acceptance criteria, scope)
2. **TECH PLAN** — `tech-lead` agent appends the Technical Implementation section
3. **DESIGN PLAN** (UI features only) — `designer` agent appends the Design section
4. **JOINT REVIEW** — PM + Tech-lead + QA + Designer (parallel) review against past lessons
5. **APPROVE** — Human reviews and approves the locked plan before implementation starts
6. **IMPLEMENT** — `engineer` agent(s) implement changes on a feature branch with tests
7. **ACCEPTANCE** — QA + Designer + PM (parallel) verify the shipped feature
8. **LESSONS** — Capture what was learned for `docs/agent-guide/lessons.md`
9. **COMPLETE** — `doc-gardener` moves the plan to `completed/`, syncs forward lessons, fixes stale docs

## Roles

| Role | Agent Definition | What They Do |
|------|-----------------|-------------|
| Orchestrator | `iteration-loop` skill | Drives the lifecycle, spawns agents, gates each stage |
| PM | `.claude/agents/pm.md` | Writes the plan from a feature requirement; product gate |
| Tech Lead | `.claude/agents/tech-lead.md` | Reviews + writes technical implementation; architecture gate |
| Engineer | `.claude/agents/engineer.md` | Implements with tests on a feature branch |
| Designer | `.claude/agents/designer.md` | UX completeness + visual acceptance |
| QA | `.claude/agents/qa.md` | Verification gate (lint, tests, build, CI, acceptance criteria) |
| Doc Gardener | `.claude/agents/doc-gardener.md` | Closes out: moves plan, copies forward lessons, fixes stale docs |

## Communication

Agents append their sections to the same iteration plan file (`docs/iterations/active/iteration_NNN_plan.md`) — that file is the single source of truth. Short verdicts and summaries go in chat; the plan file holds the full content.

When agents need to talk to the orchestrator or to each other:

- **Engineer → Orchestrator**: Progress updates, blockers
- **QA → Orchestrator**: Pass/fail summary with run URLs
- **QA → Engineer**: Specific failure details (file, line, error)
- **Designer → Orchestrator**: Plan-review verdicts, verification reports
- **Designer → Engineer**: UI inconsistencies with file:line references

## Verification by Component

The QA agent should map changed paths to apps and CI workflows. Document your project's mapping here:

| Changed Folder | How to Verify |
|---------------|--------------|
| `<app-folder-1>/` | Build + smoke tests, expect `<workflow-name-1>` CI |
| `<app-folder-2>/` | Build + smoke tests, expect `<workflow-name-2>` CI |
| `<shared-package>/` | Test both consuming apps, expect both CI workflows |

### Smoke Tests

Post-deploy smoke tests should run automatically in CI after preview deploys. They are a **hard gate** for acceptance — if smoke tests fail, the change is not verified.

## Escalation Rules

- **3-Strike Rule**: After 3 failures on the same issue, escalate to human
- **Blocker Protocol**: If an agent is stuck, message the orchestrator immediately — don't spin
- **Human Gate**: Implementation NEVER starts without explicit human approval at the end of Stage 3

## Using Agents Individually

You don't have to run the full loop. Individual agents can be spawned for one-off tasks:

```
# Verify current branch
Use Agent tool with subagent_type="qa"

# Fix stale docs
Use Agent tool with subagent_type="doc-gardener"

# Have the designer review a single page
Use Agent tool with subagent_type="designer"
```
