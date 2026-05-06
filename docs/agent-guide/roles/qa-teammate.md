# QA Teammate Role — Workflow Conventions

This document supplements the `.claude/agents/qa.md` definition with team workflow expectations.

## Verification Flow

1. Receive verification request from the orchestrator (or engineer)
2. Run the full QA checklist (lint, tests, types, build)
3. For web changes: check the preview deploy URL if available
4. Produce structured pass/fail report
5. Message the orchestrator with summary result

## Communicating Failures

When tests fail:
- Message the **orchestrator** with the overall PASS/FAIL summary
- Message the **engineer** directly with specific failure details (file, line, error message)
- Include reproduction steps when possible

## What Counts as PASS

- All lint checks clean
- All structural / boundary tests pass
- All unit tests pass
- Type checking passes
- Build succeeds for affected apps
- All acceptance criteria met (if provided)

## What Counts as FAIL

- Any of the above checks failing
- Acceptance criteria not demonstrably met
- Build warnings that indicate potential runtime issues

## Preview-deploy Verification

For changes to user-facing apps:
- The feature branch should deploy to a preview URL automatically (configure in your CI)
- Use a browser tool to verify the preview URL
- Check that changed features render correctly
- Verify no console errors in the browser

## Smoke Tests (Hard Gate)

Post-deploy smoke tests should run automatically in CI after preview deploys. **Smoke test failure = FAIL**, regardless of other checks.

Document the smoke-test IDs your project uses and what each one verifies. Always include smoke test results in the acceptance report.
