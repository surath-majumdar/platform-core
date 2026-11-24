#!/usr/bin/env bash
set -euo pipefail

ORG="${1:-smtech-io}"
DRY_RUN="${2:-}"
PACKAGE_TYPES=("container" "maven" "docker" "npm" "nuget" "rubygems")

# 1. Verify GitHub CLI authentication and package scopes
if ! gh auth status >/dev/null 2>&1; then
  echo "Error: gh CLI is not authenticated. Run 'gh auth login' first."
  exit 1
fi

AUTH_STATUS=$(gh auth status 2>&1 || true)
if ! echo "$AUTH_STATUS" | grep -q "read:packages" || ! echo "$AUTH_STATUS" | grep -q "delete:packages"; then
  echo "Requesting missing 'read:packages' and 'delete:packages' scopes on gh CLI..."
  gh auth refresh -h github.com -s read:packages,delete:packages
fi

# 2. Fetch all packages across supported package types in the organization
echo "Fetching packages in organization: ${ORG}..."
PACKAGES=""
for pkg_type in "${PACKAGE_TYPES[@]}"; do
  NAMES=$(gh api --paginate "/orgs/${ORG}/packages?package_type=${pkg_type}&per_page=100" --jq '.[].name' 2>/dev/null || true)
  if [ -n "$NAMES" ]; then
    while IFS= read -r name; do
      [ -z "$name" ] && continue
      PACKAGES="${PACKAGES}${pkg_type}/${name}"$'\n'
    done <<< "$NAMES"
  fi
done

PACKAGES=$(printf "%s" "$PACKAGES" | sed '/^$/d')

if [ -z "$PACKAGES" ]; then
  echo "No packages found in ${ORG}."
  exit 0
fi

echo ""
echo "Packages found in ${ORG}:"
echo "$PACKAGES" | sed 's/^/  - /'
echo ""

if [ "$DRY_RUN" = "--dry-run" ]; then
  echo "[DRY RUN] No packages were deleted."
  exit 0
fi

read -r -p "Type 'DELETE ALL' to permanently delete all packages above from ${ORG}: " CONFIRM
if [ "$CONFIRM" != "DELETE ALL" ]; then
  echo "Aborted."
  exit 1
fi

# 3. Delete each package
while IFS= read -r entry; do
  [ -z "$entry" ] && continue
  pkg_type="${entry%%/*}"
  pkg_name="${entry#*/}"
  encoded_name="${pkg_name//\//%2F}"
  echo "Deleting ${pkg_type}/${pkg_name}..."
  gh api -X DELETE "/orgs/${ORG}/packages/${pkg_type}/${encoded_name}"
done <<< "$PACKAGES"

echo ""
echo "Verification — remaining packages in ${ORG}:"
REMAINING=""
for pkg_type in "${PACKAGE_TYPES[@]}"; do
  NAMES=$(gh api --paginate "/orgs/${ORG}/packages?package_type=${pkg_type}&per_page=100" --jq '.[].name' 2>/dev/null || true)
  if [ -n "$NAMES" ]; then
    while IFS= read -r name; do
      [ -z "$name" ] && continue
      REMAINING="${REMAINING}  - ${pkg_type}/${name}"$'\n'
    done <<< "$NAMES"
  fi
done

if [ -z "$REMAINING" ]; then
  echo "  None (all packages deleted)."
else
  printf "%s" "$REMAINING"
fi