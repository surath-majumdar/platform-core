#!/usr/bin/env bash
# ------------------------------------------------------------------------------
# Start the devcenter backend, choosing where Software Templates come from.
#
#   ./start-backend.sh            asks which source to use
#   ./start-backend.sh local      templates from the local platform-core folder
#                                 (template development: test edits without pushing)
#   ./start-backend.sh github     templates from GitHub main
#                                 (governed: only reviewed, merged templates)
#
# Start the frontend separately as usual: yarn workspace app start
# ------------------------------------------------------------------------------
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-}"

if [ -z "$MODE" ]; then
  echo "Where should devcenter load templates from?"
  echo "  1) local   - platform-core folder on this Mac (template development)"
  echo "  2) github  - GitHub main branch (governed, reviewed templates)"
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

case "$MODE" in
  local)  CONFIGS+=(--config "$ROOT/app-config.templates-local.yaml")
          LABEL="LOCAL folder (platform-core/idp/templates)" ;;
  github) LABEL="GitHub (surath-majumdar/platform-core, main)" ;;
  *) echo "Unknown mode '$MODE'. Use: local | github"; exit 1 ;;
esac

# app-config.yaml reads the GitHub integration token from ${GITHUB_TOKEN}.
# Without it, GitHub template locations (and publishing repos) silently fail.
if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "WARNING: GITHUB_TOKEN is not set in this terminal."
  echo "         GitHub template locations and publish:github will fail."
  [ "$MODE" = "github" ] && { echo "Export GITHUB_TOKEN and re-run, or use: ./start-backend.sh local"; exit 1; }
fi

echo "=============================================================="
echo " devcenter backend - templates loaded from: $LABEL"
echo "=============================================================="

cd "$ROOT"
exec yarn workspace backend start "${CONFIGS[@]}"
