# DevCenter: a governed Internal Developer Platform

> **Platform engineers build and test templates locally; developers self-serve from a shared, governed portal; the same checks run locally for fast feedback and again in CI for enforcement and audit; and every service lands in dev with HTTPS and monitoring, without writing any of that themselves.**

DevCenter is a Backstage-based internal developer platform built around **one golden path done properly**: a governed Spring Boot microservice. It runs end to end on a local Kubernetes cluster (OrbStack) and is designed the way an enterprise platform team would run it. New golden paths are added as adoption grows; each follows the same pattern.

**[Demo video](https://surath-majumdar.github.io/projects/devcenter/)** · **Version:** v0.4.0 (December 2026) · **Author:** Surath Majumdar, Senior Platform Engineer

---

## Enterprise problems and how DevCenter solves them

| Problem in a typical enterprise | How DevCenter solves it | Where |
| --- | --- | --- |
| New services take days to set up and each team does it differently | A self-service template creates an app repo and an infra repo, registers the service with its owning team, and deploys it to dev | [`idp/templates/spring-boot-dual-repo-template`](idp/templates/spring-boot-dual-repo-template) |
| Governance is a manual review that slows teams down | Policy-as-code (OPA/Rego) runs automatically on Day 0 (create), Day 1 (every change) and in CI; rules live in a separate, centrally owned repo | [`platform-governance-policies`](https://github.com/surath-majumdar/platform-governance-policies) |
| Secrets end up in code and long-lived CI credentials | Gitleaks locally and in CI; CI authenticates to HashiCorp Vault with OIDC and mints a short-lived GitHub App token | [`skeleton-app/.github/workflows/ci.yml`](idp/templates/spring-boot-dual-repo-template/skeleton-app/.github/workflows/ci.yml) |
| New endpoints ship without tests | `make gen-test` writes a baseline test for every untested GET endpoint; a gate fails locally and in CI if any endpoint has no test | [`scripts/gen-endpoint-tests.sh`](idp/templates/spring-boot-dual-repo-template/skeleton-app/scripts/gen-endpoint-tests.sh) |
| Cloud cost can't be attributed to a team | Every namespace and deployment must carry a valid `cost-center` label; the Terraform plan is checked before apply | `policies/infra/cost_center.rego` |
| Monitoring is added late, if at all | Each service gets a ServiceMonitor; request metrics appear in Grafana with no developer code | [`skeleton-infra/modules/k8s-microservice`](idp/templates/spring-boot-dual-repo-template/skeleton-infra/modules/k8s-microservice) |
| Internal services run on plain HTTP | Every deployed service, Grafana and Prometheus get HTTPS automatically (Traefik + cert-manager); HTTP redirects to HTTPS platform-wide | [`argocd/apps`](argocd/apps) |
| Ownership disputes between teams slow everything down | Decentralized ownership, central guardrails: one owner per repo and folder (CODEOWNERS), real owning teams in the catalog | [`CODEOWNERS`](CODEOWNERS) |

## How it works

```mermaid
flowchart LR
  subgraph P[Platform team]
    T[Build template<br/>local mode, http] --> G[Push to GitHub main]
    G --> D[Shared devcenter<br/>https]
  end
  subgraph Dev[Developer]
    D --> C[Create service<br/>Day-0 policy check]
    C --> L[Inner loop, http<br/>run-dev, gen-test,<br/>run-test, verify-local]
    L --> U[git push]
  end
  subgraph A[Automated: CI + cluster]
    U --> CI[CI checks + audit<br/>Gitleaks, OPA, tests,<br/>endpoint gate]
    C --> IC[Infra CI<br/>plan, FinOps policy, apply]
    CI --> R[Deployed to dev<br/>HTTPS via Traefik]
    IC --> R
    R --> M[Grafana<br/>metrics via ServiceMonitor]
  end
```

1. **Platform team** develops a template locally (`./start-backend.sh local`), tests it and pushes it. In an enterprise the push is a reviewed pull request.
2. **Developers** open the shared portal (`./start-backend.sh github` stands in for an in-cluster service), pick the template and an owning team. The template checks policies before any repo is created.
3. **The infra repo deploys itself:** Terraform plan, FinOps policy, apply on every push.
4. **Developers work locally over HTTP:** `make run-dev` → add an endpoint → `make gen-test` → `make run-test` → `make verify-local`.
5. **On push, CI re-runs every check where it cannot be skipped,** records it, builds a non-root image, pushes it to GHCR and rolls it out.
6. **The service is live in dev over HTTPS with monitoring in Grafana.** Promotion to higher environments is the next phase.

## Governance across the service lifecycle

| Stage | Where | Checks |
| --- | --- | --- |
| Day 0: create | Template run in devcenter | OPA/Conftest on `Dockerfile` and `catalog-info.yaml` before repos exist; FinOps policy on the first infra apply |
| Day 1: change (local) | `make verify-local` | Gitleaks, Trivy (Dockerfile), endpoint-test gate, all tests (fast feedback, can be skipped) |
| Day 1: change (CI) | Push to `main` | Vault OIDC, Gitleaks, central OPA policies, endpoint-test gate, tests; infra: fmt, validate, plan, FinOps policy, apply (authoritative, recorded) |
| Day 2: run | Cluster | Argo CD self-heal on platform add-ons, automatic certificate renewal, HTTPS-only ingress, per-service metrics |

## Who owns what

| Owner | Owns | Where |
| --- | --- | --- |
| Platform team | devcenter, golden-path templates, cluster add-ons, GitOps bootstrap | `platform-core`: `/idp/`, `/argocd/` |
| Governance team | Policy-as-code rules | `platform-governance-policies` (separate repo) |
| Observability team | Prometheus, Grafana | `platform-core/observability/` |
| Security team | Certificate authority and issuers | `platform-core/platform-config/cert-manager/` |
| Development teams | Their service code, tests and infra settings | `smtech-io/<service>-app`, `smtech-io/<service>-infra` |

## Design decisions

Short records of why the platform is built this way: [`docs/adr`](docs/adr).

1. [One golden path before many](docs/adr/0001-one-golden-path-first.md)
2. [Governance rules in a separate repo, pulled at run time](docs/adr/0002-governance-as-separate-repo.md)
3. [Decentralized ownership, central guardrails](docs/adr/0003-decentralized-ownership.md)
4. [Developer experience: fast feedback locally, enforcement in CI](docs/adr/0004-local-feedback-ci-enforcement.md)
5. [Built-in test automation with deterministic baseline tests](docs/adr/0005-deterministic-baseline-tests.md)
6. [HTTPS by default with Traefik and cert-manager](docs/adr/0006-https-by-default.md)
7. [Observability built in, not bolted on](docs/adr/0007-observability-built-in.md)

## Known gaps and roadmap

The lab makes deliberate trade-offs; each has an enterprise target. See [`idp/KNOWN_GAPS.md`](idp/KNOWN_GAPS.md), including the decentralization roadmap: reusable CI workflows owned by the platform team, Argo CD ApplicationSet with a project per team, a central versioned Terraform module, and admission policies in the cluster. Next golden paths: Kafka producer/consumer, Python service.

## Technology

Backstage 1.56 · Spring Boot 3.3 / Java 21 · GitHub Actions (self-hosted OrbStack runner + hosted) · HashiCorp Vault + External Secrets Operator · OPA / Conftest · Gitleaks · Trivy · Terraform 1.9 · Argo CD (app of apps) · Traefik 41.3 · cert-manager 1.21 · kube-prometheus-stack (Prometheus, Grafana) · GHCR · OrbStack Kubernetes

## Repository map

| Path | Contents |
| --- | --- |
| [`idp/devcenter`](idp/devcenter) | Backstage app; `start-backend.sh` (local or GitHub mode) |
| [`idp/templates/spring-boot-dual-repo-template`](idp/templates/spring-boot-dual-repo-template) | The golden path: app skeleton, infra skeleton (Terraform), Argo CD registration |
| [`argocd`](argocd) | GitOps bootstrap and cluster add-ons (Traefik, cert-manager, observability) |
| [`observability`](observability) | kube-prometheus-stack with HTTPS ingress |
| [`platform-config/cert-manager`](platform-config/cert-manager) | ClusterIssuer backed by the lab CA |
| [`scripts`](scripts) | One-time CA bootstrap |

Developer workflow inside a generated service: [`DEV_WORKFLOW.md`](idp/templates/spring-boot-dual-repo-template/skeleton-app/docs/DEV_WORKFLOW.md).
