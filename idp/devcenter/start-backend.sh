#!/usr/bin/env bash
# ------------------------------------------------------------------------------
# Start devcenter, choosing where Software Templates come from.
#
#   ./start-backend.sh                    asks which mode to use
#   ./start-backend.sh local              template development (http):
#                                         templates from the local platform-core folder.
#                                         Start the frontend separately:  yarn workspace app start
#                                         -> http://localhost:3000
#   ./start-backend.sh github             governed, enterprise-like (https):
#                                         templates from GitHub main; built frontend served
#                                         by the backend behind Caddy TLS.
#                                         -> https://devcenter.localhost  (no separate frontend)
#   ./start-backend.sh github --rebuild   same, but rebuild the frontend first
#
# GitHub mode prerequisites: brew install mkcert caddy && mkcert -install
# ------------------------------------------------------------------------------
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-}"
REBUILD="${2:-}"

if [ -z "$MODE" ]; then
  echo "Where should devcenter load templates from?"
  echo "  1) local   - platform-core folder on this Mac (template development, http)"
  echo "  2) github  - GitHub main branch (governed, reviewed templates, https)"
  read -r -p "Choose 1 or 2 [1]: " choice
  case "${choice:-1}" in
    1|local)  MODE="local" ;;
    2|github) MODE="github" ;;
    *) echo "Invalid choice: $choice"; exit 1 ;;
  esac
fi

CONFIGS=(--config "$ROOT/app-config.yaml")
# Passing --config disables automatic loading of app-config.local.yaml, so add it back (DB settings).
[ -f "$ROOT/app-config.local.yaml" ] && CONFIGS+=(--config "$ROOT/app-config.local.yaml")

# app-config.yaml reads the GitHub integration token from ${GITHUB_TOKEN}.
if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "WARNING: GITHUB_TOKEN is not set in this terminal."
  echo "         GitHub template locations and publish:github will fail."
  [ "$MODE" = "github" ] && { echo "Export GITHUB_TOKEN and re-run, or use: ./start-backend.sh local"; exit 1; }
fi

cd "$ROOT"

case "$MODE" in
  local)
    CONFIGS+=(--config "$ROOT/app-config.templates-local.yaml")
    echo "=============================================================="
    echo " devcenter (LOCAL mode) - templates from the local folder"
    echo " Frontend: run 'yarn workspace app start' -> http://localhost:3000"
    echo "=============================================================="
    exec yarn workspace backend start "${CONFIGS[@]}"
    ;;

  github)
    for tool in mkcert caddy; do
      command -v "$tool" >/dev/null || { echo "$tool not found: brew install mkcert caddy && mkcert -install"; exit 1; }
    done

    # 1. TLS certificate for devcenter.localhost, signed by the local mkcert CA
    CERT_DIR="$ROOT/.certs"
    export DEVCENTER_TLS_CERT="$CERT_DIR/devcenter.localhost.pem"
    export DEVCENTER_TLS_KEY="$CERT_DIR/devcenter.localhost-key.pem"
    if [ ! -f "$DEVCENTER_TLS_CERT" ] || [ ! -f "$DEVCENTER_TLS_KEY" ]; then
      mkdir -p "$CERT_DIR" && chmod 700 "$CERT_DIR"
      mkcert -cert-file "$DEVCENTER_TLS_CERT" -key-file "$DEVCENTER_TLS_KEY" devcenter.localhost
    fi

    # 2. Built frontend, served by the backend's app-backend plugin (production topology)
    if [ "$REBUILD" = "--rebuild" ] || [ ! -f "$ROOT/packages/app/dist/index.html" ]; then
      echo "Building frontend (first run or --rebuild; takes a few minutes)..."
      yarn workspace app build
    fi

    # 3. Caddy terminates TLS on https://devcenter.localhost and proxies to the backend
    caddy run --config "$ROOT/Caddyfile" --adapter caddyfile &
    CADDY_PID=$!
    trap 'kill "$CADDY_PID" 2>/dev/null || true' EXIT INT TERM

    CONFIGS+=(--config "$ROOT/app-config.https.yaml")
    echo "=============================================================="
    echo " devcenter (GITHUB mode) - templates from GitHub (surath-majumdar/platform-core, main)"
    echo " Open: https://devcenter.localhost   (no separate frontend needed)"
    echo "=============================================================="
    yarn workspace backend start "${CONFIGS[@]}"
    ;;

  *) echo "Unknown mode '$MODE'. Use: local | github"; exit 1 ;;
esac
