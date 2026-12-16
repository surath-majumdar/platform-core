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

### Step 1: Run with Hot Reload
```bash
make run-dev
```
- Starts locally on `http://localhost:8080`.
- Local endpoints:
  - `http://localhost:8080/api/hello`
  - `http://localhost:8080/actuator/health`
  - `http://localhost:8080/actuator/prometheus`
- Powered by **Spring Boot DevTools**: saving changes in your IDE (or running `./mvnw compile`) reloads the application in **1–3 seconds**.
- DevTools is marked `<optional>true</optional>` in `pom.xml` and is automatically excluded from production Docker images.
- Add or change an endpoint, then check it manually in the browser or with `curl`.

### Step 2: Generate Baseline Tests for New Endpoints
```bash
make gen-test
```
- The platform script `scripts/gen-endpoint-tests.sh` scans `src/main/java` for `@GetMapping` endpoints.
- For every endpoint **without** a test, it creates `src/test/java/.../<Name>EndpointTest.java` (e.g. `/api/hi` → `HiEndpointTest`) with baseline checks: HTTP 200 + JSON, and governance fields `service`, `costCenter` (`CC-XXXX`), `status`.
- **Existing tests are never deleted or overwritten.** Once generated, the test is yours: add business assertions yourself or with Copilot / Claude (rules in `.github/copilot-instructions.md`).
- Endpoints with path variables (e.g. `/users/{id}`) are skipped and need hand-written tests.

### Step 3: Run All Tests
```bash
make run-test
```
- Runs every test in `src/test` (existing + newly generated) and prints a pass/fail tree per test.

---

## 2. Pre-Push Shift-Left Gate (Bridge)

Run the local verification suite before pushing to GitHub to catch hardcoded secrets, Dockerfile misconfigurations, or failing unit tests early:

```bash
make verify-local
```

This executes:
- **Gitleaks** (secret detection)
- **Trivy** (`Dockerfile` HIGH/CRITICAL misconfiguration scan)
- **Endpoint test gate** (`scripts/gen-endpoint-tests.sh --check`): fails if any GET endpoint has no test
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
| **1. Governance & Build** | `orbstack-runner` | Authenticates to HashiCorp Vault via OIDC, mints a short-lived GitHub App token, runs Gitleaks, pulls centralized OPA/Rego policies (`platform-governance-policies`) via Conftest, checks every endpoint has a test, sets up JDK 21, and runs Maven tests. |
| **2. Publish Image** | `ubuntu-latest` | Downloads the JAR built and tested in Stage 1 (built once, never rebuilt), packages it into a hardened non-root `eclipse-temurin:21-jre-alpine` image for `linux/arm64`, and pushes `:latest` and `:<git-sha>` to private GHCR. |
| **3. Rollout to Dev** | `orbstack-runner` | Triggers `kubectl rollout restart` in `<service>-dev`. External Secrets Operator syncs the private GHCR pull secret from Vault, Kubernetes pulls the new image, and Prometheus auto-discovers metrics via the `ServiceMonitor` provisioned by the infra repo (Terraform). Requires the infra repo to have been applied for `dev` first. |

### Accessing Your Deployed Service in OrbStack
- **HTTPS (platform default):** `https://<service>-dev.k8s.orb.local/api/hello`
  - Provisioned by the infra repo: Traefik ingress + a certificate issued automatically by cert-manager (`smtech-local-ca`). No TLS code or config in the app.
  - Local runs (`make run-dev`) stay on plain `http://localhost:8080` by design.
- **Direct NodePort (troubleshooting, plain HTTP):** `kubectl get svc -n <service>-dev`, then `http://localhost:<NODE_PORT>/api/hello`
- **Observability:** open `https://grafana.k8s.orb.local` and filter by namespace `<service>-dev`, e.g.
  `sum by (uri, method, status) (http_server_requests_seconds_count{namespace="<service>-dev"})`
