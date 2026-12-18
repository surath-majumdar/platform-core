# 0007. Observability built in, not bolted on

**Status:** Accepted, December 2026

## Context
Monitoring is often added after a service's first incident, team by team, with different tools and dashboards. Until then nobody can tell whether a new service is healthy or how it is used.

## Decision
Observability is part of the golden path, owned by the observability team:
- The platform runs kube-prometheus-stack (Prometheus and Grafana) as an Argo CD app in its own `observability/` folder, served over HTTPS.
- The app template includes Spring Boot Actuator and the Micrometer Prometheus registry, exposing `/actuator/prometheus`.
- The infra template creates a `ServiceMonitor` for every service, so Prometheus scrapes it from its first deployment.

Developers write no monitoring code or configuration; request rate, latency and status codes per endpoint appear in Grafana minutes after a service is created.

## Consequences
- Every service from the template is observable from day one, with the same metrics and labels (namespace, endpoint, status).
- Dashboards and alerts can be shared across services because the metrics are consistent.
- Metrics only for now: logs and traces (for example OpenTelemetry) and per-service alert rules are next steps.

## Alternatives considered
- **Each team adds monitoring itself:** inconsistent, usually late.
- **A commercial APM agent:** rich, but licence cost and vendor lock-in for a lab; the same pattern applies with Datadog or Splunk in an enterprise.
