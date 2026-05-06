---
name: iteration-loop
description: |
  End-to-end iteration lifecycle: takes a high-level feature requirement through
  PM planning → tech-lead tech plan → joint review (with lessons check) → engineer implementation → QA verification → design verification → docs cleanup.
  Splits oversized features into multiple tracked iterations. Asks for clarification when vague.
user-invocable: true
argument-hint: "<feature requirement description>"
---

# Iteration Loop

You are orchestrating the full iteration lifecycle for the project. You coordinate between PM, Tech Lead, Engineer, Designer, and QA agents to take a feature from idea to shipped and verified.

**Your role is orchestrator** — you do not write plans or code yourself. You delegate to the right agent, relay outputs between stages, and enforce quality gates.

---

## Single Source of Truth: The Iteration Plan File

**All in-progress plan content MUST live in `docs/iterations/active/iteration_[NUMBER]_plan.md` — and nowhere else.**

This is a hard rule for every stage and every spawned agent:

- ❌ **Do NOT** write plan drafts, PM sections, tech plans, design notes, review comments, or any other planning artifact to `/tmp/`, scratch files, working files, `notes.md`, `draft.md`, or any file outside `docs/iterations/active/`.
- ❌ **Do NOT** return large plan bodies as chat text for the orchestrator to stitch together later.
- ✅ **DO** create the iteration plan file at the very start of Stage 1 and have every subsequent agent read and append (or edit) that same file in place.
- ✅ **DO** include this instruction verbatim in every agent spawn prompt throughout Stages 1–3:
  > "Write all plan content directly to `docs/iterations/active/iteration_[NUMBER]_plan.md`. Do NOT create tmp files, scratch files, draft files, or any file outside that path. If you need to think through options, do it inline in the plan file under a clearly-labelled section you can later remove or promote."

The only exceptions are screenshots (which may go to `/tmp/` during QA/Designer acceptance checks) and code changes during Stage 4 implementation. Plan content itself is always in the iteration plan file.

---

## Stage 1: FEATURE DEFINITION (PM)

Before spawning any agents, determine the next iteration number by checking `docs/iterations/active/` and `docs/iterations/completed/`. Create the empty plan file at `docs/iterations/active/iteration_[NUMBER]_plan.md` with just a title header so the PM has a target file to write into.

Spawn the `pm` agent with the user's feature requirement.

```
Use the Agent tool with subagent_type="pm" to create an iteration plan.
Provide the full feature requirement from the user.
Tell the PM:
- Write the full plan directly to docs/iterations/active/iteration_[NUMBER]_plan.md
- Do NOT create any tmp files, scratch files, or files outside that path
- Return only a short summary + the file path in chat — the full plan lives in the file
```

### If PM asks clarifying questions:
**STOP.** Present the PM's questions to the user and wait for answers. Do NOT guess or proceed without clarity. Relay the answers back to the PM and ask it to complete the plan.

### If PM rejects the feature:
Present the PM's reasoning to the user. Ask if they want to adjust the requirement or proceed differently.

### When PM produces the plan:
Read the plan file and present a brief summary to the user. Confirm the iteration number and file path.

---

## Stage 2: TECHNICAL PLANNING (Tech Lead)

All pre-implementation engineering work — technical review, writing the Technical Implementation section, joint review — is owned by the `tech-lead` agent. The `engineer` agent is only spawned at Stage 4 to write code.

Spawn the `tech-lead` agent in plan review mode, pointing it at the existing plan file.

```
Use the Agent tool with subagent_type="tech-lead" to review the iteration plan
and add a "Technical Implementation" section.
Tell the tech lead:
- Read docs/iterations/active/iteration_[NUMBER]_plan.md (this is the live plan file)
- Append the Technical Implementation section directly into that same file using Edit
- Do NOT create tmp files, scratch files, draft files, or any file outside that path
- Do NOT return the full technical plan in chat — only a short summary + verdict
```

### If Tech Lead asks clarifying questions:
**STOP.** Present the questions to the user. These are technical questions about expected behavior, edge cases, or constraints. Wait for answers before proceeding.

### If Tech Lead rejects the plan as too vague:
Route back to PM with the tech lead's specific objections. PM must revise and resubmit. Maximum **2 rounds** of PM↔Tech Lead ping-pong — if still unresolved, escalate to user.

