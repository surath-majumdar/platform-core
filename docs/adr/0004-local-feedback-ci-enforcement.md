# 0004. Developer experience: fast feedback locally, enforcement in CI

**Status:** Accepted, December 2026

## Context
Developers want fast feedback; auditors need proof that every change passed the rules. When checks run only at push time, a developer waits for a full CI/CD run to learn that even a one-line text change broke something; that waiting is a real, mostly invisible cost to delivery. A check that only runs on a laptop, however, can be skipped.

## Decision
Run the same checks in two places. `make verify-local` (Gitleaks, Trivy, endpoint-test gate, tests) gives feedback in seconds and may be skipped. CI re-runs the checks plus the central OPA policies on every push to `main`; CI is the authoritative check and its run history is the audit record (who pushed, which commit, which checks passed, which image SHA was deployed).

## Consequences
- Most failures are caught before a push, so CI rarely fails.
- Enforcement does not depend on developer discipline.
- Checks run twice, and the two lists must be kept in step (the central OPA policies are not yet run locally).

## Alternatives considered
- **Pre-commit hooks only:** fast, but easy to bypass and leaves no audit trail.
- **CI only:** enforceable, but feedback arrives minutes later.
