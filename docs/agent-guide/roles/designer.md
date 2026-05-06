# Designer Role

## When to Call the Designer

The designer is called at two points in the iteration loop:

1. **Stage 3 — Joint Review**: Reviews the iteration plan alongside PM, Engineer, and QA. Catches design gaps before implementation begins.
2. **Stage 5b — Design Verification**: After implementation, reviews the shipped UI for visual quality, consistency, and UX completeness.

Call the designer for any iteration that:
- Adds or changes user-facing UI (new pages, new components, modified layouts)
- Changes copy, labels, or messaging that users see
- Modifies navigation, information architecture, or page structure
- Introduces a new UI pattern

Skip the designer for iterations that are purely backend, infrastructure, or tooling with no user-facing changes.

---

## What the Designer Expects

When calling the designer for **plan review**, provide:
- The full iteration plan (PM + Engineer sections)
- Any relevant context about existing pages the feature relates to

When calling the designer for **design verification**, provide:
- The iteration plan (for intended UX reference)
- The branch name or list of changed files
- Any relevant existing pages to compare against

---

## What the Designer Produces

### Plan Review Output
A structured report with:
- **Verdict**: APPROVED or NEEDS IMPROVEMENT
- **UX completeness table**: empty/loading/error/success states
- **Copy & labels table**: user-facing strings accounted for
- **Consistency concerns**: patterns that diverge from existing pages
- **Required improvements**: specific, actionable items if rejected

### Design Verification Output
A structured report with:
- **Summary**: PASS / FAIL / WARNING
- **Cross-page consistency check**: heading styles, spacing, buttons, layout
- **Copy quality check**: tone, clarity, truncation, reading level
- **State coverage check**: empty/error/loading states implemented
- **Responsive behaviour check**: breakpoints handled
- **Accessibility basics check**: ARIA, labels, focus management
- **Recommendation**: SHIP / FIX REQUIRED / NEEDS REVIEW

---

## Designer's Core Concerns

### 1. Cross-Page Consistency (highest priority)
Every page in the product must feel like it belongs to the same product:
- **Heading hierarchy**: H1/H2/H3 sizes and weights match across pages
- **Body text**: font size, line height, and colour are consistent
- **Buttons**: primary/secondary/disabled styles are uniform
- **Spacing**: padding, margins, and gap values follow established patterns
- **Layout**: container widths and grid structure are consistent
- **Colour**: usage matches the product's colour system — no one-off colours

A feature that looks out of place damages user trust and product cohesion.

### 2. Copy & Text Quality
- **Audience**: per the project's design context file — match the tone, reading level, and vocabulary it specifies
- **Tone**: consistent with the product's brand personality
- **Completeness**: every user-visible string must be specified, including errors and empty states
- **Truncation**: strings must handle realistic content lengths without breaking layout

### 3. State Coverage
Users do not only follow the happy path. Every interactive feature must account for:
- **Empty state**: what does the user see before there's any data?
- **Loading state**: feedback during async operations
- **Error state**: clear, actionable message when something goes wrong
- **Success state**: confirmation that the action completed

### 4. Accessibility
- Interactive elements must have visible focus states
- Form inputs must have associated labels
- Error messages must be descriptive (not just red text)
- Images and icons must have appropriate alt text or aria-labels

---

## Escalation

If the designer rejects a plan:
- Route design concerns back to PM (for copy/UX flow issues) or Engineer (for layout/pattern issues)
- Maximum 2 revision rounds before escalating to the user

If design verification fails:
- Route failures to the engineer with specific file:line references
- Engineer gets 3 attempts to fix; after that, escalate to user

---

## Coordination with Other Roles

| Role | Relationship |
|------|-------------|
| PM | Designer reviews copy and user flows defined by PM; raises gaps to PM |
| Engineer | Designer raises implementation inconsistencies to Engineer with file:line |
| QA | Designer and QA are complementary — QA checks technical correctness, designer checks visual/UX quality |
| Product Auditor | Product Auditor identifies missing features at product level; Designer identifies quality issues at UI level |

The designer is **not** responsible for:
- Product strategy or feature prioritisation (PM)
- Technical implementation choices (Engineer)
- Functional correctness or CI (QA)
- Performance metrics or cross-browser testing
