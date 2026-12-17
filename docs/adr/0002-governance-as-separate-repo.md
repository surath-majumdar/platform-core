# 0002. Governance rules in a separate repo, pulled at run time

**Status:** Accepted, December 2026

## Context
If policy files are copied into every service repo, teams can edit them, copies drift, and a rule change needs a pull request to every repo. The team that owns the rules is not the team that owns the platform code.

## Decision
Keep all OPA/Rego policies in `platform-governance-policies`, owned by the governance team through its own CODEOWNERS. Templates, local scripts and CI pull the policies at run time (`conftest --update git::...`) instead of storing them.

## Consequences
- One source of rules; a policy change reaches every service on its next run.
- The governance team changes rules without touching any service or platform repo.
- Pipelines depend on the policy repo being reachable; a breaking rule change affects every service at once, so policy changes need review and, at scale, versioned releases.

## Alternatives considered
- **Policies inside each service repo:** works offline, but drifts and can be edited by the teams it governs.
- **Policies inside the platform repo:** central, but mixes two owners in one repo.
