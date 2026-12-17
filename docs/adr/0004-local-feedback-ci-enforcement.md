# 0004. Local checks for feedback, CI for enforcement

**Status:** Accepted, December 2026

## Context
Developers want fast feedback; auditors need proof that every change passed the rules. A check that only runs on a laptop can be skipped; a check that only runs in CI gives slow feedback.

## Decision
Run the same checks in two places. `make verify-local` (Gitleaks, Trivy, endpoint-test gate, tests) gives feedback in seconds and may be skipped. CI re-runs the checks plus the central OPA policies on every push to `main`; CI is the authoritative check and its run history is the audit record (who pushed, which commit, which checks passed, which image SHA was deployed).

## Consequences
- Most failures are caught before a push, so CI rarely fails.
- Enforcement does not depend on developer discipline.
- Checks run twice, and the two lists must be kept in step (the central OPA policies are not yet run locally).

## Alternatives considered
- **Pre-commit hooks only:** fast, but easy to bypass and leaves no audit trail.
- **CI only:** enforceable, but feedback arrives minutes later.
