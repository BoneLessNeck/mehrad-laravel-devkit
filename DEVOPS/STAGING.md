# Staging Runbook — mehrad-laravel-devkit

Status: draft runbook (2026-12-01). Stack: Docker Compose (Laravel Sail) — standalone staging file `docker-compose.staging.yaml` (repo root; the dev service set from `compose.yaml` with staging ports). It is deliberately **not** a compose *override*: compose appends `ports` across files, so an override would leave the dev `0.0.0.0` bindings and the Vite dev-server port exposed.

## 1. Services

| Service | Image | Role | Host port (staging) |
|---|---|---|---|
| `laravel.test` | `sail-8.4/app` (built from `vendor/laravel/sail/runtimes/8.4`) | PHP 8.4 + Laravel 12 app, serves **prebuilt** assets | `127.0.0.1:8080` |
| `mysql` | `mysql/mysql-server:8.0` | App database (healthcheck-gated via `depends_on`) | `127.0.0.1:3306` (loopback, opt-in via `FORWARD_DB_PORT`) |
| `mailpit` | `axllent/mailpit:latest` | Mail capture (SMTP 1025, web UI 8025) | `127.0.0.1:8025` |

- No Redis required — sessions, cache, and queue all use the database driver (per plan).
- The app container mounts the repo at `.:/var/www/html`. Staging does **not** expose the Vite dev server; run `npm run build` and let Laravel serve `public/build/` (production mode, Vite manifest).
- The `sail-mysql` named volume persists the database across restarts. `docker compose ... down -v` **destroys it**.

## 2. Bring-up (fresh staging host)

```bash
# 1. Code at the ref you want to stage (tag or commit)
git clone https://github.com/BoneLessNeck/mehrad-laravel-devkit.git
cd mehrad-laravel-devkit
git checkout <ref>

# 2. Staging env — sample lives in DEVOPS/ (repo .gitignore ignores .env.*)
cp DEVOPS/env.staging.example .env
#    edit .env: set DB_PASSWORD to a strong unique value, and uncomment
#    WWWUSER/WWWGROUP with the host `id -u` / `id -g` (file ownership in the
#    app container). APP_KEY is generated below.

# 3. Start the stack (`-p staging` isolates network/volume names from dev)
docker compose -p staging -f docker-compose.staging.yaml up -d --build

# 4. App setup
docker compose -p staging -f docker-compose.staging.yaml exec laravel.test php artisan key:generate
docker compose -p staging -f docker-compose.staging.yaml exec laravel.test php artisan migrate --force
docker compose -p staging -f docker-compose.staging.yaml exec laravel.test npm run build

# 5. Verify
curl -fsS http://127.0.0.1:8080/ | head
```

## 3. Env matrix (dev vs staging)

Dev values come from `.env.example`; staging values from `DEVOPS/env.staging.example`.

| Key | Dev (`.env.example`) | Staging | Why |
|---|---|---|---|
| `APP_ENV` | `local` | `staging` | framework mode (debug tooling off) |
| `APP_DEBUG` | `true` | `false` | no stack traces / Ignition in staging |
| `APP_URL` | `http://localhost` | `http://127.0.0.1:8080` (or the real staging URL behind a reverse proxy) | absolute URLs (links, Ziggy) |
| `LOG_LEVEL` | `debug` | `warning` | log volume |
| `DB_DATABASE` | `mehrad_devkit` | `mehrad_staging` | isolated schema |
| `DB_PASSWORD` | `password` | **strong unique value** | shared-host hygiene |
| `MAIL_*` | Mailpit | Mailpit by default; switch to a real SMTP provider for production-like mail tests | parity vs realism |
| `APP_PORT` | `80` | `8080` | avoid collision with host services (staging compose) |
| Port bindings | `0.0.0.0` | `127.0.0.1` only (staging compose) | staging is not public |
| Xdebug | `${SAIL_XDEBUG_MODE:-off}` | forced `off` (staging compose) | perf + no stray debug traffic |
| `WWWUSER` / `WWWGROUP` | (set by Sail) | host `id -u` / `id -g` in `.env` | file ownership in the app container |

