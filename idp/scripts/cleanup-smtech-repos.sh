#!/usr/bin/env bash
set -euo pipefail

ORG="${1:-smtech-io}"
DRY_RUN="${2:-}"

# 1. Verify GitHub CLI authentication and delete_repo scope
if ! gh auth status >/dev/null 2>&1; then
  echo "Error: gh CLI is not authenticated. Run 'gh auth login' first."
  exit 1
fi

if ! gh auth status 2>&1 | grep -q "delete_repo"; then
  echo "Requesting missing 'delete_repo' scope on gh CLI..."
  gh auth refresh -h github.com -s delete_repo
fi

# 2. Fetch all repositories in the organization
echo "Fetching repositories in organization: ${ORG}..."
REPOS=$(gh repo list "$ORG" --limit 500 --json nameWithOwner --jq '.[].nameWithOwner')

if [ -z "$REPOS" ]; then
  echo "No repositories found in ${ORG}."
  exit 0
fi

echo ""
echo "Repositories found in ${ORG}:"
echo "$REPOS" | sed 's/^/  - /'
echo ""

if [ "$DRY_RUN" = "--dry-run" ]; then
  echo "[DRY RUN] No repositories were deleted."
  exit 0
fi

read -r -p "Type 'DELETE ALL' to permanently delete all repositories above from ${ORG}: " CONFIRM
if [ "$CONFIRM" != "DELETE ALL" ]; then
  echo "Aborted."
  exit 1
fi

# 3. Delete each repository
while IFS= read -r repo; do
  [ -z "$repo" ] && continue
  echo "Deleting ${repo}..."
  gh repo delete "$repo" --yes
done <<< "$REPOS"

echo ""
echo "Verification — remaining repositories in ${ORG}:"
gh repo list "$ORG" --limit 50