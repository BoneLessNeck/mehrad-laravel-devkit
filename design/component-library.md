# Mehrad Laravel Devkit — Component Library

Source of truth: `ARCHITECTURE-AND-PLAN.md` §2 (shadcn/ui), §3.2 (frontend structure)
Status: Phase 1 baseline; grows with phases.

---

## 1. Architecture

```
resources/js/
├── components/
│   ├── ui/              # shadcn/ui primitives (auto-generated via CLI)
│   │   ├── button.tsx
│   │   ├── input.tsx
│   │   ├── label.tsx
│   │   ├── separator.tsx
│   │   ├── dialog.tsx
│   │   ├── slot.tsx
│   │   ├── card.tsx
│   │   ├── toast.tsx
│   │   └── ...
│   └── app/             # Mehrad-specific composed components
│       ├── AppLayout.tsx
│       ├── AuthLayout.tsx
│       ├── Navbar.tsx
│       ├── ThemeToggle.tsx
│       └── ModuleStatusBadge.tsx
```

## 2. shadcn/ui Primitives (Installed / Planned)

| Component | Source | Used In | Notes |
|---|---|---|---|
| `Button` | `npx shadcn@latest add button` | All forms, actions | Variants: default, destructive, outline, secondary, ghost, link; sizes: default, sm, lg, icon |
| `Input` | `add input` | Auth forms, settings | Standard text/email/password |
| `Label` | `add label` | All form fields | For accessibility |
| `Separator` | `add separator` | Layout dividers | Horizontal/vertical |
| `Slot` | `add slot` | Composable components | Polymorphic `asChild` |
| `Card` | `add card` | Dashboard stats, module cards | Header, content, footer |
| `Dialog` | `add dialog` | Confirm deletions, module detail | Portal, focus trap |
| `DropdownMenu` | `add dropdown-menu` | User menu, module actions | Radix DropdownMenu |
| `Tabs` | `add tabs` | Settings sections (profile/password/appearance) | |
| `Tooltip` | `add tooltip` | Icon-only buttons | |
| `Toast` / `Toaster` | `add sonner` | Global feedback (success/error) | `use-toast` hook |
| `Avatar` | `add avatar` | User menu, profile | Fallback initials |
| `ScrollArea` | `add scroll-area` | Module catalog list | |
| `Badge` | `add badge` | Module status (installed/enabled/disabled) | Variants: default, secondary, destructive, outline |
| `Table` | `add table` | Admin module table (Phase 3) | |
| `Checkbox` | `add checkbox` | Remember Me, terms | |
| `Switch` | `add switch` | Theme toggle (Light/Dark/System could use segmented control) | |
| `Select` | `add select` | Language, timezone (future) | |
| `Alert` | `add alert` | Empty states, warnings | |
| `Progress` | `add progress` | Module install progress (CLI only? optional UI) | |

> **Install rule:** Add primitives via `npx shadcn@latest add <name>` when first needed. Commit the generated file. Do not wrap primitives in extra abstraction unless >2 consumers with shared props.

## 3. App-Specific Components

### 3.1 Layouts

| Component | Path | Props | Description |
|---|---|---|---|
| `AppLayout` | `components/app/AppLayout.tsx` | `children: ReactNode`, `user: User` | Main authenticated shell — header + sidebar (future) + main. |
| `AuthLayout` | `components/app/AuthLayout.tsx` | `children: ReactNode`, `title?: string` | Centered card for register/login/forgot/reset. |

### 3.2 Navigation & Chrome

| Component | Path | Props | Description |
|---|---|---|---|
| `Navbar` | `components/app/Navbar.tsx` | `user: User` | Top bar: logo (left), theme toggle, user dropdown (profile, settings, logout). |
| `ThemeToggle` | `components/app/ThemeToggle.tsx` | — | Three-state (Light/Dark/System) segmented control; uses `use-appearance`. |
| `UserMenu` | `components/app/UserMenu.tsx` | `user: User` | DropdownMenu with profile link, settings, divider, logout (POST form). |

### 3.3 Forms

| Component | Path | Props | Description |
|---|---|---|---|
| `FormField` | `components/app/FormField.tsx` | `label`, `error?`, `children`, `hint?` | Wrapper: Label + Input + error message + hint; consistent spacing. |
| `PasswordInput` | `components/app/PasswordInput.tsx` | `...InputProps`, `showToggle?: boolean` | Input with reveal toggle; used in login/register/settings/password. |
| `ActionButton` | `components/app/ActionButton.tsx` | `loading?`, `variant?`, `children` | Button with built-in loading spinner + disabled state. |

### 3.4 Dashboard & Admin (Phase 1 / Phase 3)

| Component | Path | Props | Description |
|---|---|---|---|
| `StatCard` | `components/app/StatCard.tsx` | `label`, `value`, `icon?`, `trend?` | Dashboard metric card. |
| `ModuleCard` | `components/app/ModuleCard.tsx` | `module: ModuleCatalogEntry`, `installation?: ModuleInstallation` | Admin catalog card (read-only v1): name, version, category, status badge, copyable CLI command (no install/enable buttons). |
| `ModuleDetailDialog` | `components/app/ModuleDetailDialog.tsx` | `module`, `open`, `onOpenChange` | Dialog showing requirements, conflicts, install steps as CLI commands, post-install. Read-only v1. |

### 3.5 Settings

| Component | Path | Props | Description |
|---|---|---|---|
| `SettingsTabs` | `components/app/SettingsTabs.tsx` | `defaultTab?: string` | Tabs for Profile / Password / Appearance. |
| `AppearanceSelector` | `components/app/AppearanceSelector.tsx` | — | Three-state toggle using ThemeToggle. |

## 4. Component Conventions

1. **TypeScript strict** — all props typed; no `any`.
2. **`class-variance-authority` (CVA)** for variants — matches shadcn pattern.
3. **`clsx` / `tailwind-merge`** for class composition.
4. **Forward refs** for primitives; `asChild` via `Slot`.
5. **No default export for ui/** — named exports (`export const Button = ...`).
6. **Props interface named `ComponentNameProps`**; re-export from `index.ts` in `components/ui/` and `components/app/`.
7. **Storybook** not in v1; test via Vitest + React Testing Library when needed.

## 5. Phase Roadmap

| Phase | Additions |
|---|---|
| 1 | All primitives for auth + dashboard + settings (Button, Input, Label, Separator, Slot, Card, Dialog, DropdownMenu, Tabs, Toast, Avatar, Badge, Checkbox, Switch, Alert, FormField, PasswordInput, ActionButton, AppLayout, AuthLayout, Navbar, ThemeToggle, UserMenu, StatCard, SettingsTabs, AppearanceSelector). |
| 2 | Table, ScrollArea, Select, Checkbox (roles matrix), Tooltip, ModuleCard, ModuleDetailDialog, ModuleStatusBadge. |
| 3 | Admin table with sorting/filtering (TanStack Table?), pagination, empty states. |
| 4 | Module installer progress UI (optional), preset selector UI. |

## 6. Adding a New Primitive

```bash
npx shadcn@latest add dialog --overwrite  # if updating
# Edit generated file: rename export, adjust CVA variants if needed
# Add to components/ui/index.ts
# Commit with message: "ui: add dialog primitive"
```