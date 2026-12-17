# 0005. Deterministic baseline tests instead of AI-generated tests

**Status:** Accepted, December 2026

## Context
The goal was that every new endpoint has a test without relying on developer discipline. AI assistants (Copilot, Claude) can write tests, but only when asked, their output varies between runs, and it needs review. A governance gate needs a result that is the same every time.

## Decision
A platform script (`gen-endpoint-tests.sh`) scans for GET endpoints and writes a baseline test for each one without a test: HTTP 200, JSON, and the governance fields (`service`, `costCenter` in `CC-XXXX` format, `status`). Existing tests are never overwritten. A `--check` mode fails locally and in CI if any endpoint has no test. AI assistants extend the baseline with business assertions, guided by a rules file shipped with the template (`.github/copilot-instructions.md`).

## Consequences
- Every GET endpoint has a test from the moment it exists; the gate is predictable and free to run.
- Baseline tests check the contract, not business logic; that remains the developer's (or AI's) job.
- Endpoints with path variables and non-GET methods need hand-written tests for now.

## Alternatives considered
- **AI-generated tests on every change:** richer tests, but non-deterministic, costly and unsuitable as a gate.
- **Coverage threshold only:** enforces quantity of tests, not that each endpoint is tested.
