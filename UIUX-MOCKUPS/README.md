# Mehrad Laravel Devkit — UI/UX Mockups (Phase 2–3)

Static HTML mockups (inline CSS, no frameworks, no scripts) for the screens covered by Phases 2–3 of `../ARCHITECTURE-AND-PLAN.md`. Open any file directly in a browser. Every file supports light/dark: it follows the system preference by default; toggle with DevTools → force dark mode, or add `data-theme="dark"` (or `"light"`) to `<html>`.

Companion docs (source of truth for structure): `../design/design-system.md`, `../design/wireframes.md`, `../design/component-library.md`.

## Files

| File | Screen | Notes |
|---|---|---|
| `auth.html` | Login · Register · Forgot password · Reset password | All four `AuthLayout` cards in one contact sheet, plus error/validation states (failed-login alert banner, per-field server errors, success toast). |
| `dashboard.html` | Dashboard (protected) | Environment stat cards, module status table (read-only), CLI command reference panel. |
| `module-catalog.html` | Module catalog (light) | Full catalog: search input, category filter pills, status badges, per-module `php artisan` command column. |
| `module-catalog-loading.html` | Module catalog — loading state | Skeleton rows + disabled search/filters while `GET /modules` resolves. |
| `module-catalog-empty.html` | Module catalog — empty state | Zero modules: `Alert`-style empty card with the CLI command to list the catalog. |
| `module-catalog-dark.html` | Module catalog — dark mode | Full catalog rendered in dark tokens (same structure as light). |
| `settings-profile.html` | Settings → Profile | Name + email form, save button, danger-zone account deletion. |
| `settings-appearance.html` | Settings → Appearance | Three-state theme selector (Light/Dark/System) using `use-appearance` semantics. |

Settings has no separate password tab in the mockups — see open question Q3.

## Design decisions

1. **Read-only catalog, installs via CLI (v1).** Per the plan, the browser never executes commands. The catalog shows status badges and the exact `php artisan mehrad:module:*` command for each module as copyable code — no Install/Enable/Disable buttons. Any earlier wireframe mentioning in-UI install buttons is overridden by this decision.
2. **Zinc-neutral palette, no brand hue.** shadcn/ui default neutral theme (`--primary` = near-black in light, near-white in dark). The only saturated color is the destructive red and the red logo mark — a kit should not impose a brand accent.
3. **Dark mode is first-class.** Every file ships full dark tokens via CSS custom properties; `prefers-color-scheme` flips automatically, explicit `data-theme` overrides. Mirrors the planned `[data-theme]` + `use-appearance` setup.
4. **Accessibility baseline.** 2px focus-visible rings everywhere, `aria-invalid` + `aria-describedby` on errored fields, `role="alert"` for failures, `aria-live="polite"` on toasts, icon-only buttons carry `aria-label`, error = icon + text (never color alone), `prefers-reduced-motion` disables transitions, WCAG AA contrast in both themes.
5. **Status vocabulary (4 states).** `Enabled` (green check) · `Installed` (zinc) · `Disabled` (zinc outline) · `Failed` (red warning) — matches the proposed `module_installations` state column.
6. **Density.** 14px body, 40px buttons, 36px inputs, 8px radius, 24–32px content padding. Console-flavored: monospace (JetBrains Mono stack) for commands, versions, timestamps.
7. **Layout.** App pages = 256px sidebar + 56px topbar + max-width 1152px content (sidebar hides < 768px). Auth pages = single centered card, 448px max-width, no sidebar.

## Open questions for the Front-end Developer

- **Q1 — Search behavior:** the catalog mockup shows a plain text input. Client-side filter (12 modules, trivial) or server-side `?q=` for Phase 3 pagination? Recommend client-side until the catalog grows past ~50 entries.
- **Q2 — Category filter:** pills in the mockup are single-select (`aria-pressed`). Should categories be multi-select chips instead?
- **Q3 — Password settings tab:** wireframes define a Profile + Password + Appearance tabs set; the mockup currently ships Profile and Appearance only. Confirm whether "Change password" stays a Settings tab (Inertia `PUT /settings/password`) or moves to a separate route.
- **Q4 — Dashboard stat cards:** which three of these should be permanent: registered users, active sessions, modules enabled, failed installs, last deploy time? Mockup shows environment / framework / database / active-modules; the last one is the only dynamic stat.
- **Q5 — Failed-install detail:** the `Failed` badge links nowhere in the mockup. Options: tooltip with last CLI error, or a detail dialog reading `module_installations.last_error` (needs a new column — check with Back-end).
- **Q6 — Fonts:** mockups reference Plus Jakarta Sans / DM Sans with system fallbacks. The real app should ship Inter (design system §2.2) — confirm whether we adopt the mockup's display font or stay with Inter only.
- **Q7 — Account deletion:** shown in Profile danger zone per wireframes; confirm the route (`DELETE /settings/account`) exists in the Phase 2 API contract before we wire it.
