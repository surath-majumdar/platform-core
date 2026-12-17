# 0006. HTTPS by default with Traefik and cert-manager

**Status:** Accepted, December 2026

## Context
Internal services often run on plain HTTP because TLS is left to each team. The cluster had no ingress controller. The most common choice, ingress-nginx, was retired by the Kubernetes project in March 2026 and no longer receives security fixes.

## Decision
Install Traefik as the platform ingress controller and cert-manager as the certificate issuer, both as Argo CD apps. Every deployed service gets an HTTPS ingress from the infra template; Grafana and Prometheus get the same. HTTP redirects to HTTPS platform-wide. Local runs stay on plain HTTP by design. In the lab, certificates come from a local CA trusted by the Mac.

## Consequences
- Developers write no TLS code or configuration; every service is HTTPS from its first deployment.
- One platform-wide rule (the redirect) covers every ingress.
- The lab CA is not an enterprise CA; production would point the ClusterIssuer at Let's Encrypt or the corporate PKI, changing one file and no ingresses.

## Alternatives considered
- **ingress-nginx:** familiar, but retired and unpatched.
- **TLS inside each application:** duplicated effort and certificates spread across teams.