Everything else (session/cache/queue `database` drivers, `BCRYPT_ROUNDS`, locales, `VITE_APP_NAME`) is unchanged between dev and staging.

## 4. SQLite vs MySQL

**Default: MySQL 8.0 (recommended).** It matches the production target in the architecture plan (MySQL 8.0+), is safe for concurrent access, has the healthcheck that gates app startup, and exercises the real index behavior.

**SQLite: optional, lightweight staging only** (single-instance smoke/demo, no other DB consumers):

```bash
# in .env
DB_CONNECTION=sqlite
DB_DATABASE=database/database.sqlite   # path relative to app base, same as CI
# then: docker compose ... exec laravel.test php artisan migrate --force
```

The app directory is a bind mount, so the SQLite file persists on the host. Trade-offs: no concurrent writers, no MySQL-only schema features, and driver-specific behavior in any raw SQL. The `database` driver for sessions/cache/queue also runs on SQLite. Note CI already runs migrations against SQLite (backend job), which is a second signal — not a substitute for MySQL parity.

**Decision: stage on MySQL.** Use SQLite only for throwaway local smoke environments.

## 5. Monitoring (notes)

- **App logs:** `docker compose -p staging -f docker-compose.staging.yaml logs -f laravel.test`; Laravel also writes `storage/logs/laravel.log`, visible on the host under `storage/logs/` (LOG_LEVEL=warning).
- **Container state:** `docker compose -p staging -f docker-compose.staging.yaml ps` — the MySQL healthcheck gates app startup (`depends_on: condition: service_healthy`).
- **Liveness:** there is **no `/up` health route** in `routes/web.php` (gap — see §7). Until one is added, use `curl -fsS http://127.0.0.1:8080/` (HTTP 200 = up) or `... exec laravel.test php artisan about`.
- **External monitoring:** once staging runs on real infrastructure, add an uptime probe on the staging URL and log-growth alerts. Out of scope for this repo.

## 6. Rollback

1. **Code:** staging = a checked-out ref. Roll back by `git checkout <previous-ref>`, `npm run build` in the container, then `docker compose -p staging -f docker-compose.staging.yaml restart laravel.test`. Record the previous ref before every deploy.
2. **Database:** migrations are additive; Phase 2 adds permission/activity-log tables with `down()` stubs. To roll back across a migration, run `php artisan migrate:rollback --step=<n>` for the offending migration inside the app container. Never `down -v` to "reset" staging data without intent.
3. **Stack:** `docker compose -p staging -f docker-compose.staging.yaml down` keeps the `sail-mysql` volume; `down -v` is destructive.

## 7. Known gaps / notes (need other roles)

- **No `/up` health route** — recommend adding one (e.g. `Route::get('/up', fn () => response()->noContent())`); backend sign-off needed, not done in this dispatch.
- **`mailpit` image is unpinned (`latest`).** Recommend pinning a release tag; the current tag list could not be verified from this host (Docker Hub API unreachable when this was written).
- **`.env.example` intentionally not modified** (out of scope for this dispatch, per delegation). Staging values live in `DEVOPS/env.staging.example`. If a `SAIL_XDEBUG_MODE` default or staging section is ever added to `.env.example`, update this runbook.
- The repo `.gitignore` ignores `.env.*` (with a `!.env.example` exception) — that is why the staging sample uses a non-dot filename.
- **Toolchain note (ruled 2026-12-01):** `main`'s frontend toolchain — Vite `^8.3.0`, esbuild `^0.28.x`, TypeScript `^6.0.3` (CI green at `1cbce7d`) — is **canonical** per PM ruling. Earlier references to a Vite 6 / esbuild 0.24.2 pin are superseded. DevOps has not touched frontend dependencies.
