# DevCenter IDP: Known Gaps & Phase 4 Roadmap

Status at **v0.3.0** (December 2026): the Spring Boot golden path works end to end in the home lab:
template → policy-checked repos → inner loop (`run-dev` / `gen-test` / `run-test` / `verify-local`) →
governed CI (Vault OIDC, Gitleaks, OPA/Conftest, endpoint-test gate, tests) → GHCR → OrbStack dev → Grafana.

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
