#!/usr/bin/env bash
# ------------------------------------------------------------------------------
# One-time (per cluster) bootstrap: load the mkcert local CA into the cluster so
# cert-manager's ClusterIssuer "smtech-local-ca" can sign certificates that the
# Mac already trusts.
#
# Prerequisites:  brew install mkcert && mkcert -install
# Usage:          scripts/bootstrap-local-ca.sh
#
# Lab only: the CA private key never goes into Git. In an enterprise the issuer
# would point at Let's Encrypt or the corporate PKI instead.
# ------------------------------------------------------------------------------
set -euo pipefail

command -v mkcert >/dev/null || { echo "mkcert not found: brew install mkcert && mkcert -install"; exit 1; }
CAROOT="$(mkcert -CAROOT)"
[ -f "$CAROOT/rootCA.pem" ] && [ -f "$CAROOT/rootCA-key.pem" ] || { echo "No mkcert CA in $CAROOT. Run: mkcert -install"; exit 1; }

kubectl get namespace cert-manager >/dev/null 2>&1 || kubectl create namespace cert-manager
kubectl create secret tls smtech-local-ca \
  --namespace cert-manager \
  --cert "$CAROOT/rootCA.pem" \
  --key "$CAROOT/rootCA-key.pem" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Local CA loaded into secret cert-manager/smtech-local-ca."
echo "Check the issuer once cert-manager is synced:  kubectl get clusterissuer smtech-local-ca"