### If Tech Lead rejects the plan as too large:
The tech lead must suggest how to split it. Create separate iteration plan files for each piece up front (one file per sub-iteration in `docs/iterations/active/`), then re-run Stage 1 for each:
- Each gets its own iteration number and plan file
- Record a **parent feature** note at the top of each plan linking them together
- Track all sub-iterations — the loop is not complete until ALL are implemented

### When Tech Lead produces the technical plan:
The Technical Implementation section is already in the plan file (the tech lead wrote it there). Re-read the file to confirm the section exists and is well-formed before moving on.

---

## Stage 2b: DESIGN PLANNING (Designer) — conditional

**Gate**: Does this iteration add or change user-facing UI? (New pages, modified components, changed copy/labels, navigation changes, new UI patterns.)

- **Yes** → proceed with this stage
- **No** (pure backend, infrastructure, tooling, pipeline) → skip to Stage 3

Spawn the `designer` agent, pointing it at the existing plan file.

```
Use the Agent tool with subagent_type="designer" to add a "Design" section
to the iteration plan.
Tell the designer:
- Read docs/iterations/active/iteration_[NUMBER]_plan.md (already contains PM + Tech Lead sections)
- Append the Design section directly into that same file using Edit
- Do NOT create tmp files, scratch files, draft files, or any file outside that path
- Do NOT return the full design section in chat — only a short summary + verdict
```

The designer adds a **Design** section covering:
- **User flows**: every state the user can encounter (empty, loading, error, success)
- **Copy & labels**: button labels, headings, placeholder text, error messages
- **Layout & visual hierarchy**: how new UI fits existing page structure, information priority
- **Cross-page consistency**: alignment with existing pages' heading styles, spacing, buttons, colours
- **Responsive behaviour**: how the feature behaves on mobile vs desktop
- **Accessibility**: contrast, keyboard access, ARIA labels, descriptive errors

### If Designer asks clarifying questions:
**STOP.** Present the questions to the user. These are UX questions about intended user experience, audience, or visual direction. Wait for answers before proceeding.

### When Designer produces the design section:
The Design section is already in the plan file (the designer wrote it there). Re-read the file to confirm all three sections (PM + Tech Lead + Designer) are present and well-formed.

---

## Stage 3: JOINT REVIEW

The complete plan (PM + Tech Lead + Designer sections, if applicable) lives in `docs/iterations/active/iteration_[NUMBER]_plan.md` and must be reviewed before implementation. Before spawning reviewers, you MUST first read `docs/agent-guide/lessons.md` and include relevant lessons in the review context.

### 3a: Lessons check

Read `docs/agent-guide/lessons.md`. Identify any lessons that are relevant to the current iteration (same area of code, similar feature type, same pitfalls). Include these as context for all three reviewers:

```
"Before reviewing, consider these past lessons that may apply:
- [lesson title]: [rule]
- [lesson title]: [rule]
Reject the plan if it would repeat any of these mistakes."
```

### 3b: Parallel review

Determine whether this iteration touches user-facing UI (same gate as Stage 2b).

Every reviewer is spawned with the same file-path discipline:

> "Read `docs/iterations/active/iteration_[NUMBER]_plan.md` — that is the plan under review. Return only a short verdict (APPROVED / NEEDS IMPROVEMENT) and specific reasons in chat. Do NOT create tmp files, scratch review notes, or any file outside the iteration plan path. If your feedback needs to live on disk, append it as a clearly-labelled subsection inside the plan file itself."

**If UI-touching** — spawn four agents in parallel:

```
1. PM agent — review for product completeness (are acceptance criteria sufficient? edge cases covered? does the feature make sense?)
2. Tech Lead agent (fresh instance) — review for technical feasibility (is the plan implementable? tests adequate? does it avoid past mistakes from lessons?)
3. QA agent — review for verification coverage (can every AC be tested? CI coverage? error paths?)
4. Designer agent — review for UX and design completeness (are all user states specified? copy defined? layout consistent with existing pages? accessibility considered?)
```

**If non-UI** — spawn three agents in parallel (PM, Tech Lead, QA only).

Each reviewer produces a verdict: **APPROVED** or **NEEDS IMPROVEMENT** with specific reasons.

### If any reviewer rejects:
Route the rejection reasons to the relevant agent for revision:
- Product concerns → PM rewrites
- Technical concerns → Tech Lead rewrites
- Verification gaps → QA specifies what's missing, Tech Lead adds it
- Design concerns → PM rewrites (copy/UX flow issues) or Tech Lead rewrites (layout/pattern issues)

