# DevCenter IDP: Known Gaps & Phase 4 Roadmap

Status at **v0.4.0** (December 2026): the Spring Boot golden path works end to end in the home lab:
template → policy-checked repos → inner loop (`run-dev` / `gen-test` / `run-test` / `verify-local`) →
governed CI (Vault OIDC, Gitleaks, OPA/Conftest, endpoint-test gate, tests) → GHCR → OrbStack dev over HTTPS → Grafana over HTTPS.

The gaps below are known and deliberate for a lab at this stage. Each lists the enterprise target.

| # | Area | Current state (lab) | Enterprise target / Phase 4 |
|---|------|---------------------|-----------------------------|
| 1 | GitOps | Argo CD syncs `k8s/base` from the infra repo, which still deploys an nginx placeholder into `<service>`; the real app runs in `<service>-dev` via Terraform + `kubectl rollout restart`. | One deployment path: CI writes the image SHA into the infra repo, Argo CD syncs it. Remove the placeholder. |
| 2 | Image tags | Rollout uses `:latest` + restart. | Deploy the immutable `:<git-sha>` tag for traceability and rollback. |
| 3 | Secrets | App secrets reach the pod as env vars (`envFrom: secretRef`); platform secrets (e.g. Grafana admin) are Kubernetes Secrets. | App secrets read at runtime from Vault (Spring Cloud Vault / Vault Agent); Grafana SSO; etcd encryption at rest; RBAC on Secrets. |
| 4 | Branch protection | Off: GitHub Free does not allow it on private repos (`protectDefaultBranch: false`). | Protected `main`, 1 approving review, CI governance job as a required status check. |
| 5 | Supply chain | Trivy scans the Dockerfile (pre-commit) only; Gitleaks/Conftest downloaded without checksum verification. | Trivy image CVE scan in CI, SBOM (Syft), keyless signing (cosign), admission policy allowing only signed images. |
| 6 | Test generation | Baseline tests generated for GET endpoints without path variables. | Cover POST/PUT/DELETE and path variables; JaCoCo coverage gate; AI-assisted business-logic tests (`make ai-gen-test`). |
| 7 | Developer portal | Backstage Kubernetes plugin not configured; guest sign-in. | Kubernetes tab per service (OrbStack cluster), GitHub sign-in with owner-based permissions. |
| 8 | Environments | Dev only. | dev → staging → prod promotion with approval gates. |
| 9 | Container user | Dockerfile runs as `nobody`, pod spec forces UID 1000. | One consistent non-root UID. |
| 10 | TLS | HTTPS everywhere outside local runs (devcenter GitHub mode, services, Grafana, Prometheus), signed by a local mkcert CA trusted on this Mac; CA key loaded into the cluster by a bootstrap script. | ClusterIssuer pointing at Let's Encrypt (ACME) or the corporate PKI (e.g. Vault PKI); devcenter deployed in-cluster behind the same ingress. |

## Decentralization roadmap

Principle: **decentralized ownership, central guardrails.** Teams own their services, pipelines and
dashboards; the platform team owns the paved road; governance owns the rules. Every boundary has one owner.

| # | Today (lab) | Friction it causes at scale | Target |
|---|-------------|-----------------------------|--------|
| D1 | CI pipeline and governance scripts are copied into every app repo (`ci.yml`, `gen-endpoint-tests.sh`). | Developers can edit or remove governance steps; every pipeline change means touching every service repo. | Platform-owned **reusable workflows** (`uses: smtech-io/platform-ci/...@v1`); app repos keep a thin caller and choose when to upgrade. Org-required workflows on GitHub Enterprise. |
| D2 | Each new service opens a PR into `platform-core/argocd/apps`. | The platform team becomes a merge queue for every new service. | Argo CD **ApplicationSet** auto-discovers `*-infra` repos; one **AppProject per team** limits each team to its own namespaces and repos. Removes the nginx placeholder (gap 1). |
| D3 | The Terraform module is copied into every infra repo. | Fixes (e.g. the HTTPS ingress) reach new services only; existing ones drift. | Central, versioned **module repo**; services pin `?ref=vX.Y.Z` and upgrade on their own schedule. |
| D4 | Platform repos live under a personal account; owners are one person. | Ownership breaks when a person leaves. | Move to the organization; CODEOWNERS and catalog groups point at real teams synced from the identity provider. |

## Next golden paths (added as adoption grows)

One template done right first; new templates follow the same pattern and justify platform-team growth.
- Kafka producer/consumer service (topic + schema registered via policy-checked self-service)
- Python service
