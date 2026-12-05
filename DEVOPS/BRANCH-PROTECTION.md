# Branch Protection — `main`

Status: **draft, not applied** (GitHub write access blocked as of 2026-12-01).
Apply with `./apply-branch-protection.sh` once write access is restored.

## Target rules

| Rule | Value | API field |
|---|---|---|
| Required status checks | `Backend (PHP Lint, Pint & Pest)` **and** `Frontend (TypeScript, ESLint, Prettier, Tests & Vite Build)` must pass | `required_status_checks.contexts` |
| Head up to date with main before merge | yes | `required_status_checks.strict: true` |
| PR review | 1 approving review required. GitHub never lets a PR author approve their own PR, so the approver is non-author by construction — this is how "require review from a non-author" is enforced. | `required_pull_request_reviews.required_approving_review_count: 1` |
| Dismiss stale reviews on push | yes | `dismiss_stale_reviews_on_push: true` |
| Force pushes to main | disallowed | `force_pushes: false` |
| Deletion of main | disallowed | `delete_branches: false` |
| Direct pushes to main | restricted to repo admins only (PRs are the normal path; admins keep an escape hatch — set `allow_admins: false` for strictly PR-only) | `restrict_pushes` + `allow_admins` |
| Protection applies to admins too | yes | `enforce_admins: true` |

## Applying

```bash
gh auth status                  # must have admin rights on the repo
./apply-branch-protection.sh    # prints current state, applies, verifies
```

- `DRY_RUN=1 ./apply-branch-protection.sh` prints the exact payload without calling the API.
- `REPO=owner/repo BRANCH=main ./apply-branch-protection.sh` overrides targets.
- The legacy `GET` 404s before the first apply — the script treats that as expected.

## Rollback

```bash
gh api -X DELETE repos/BoneLessNeck/mehrad-laravel-devkit/branches/main/protection
```

## Maintenance

- The status-check contexts must match the job `name:` values in `.github/workflows/ci.yml` **exactly** (spacing, `&`, casing). If a CI job is renamed, update `CONTEXTS` in the script and re-run it — protection silently stops tracking the renamed job otherwise.
- The legacy `GET` response may report the old field names `allow_force_pushes` / `allow_deletions`; the script handles both when verifying.
- Alternative: GitHub **branch rulesets** (the newer UI/API) can express the same rules. If the repo is ever migrated to rulesets-only, re-express these rules there instead of using this script.