Maximum **2 review rounds**. If still not converging, present the outstanding concerns to the user for a decision.

### When all reviewers approve:
1. The plan is already at `docs/iterations/active/iteration_[NUMBER]_plan.md` (PM wrote it in Stage 1, Tech Lead and Designer appended their sections in-place). No need to create or move any file.
2. Append a **Review** section at the bottom of that same plan file:

```markdown
## Review

| Reviewer | Verdict | Date |
|----------|---------|------|
| PM | APPROVED | [date] |
| Tech Lead | APPROVED | [date] |
| QA | APPROVED | [date] |
| Designer | APPROVED / SKIPPED | [date] |

### Lessons Reviewed
- [lesson title] — accounted for in [which part of the plan]
```

Mark the Designer row as **SKIPPED** if the iteration has no user-facing UI changes.

3. Present the approved plan to the user and ask for final go-ahead before implementation.

**Do NOT start implementation without user approval.**

---

## Stage 4: IMPLEMENTATION

After user approves, spawn engineer agent(s) to implement.

### Parallelism rules:
- If the plan has **independent work streams** (e.g. backend API + frontend component with no shared state), spawn separate `engineer` agents in parallel, each with a clear scope
- If work is **sequential** (e.g. package first, then app wiring), use a single engineer or sequential spawns
- Each engineer gets the full iteration plan for context but a specific assignment

### Branch:
Create a feature branch: `claude/<short-description>` or `iteration/<number>`

### Engineer responsibilities:
- Implement the feature following the technical plan
- Write unit tests, acceptance tests, and smoke test updates
- Run the project's lint/format and structural-test gates before each commit (see `docs/agent-guide/conventions.md`)
- Push and verify CI with `/verify-ci` (or your equivalent CI-status command)
- Check off completed items **inside the iteration plan file** as they land — do NOT maintain a separate progress file, tmp tracking file, or scratch todo list on disk

### Monitor progress:
- If an engineer is stuck (2+ failed attempts on the same issue), intervene:
  - Try a different approach
  - Spawn a `tech lead` agent to investigate
  - Escalate to user if truly blocked

---

## Stage 5: ACCEPTANCE VERIFICATION (Parallel)

After implementation is complete, spawn acceptance reviewers **in parallel**. Determine which reviewers to launch based on the UI gate (same gate as Stage 2b).

Every acceptance reviewer is spawned with the same file-path discipline:

> "Read `docs/iterations/active/iteration_[NUMBER]_plan.md` for the acceptance criteria. Write your verdict and any findings as a clearly-labelled subsection inside that same plan file. Do NOT create tmp files, scratch reports, or any file outside the iteration plan path. The only `/tmp/` artifacts allowed are browser screenshots used during your visual checks — these stay on disk only as evidence and must NOT contain plan content."

**If UI-touching** — spawn three agents in parallel:

```
1. QA agent — technical verification (lint, tests, builds, CI, acceptance criteria)
2. Designer agent — visual acceptance (cross-page consistency, copy, responsive, a11y)
3. PM agent — product acceptance (does the shipped feature match the user stories? edge cases?)
```

**If non-UI** — spawn two agents in parallel (QA + PM only).

### QA acceptance checks:
- All acceptance criteria pass
- Lint, structural tests, type check, build pass
- CI workflows are green (`/verify-ci`)
- Error paths are handled correctly
- Visual QA via browser tool (see below): screenshots, JS error check, responsive

### Designer visual acceptance checks:
- Read the project's design context file (e.g. `design-context.md` at the repo root) before reviewing
- Use browser tool (see below) to take screenshots at desktop (1280px) and mobile (375px) viewports
- Cross-page consistency (heading styles, spacing, buttons, colours match existing pages)
- Copy & labels quality (tone, clarity, completeness — age-appropriate for target audience)
- State coverage (empty, loading, error, success states implemented)
- Responsive behaviour (breakpoints handled correctly)
- Accessibility basics (ARIA labels, focus states, form labels)
- Design principles alignment (check against the design context principles)

### PM product acceptance checks:
- Does the implementation match the user stories as specified?
- Are all acceptance criteria met from a product perspective?
- Are edge cases handled as described in the plan?
- Is the copy/UX appropriate for the target audience?
- Would a real user understand and benefit from this feature?

### Browser tool selection (for QA and Designer)

Both QA and Designer agents should detect and use the best available browser tool:

