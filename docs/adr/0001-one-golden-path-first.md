# 0001. One golden path before many

**Status:** Accepted, December 2026

## Context
A platform team is tempted to offer many templates early. Each half-finished template needs support, and developers judge the whole platform by its weakest path. Platform adoption depends on trust in the first experience.

## Decision
Build one golden path completely, a governed Spring Boot service, covering creation, the inner loop, CI, deployment over HTTPS, monitoring and ownership. Add templates (Kafka, Python) only as adoption creates demand.

## Consequences
- The pattern is proven before it is copied: later templates reuse the same governance, pipeline and deployment design.
- Demand for new templates becomes the evidence for growing the platform team.
- Teams outside the first golden path wait longer for support.

## Alternatives considered
- **Many thin templates at once:** broader coverage, but each is incomplete and the governance story is inconsistent across them.
