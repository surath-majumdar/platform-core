# 0005. Built-in test automation with deterministic baseline tests

**Status:** Accepted, December 2026

## Context
The goal was that every new endpoint has a test, and that tests run automatically, without relying on developer discipline. A governance gate needs a result that is the same every time. AI assistants (Copilot, Claude) can write tests, but only when asked, their output varies between runs, and it needs review, so they were not chosen as the mechanism.

## Decision
A platform script (`gen-endpoint-tests.sh`) scans for GET endpoints and writes a baseline test for each one without a test: HTTP 200, JSON, and the governance fields (`service`, `costCenter` in `CC-XXXX` format, `status`). Existing tests are never overwritten. `make run-test` runs the whole suite. A `--check` mode fails locally and in CI if any endpoint has no test. Developers add business assertions on top; the template ships a rules file (`.github/copilot-instructions.md`) for teams that use an AI assistant to do so.

## Consequences
- Every GET endpoint has a test from the moment it exists; the gate is predictable and free to run.
- Baseline tests check the contract, not business logic; that remains the developer's (or AI's) job.
- Endpoints with path variables and non-GET methods need hand-written tests for now.

## Alternatives considered
- **AI-generated tests on every change:** richer tests, but non-deterministic, costly and unsuitable as a gate.
- **Coverage threshold only:** enforces quantity of tests, not that each endpoint is tested.
