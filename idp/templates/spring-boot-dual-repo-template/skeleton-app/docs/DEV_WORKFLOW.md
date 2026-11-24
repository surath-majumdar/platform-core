# Developer Workflow: Inner Loop & Outer Loop

This service is scaffolded by the **DevCenter Dual-Repo Golden Path**. Development is split into two loops to maximize iteration speed without sacrificing governance:

1. **Inner Loop (Local Laptop):** Sub-second code and test iteration running natively on your workstation.
2. **Outer Loop (CI/CD + Kubernetes):** Automated governance, security scanning, container publishing, and cluster deployment triggered on `git push`.

---

## 1. Inner Loop (Day-to-Day Coding on Your Laptop)

Run the service natively on your laptop rather than pushing to Git for every code edit.

### Prerequisites
- JDK 21 installed locally (`java -version`)
- `pre-commit` and `trivy` installed locally for shift-left checks

### Run with Hot Reload
```bash
make dev
```
- Starts locally on `http://localhost:8080`.
- Local endpoints:
  - `http://localhost:8080/api/hello`
  - `http://localhost:8080/actuator/health`
  - `http://localhost:8080/actuator/prometheus`
- Powered by **Spring Boot DevTools**: saving changes in your IDE (or running `./mvnw compile`) reloads the application in **1–3 seconds**.
- DevTools is marked `<optional>true</optional>` in `pom.xml` and is automatically excluded from production Docker images.

### Run Unit Tests Locally
```bash
make test
```

---

## 2. Pre-Push Shift-Left Gate (Bridge)

Run the local verification suite before pushing to GitHub to catch hardcoded secrets, Dockerfile misconfigurations, or failing unit tests early:

```bash
make verify-local
```

This executes:
- **Gitleaks** (secret detection)
- **Trivy** (`Dockerfile` HIGH/CRITICAL misconfiguration scan)
- **Maven Test Suite** (`./mvnw test -B`)

---

## 3. Outer Loop (Governed CI/CD & Cluster Rollout)

Once verified locally, commit and push to `main` (or open a Pull Request):

```bash
git add .
git commit -m "feat: describe your change"
git push origin main
```

GitHub Actions executes the delivery pipeline:

| Stage | Runner | What Happens |
|---|---|---|
| **1. Governance & Build** | `orbstack-runner` | Authenticates to HashiCorp Vault via OIDC, mints a short-lived GitHub App token, runs Gitleaks, pulls centralized OPA/Rego policies (`platform-governance-policies`) via Conftest, sets up JDK 21, and runs Maven tests. |
| **2. Publish Image** | `ubuntu-latest` | Compiles natively (`--platform=$BUILDPLATFORM`), builds a hardened non-root `linux/arm64` runtime image with GHA layer caching, and pushes `:latest` and `:<git-sha>` to private GHCR. |
| **3. Rollout to Dev** | `orbstack-runner` | Triggers `kubectl rollout restart` in `<service>-dev`. External Secrets Operator syncs the private GHCR pull secret from Vault, Kubernetes pulls the new image, and Prometheus auto-discovers metrics via `ServiceMonitor`. |

### Accessing Your Deployed Service in OrbStack
- **OrbStack DNS:** `http://<service>-svc.<service>-dev.svc.cluster.local:8080/api/hello`
- **NodePort:** Run `kubectl get svc -n <service>-dev` and open `http://localhost:<NODE_PORT>/api/hello`
- **Observability:** Open Grafana and filter by namespace `<service>-dev` to inspect live JVM and HTTP metrics.