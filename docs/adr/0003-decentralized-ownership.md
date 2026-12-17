# 0003. Decentralized ownership, central guardrails

**Status:** Accepted, December 2026

## Context
In a new organization, friction between teams usually comes from unclear ownership: who approves a change, who fixes a broken pipeline, who owns monitoring. A platform team that owns everything becomes a bottleneck; one that owns nothing cannot keep standards.

## Decision
Every boundary has exactly one owner. Development teams own their services, infra settings and dashboards. The platform team owns the paved road (portal, templates, cluster add-ons). The governance team owns the rules. Observability and security own their folders. Ownership is recorded in CODEOWNERS and as owning groups in the catalog; observability is its own GitOps domain with its own Argo CD app.

## Consequences
- Routine work never waits on another team; reviews go to the owner of the changed path.
- New domains (logging, tracing) slot into their owner's folder and sync automatically.
- Some controls still live in developer-owned repos today (CI file, test script); the roadmap moves them to platform-owned reusable workflows and in-cluster admission policies.

## Alternatives considered
- **Central platform team owns everything:** consistent, but every change queues behind one team.
- **Full team autonomy without guardrails:** fast, but standards and compliance diverge.