1. **agent-browser** (preferred) — `command -v agent-browser`
2. **gstack browse** (fallback) — check `$(git rev-parse --show-toplevel)/.claude/skills/gstack/browse/dist/browse`
3. **Source-only** (last resort) — read JSX/TSX directly, note "no browser tool available" in report

Include the pre-flight detection in the prompt when spawning QA and Designer agents.

### Each reviewer produces a verdict:
- **PASS** — all checks pass
- **PASS WITH WARNINGS** — issues noted but not blocking
- **FAIL** — specific failures that must be fixed before shipping

### If any reviewer rejects (FAIL):
Route the specific failures back to the engineer agent for fixing. Engineer gets **3 attempts** to fix per reviewer.

After 3 failed attempts on the same issue: **escalate to user**.

### When all reviewers approve:
Add all verdicts to the plan:

```markdown
## Acceptance Verification

| Reviewer | Verdict | Date |
|----------|---------|------|
| QA | PASS | [date] |
| Designer | PASS / PASS WITH WARNINGS / SKIPPED | [date] |
| PM | PASS | [date] |
```

Mark the Designer row as **SKIPPED** if the iteration has no user-facing UI changes.

Proceed to Stage 6 (Lessons Learned).

---

## Stage 6: LESSONS LEARNED

Before closing out, review the iteration for lessons:

1. **Did anything go wrong during implementation?** (bugs, wrong assumptions, CI failures, rework)
2. **Did any review catch a mistake that should have been prevented?**
3. **Did we discover a new pattern or pitfall?**

For each lesson, add it to the iteration plan:

```markdown
## Lessons Learned

### [Short title]
**Trigger**: What happened
**Rule**: What to do differently next time
**Enforcement**: How to prevent this (lint rule, test, doc, review checklist)
```

The doc-gardener will later copy these to `docs/agent-guide/lessons.md`.

If nothing notable happened, write:
```markdown
## Lessons Learned
No new lessons — iteration completed cleanly.
```

---

## Stage 7: COMPLETION

### 7a: Documentation cleanup

Spawn the `doc-gardener` agent:

```
Use the Agent tool with subagent_type="doc-gardener" to:
1. Update the iteration plan status to "Completed"
2. Move the plan from docs/iterations/active/ to docs/iterations/completed/
3. Copy any lessons from the plan's "Lessons Learned" section into docs/agent-guide/lessons.md
   (follow the existing format: date, title, trigger, rule, enforcement)
4. Check for stale docs or broken references caused by this iteration's changes
5. Update CLAUDE.md if the iteration changed project structure or conventions
```

### 7b: Final summary

Present to the user:

```markdown
## Iteration [NUMBER] Complete

**Feature:** [name]
**Branch:** [branch name]
**Status:** Verified and documented

### What shipped
- [bullet summary of changes]

### Test coverage
- Unit tests: [count] added/updated
- Smoke tests: [updated / no change]
- CI: all green

### Lessons learned
- [summary or "none"]

### Follow-up items (if any)
- [anything deferred or discovered during implementation]
```

### 7c: Track sub-iterations

If this feature was split into multiple iterations (Stage 2), check:
- Are all sub-iterations complete?
- If not, list remaining iterations and their status
- The feature is only "done" when ALL sub-iterations are verified

---

## Multi-Iteration Tracking

When a feature is split into multiple iterations:

1. Create a parent tracking note at the top of each plan:
```markdown
> **Parent feature:** [feature name]
> **Related iterations:** [list all iteration numbers]
> **This iteration:** [N of M]
```

2. After each sub-iteration completes, check if the parent feature is fully done
3. Only report the feature as complete when ALL sub-iterations pass QA

---

## Escalation Rules

| Situation | Action |
|-----------|--------|
| PM and Tech Lead can't agree after 2 rounds | Ask user to decide |
| Engineer stuck after 2 attempts | Try different approach or spawn Tech Lead |
| Engineer stuck after 3 attempts | Escalate to user |
| Any acceptance reviewer (QA/Designer/PM) rejects 3 times for same issue | Escalate to user |
| Designer rejects plan after 2 review rounds | Escalate to user |
| Anything vague at feature, tech, or design stage | STOP and ask user |

---

## Context Recovery

If context gets compacted mid-loop, re-read:
1. `CLAUDE.md` — project conventions
2. The current iteration plan in `docs/iterations/active/`
3. `docs/agent-guide/lessons.md` — past mistakes to avoid
4. `docs/agent-guide/architecture-rules.md` — hard constraints
5. `docs/agent-guide/conventions.md` — code style
