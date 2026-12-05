# Mehrad Laravel Devkit — Design System

Source of truth: `ARCHITECTURE-AND-PLAN.md` §2, §3.2, §5
Status: Living document — updated per phase.

---

## 1. Design Principles

1. **Starter-kit simplicity** — design should look like a tool, not a product. Minimal chrome, clear purpose.
2. **Boring is good** — shadcn/ui + Radix primitives, no bespoke low-level styling. The kit teaches good habits.
3. **Semantic tokens, not raw hex** — colors named by role (`--background`, `--primary`, `--muted-foreground`).
4. **Dark mode is first-class** — theme via `@custom-variant dark`, persisted preference (`use-appearance`).
5. **Accessible by default** — WCAG AA, focus rings visible, contrast-checked tokens.

## 2. Visual Theme

### 2.1 Color Tokens (CSS custom properties, Tailwind v4 semantic)

| Token | Light | Dark | Usage |
|---|---|---|---|
| `--background` | `#ffffff` | `#0a0a0a` | App background |
| `--foreground` | `#0f172a` | `#fafafa` | Primary text |
| `--card` / `--popover` | `#ffffff` / `#1c1c1e` | — | Surfaces |
| `--primary` | `#171717` (neutral black) | `#fafafa` | Primary buttons, links |
| `--primary-foreground` | `#fafafa` | `#171717` | Text on primary |
| `--secondary` | `#f4f4f5` | `#262626` | Secondary surfaces |
| `--muted` | `#f4f4f5` | `#262626` | Muted backgrounds (cards on bg) |
| `--muted-foreground` | `#71717a` | `#a1a1aa` | Secondary text |
| `--accent` | `#f4f4f5` | `#262626` | Hover/selected states |
| `--destructive` | `#dc2626` | `#ef4444` | Errors, destructive actions |
| `--border` | `#e4e4e7` | `#3f3f46` | Card/border outlines |
| `--ring` | `#a1a1aa` | `#3f3f46` | Focus rings |

- Neutral palette (zinc scale) throughout; no brand accent hue yet (kits shouldn't impose one until a project brands).
- Destructive: solid red, hover darken, not just tinted.

### 2.2 Typography

- **Font family:** Inter (via `tw-animate` / fontsource) — UI default; fallback system-ui.
- **Scale (Tailwind default scale):** 12 / 14 / 16 / 18 / 20 / 24 / 30 / 36.
- **Weights:** Inter variable; headings 600, body 400, UI labels 500.
- **Line height:** tight headings (1.25), body (1.5).

### 2.3 Spacing & Shape

- Base spacing scale Tailwind default; radii: `--radius: 0.625rem` (10px) shadcn default → keep; cards `8px`, inputs `8px`, dialogs `10px`.
- Density: comfortable default; compact option for dev-tooling dashboards.

### 2.4 Elevation & Borders

- Cards: 1px `--border`, no shadow at rest; subtle shadow on hover/drag.
- Shadows reserved for popovers, dialogs, dropdowns, toasts.

### 2.5 Dark Mode

- `[data-theme="dark"]` overrides; system via `prefers-color-scheme`; persisted choice overrides.
- All tokens defined for light/dark; never hardcode hex in components.

## 3. Accessibility Requirements

- Minimum contrast 4.5:1 body / 3:1 large text (WCAG AA); tokens chosen to pass both modes.
- Visible focus ring: 2px `--ring` offset 2px, never `outline: none` without replacement.
- Touch targets ≥ 44×44px on interactive components; spacing ≥ 8px.
- Dialogs: focus trap, Escape close, focus restore; aria-modal, labelled titles.
- Toast messages: aria-live polite.
- Color never sole signal (error text + icon + text).

## 4. Theming API

- Theme context: `use-appearance` hook; persisted in localStorage (`theme` key).
- Tailwind v4 custom variant: `@custom-variant dark (&:where(.dark, .dark *));`
- Three-state select: Light / Dark / System.
- No flash of wrong theme: inline script in app head before hydration (Laravel starter pattern).

## 5. Open Questions

- Project-specific brand accent (post-starter; defer until Phase 2+ branding decisions).
- Compact density toggle for admin tables (Phase 3 candidate).
