#!/usr/bin/env bash
set -euo pipefail

# Apply branch protection to `main` of BoneLessNeck/mehrad-laravel-devkit.
#
# Requires:
#   - gh CLI authenticated with admin rights on the repo (gh auth status)
#   - CI job names in .github/workflows/ci.yml unchanged (see CONTEXTS below)
#
# Usage:
#   ./apply-branch-protection.sh              # read current state, apply, verify
#   DRY_RUN=1 ./apply-branch-protection.sh    # print the payload only
#   REPO=owner/repo BRANCH=main ./apply-branch-protection.sh

REPO="${REPO:-BoneLessNeck/mehrad-laravel-devkit}"
BRANCH="${BRANCH:-main}"

# Must match the job `name:` values in .github/workflows/ci.yml exactly.
CONTEXTS=(
  "Backend (PHP Lint, Pint & Pest)"
  "Frontend (TypeScript, ESLint, Prettier, Tests & Vite Build)"
)

BODY="$(jq -n --argjson contexts "$(printf '%s\n' "${CONTEXTS[@]}" | jq -R . | jq -s .)" '{
  required_status_checks: {
    strict: true,
    contexts: $contexts
  },
  enforce_admins: true,
  required_pull_request_reviews: {
    required_approving_review_count: 1,
    dismiss_stale_reviews_on_push: true,
    require_code_owner_reviews: false,
    require_last_push_approval: false
  },
  restrict_pushes: {
    enabled: true,
    allow_admins: true,
    allowed_users: [],
    allowed_teams: [],
    allowed_apps: []
  },
  force_pushes: false,
  delete_branches: false
}')"

echo "== Current protection on $BRANCH =="
gh api "repos/$REPO/branches/$BRANCH/protection" \
  || echo "(none yet — expected 404 on first run)"

if [ "${DRY_RUN:-0}" = "1" ]; then
  echo "== DRY RUN — payload that would be applied =="
  printf '%s\n' "$BODY"
  exit 0
fi

TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
printf '%s' "$BODY" > "$TMP"

echo "== Applying =="
gh api -X PUT "repos/$REPO/branches/$BRANCH/protection" --input "$TMP" > /dev/null

echo "== Verification =="
gh api "repos/$REPO/branches/$BRANCH/protection" | jq '{
  status_checks:       .required_status_checks.contexts,
  strict:              .required_status_checks.strict,
  enforce_admins:      .enforce_admins,
  required_approvals:  .required_pull_request_reviews.required_approving_review_count,
  allow_force_pushes:  (.allow_force_pushes // .force_pushes),
  allow_deletions:     (.allow_deletions // .delete_branches),
  restrict_pushes:     .restrict_pushes
}'

echo "== Done. Expected state: 2 status checks required (strict), 1 non-author review, no force push, no delete, direct pushes restricted to repo admins. =="
