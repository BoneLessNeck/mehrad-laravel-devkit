# Mehrad Laravel Devkit — Wireframes

Source of truth: `ARCHITECTURE-AND-PLAN.md` §3.2 (frontend structure), §5 (route contracts)
Status: Phase 1 baseline wireframes; evolve with phase implementations.

---

## 1. Auth Flow

### 1.1 Register Page
- **Layout:** Centered card (640px max-width) on dashboard background
- **Components:**
  - `FormField` for Name
  - `FormField` for Email (email type)
  - `FormField` for Password (password type)
  - `FormField` for Confirm Password (password type)
  - `ActionButton` (primary) for Submit
- **Error states:** Inline under fields with `text-sm text-destructive` + icon (⚠️)
- **Success state:** Toast notification (sonner) + redirect to login

### 1.2 Login Page
- **Layout:** Same as Register
- **Components:**
  - `FormField` Email
  - `FormField` Password
  - Checkbox for "Remember Me" (next to Remember Me label)
  - `ActionButton` (primary) for Submit
  - "Forgot password?" link below button
- **Error states:** Inline under fields
- **Success state:** Redirect to dashboard

### 1.3 Forgot Password
- **Layout:** Centered card
- **Components:**
  - `FormField` Email
  - `ActionButton` (primary) for Send reset link
  - "Back to login" link
- **Error states:** Inline under Email field
- **Success state:** Toast + redirect to login

### 1.4 Reset Password
- **Layout:** Centered card
- **Components:**
  - `FormField` New Password
  - `FormField` Confirm Password
  - `ActionButton` (primary) for Submit
  - "Back to login" link
- **Error states:** Inline under fields
- **Success state:** Redirect to dashboard

### 1.5 Logout
- **Layout:** Redirect to login after POST form
- **Component:** `ActionButton` (destructive) in UserMenu dropdown

---

## 2. Dashboard

### 2.1 Dashboard Page
- **Layout:** 
  - `AppLayout` (header + sidebar placeholder)
  - Main content: `StatCard` grid (3 columns, responsive)
- **Components:**
  - `StatCard` for Users (count), Sessions (count), Activity (recent), etc.
  - `ModuleCard` (future, Phase 3) — not yet in Phase 1
- **Sidebar:** Empty placeholder (Phase 1), becomes populated in Phase 3

### 2.2 Settings Page
- **Layout:** `AppLayout` with `SettingsTabs`
- **Tabs:**
  - **Profile:** 
    - `FormField` Name (prefilled)
    - `FormField` Email (prefilled, read-only? or editable with validation)
    - `FormField` Current Password (for confirmation)
    - `ActionButton` (destructive) for Account Deletion
  - **Password:** 
    - `FormField` Current Password
    - `FormField` New Password
    - `FormField` Confirm New Password
    - `ActionButton` (primary) for Change Password
  - **Appearance:**
    - `ThemeToggle` (three-state: Light/Dark/System)
    - Optional: "Use system theme" checkbox (future)

---

## 3. Module Admin (Phase 3)

> **v1 constraint (per plan):** the dashboard is read-only — the browser never executes commands.
> Install/enable/disable happen via `php artisan mehrad:module:*` (CLI, with confirmation).
> All "action button" ideas below are deferred; the UI shows the command as copyable code instead.

### 3.1 Module Catalog (read-only, v1)
- **Layout:** 
  - `ModuleCard` per row in scrollable list
  - `ModuleCard` contains:
    - Module name + icon
    - Version
    - Category badge
    - Status badge (installed/enabled/disabled/failed)
    - CLI command for the next action, shown as code (no button)
- **Pagination:** Server-side, 20 per page (Phase 3)
- **Search:** Text input + enter to filter
- **States:** loading (skeleton rows), empty (`Alert`-style card), error

### 3.2 Module Detail (read-only, v1)
- **Layout:** `ModuleDetailDialog` (modal)
- **Content:**
  - Module name + description
  - Requirements (list of packages/constraints)
  - Installation steps (numbered) — presented as CLI commands to copy
  - Post-install steps (numbered)
  - Status badge + last change timestamp
- **No Install/Enable/Disable buttons in v1** — show the matching `php artisan mehrad:module:*` command
- **Footer:** "Back to catalog" link

---

## 4. User Flows (Mermaid Diagrams)

### 4.1 Auth Flow
```mermaid
flowchart TD
    A[Register] --> B[Submit Form]
    B --> C{Validation}
    C -->|Valid| D[Create User]
    D --> E[Redirect to Login]
    C -->|Invalid| F[Show Errors]
    F --> B

    E --> G[Login]
    G --> H[Submit Form]
    H --> I{Validation}
    I -->|Valid| J[Create Session + Redirect to Dashboard]
    I -->|Invalid| K[Show Errors]
    K --> H

    J --> L[Dashboard]
```

### 4.2 Settings Flow
```mermaid
flowchart TD
    A[Settings] --> B[Profile Tab]
    B --> C[Edit Name]
    C --> D[Save Changes]
    D --> E[Show Toast + Redirect or stay]

    B --> F[Password Tab]
    F --> G[Change Password]
    G --> H[Save Changes]
    H --> I[Show Toast + stay]

    B --> J[Appearance Tab]
    J --> K[Change Theme]
    K --> L[Persist Theme]
```

### 4.3 Module Catalog Flow (read-only, v1)
```mermaid
flowchart TD
    A[Module Catalog] --> B[Search / Filter by category]
    B --> C[Read status badges]
    C --> D[Click module row]
    D --> E[Show ModuleDetailDialog]
    E --> F[Read requirements + CLI commands]
    F --> G[Copy php artisan mehrad:module:* command]
    G --> H[Run in terminal with confirmation]
    H --> I[Reopen catalog — status badge updated]
```

---

## 5. Key Interactions

### 5.1 Theme Toggle
- **Trigger:** Click on ThemeToggle component in Navbar
- **States:** Light → Dark → System → Light (cycle)
- **Persistence:** Stored in localStorage, applied via `[data-theme]` attribute
- **Visual:** Icon changes (sun/moon/system) based on state

### 5.2 Remember Me
- **Behavior:** Sets longer-lived session cookie
- **Visual:** Checkbox in Login form (next to "Remember Me" text)
- **Validation:** Must be checked/unchecked; no special validation

### 5.3 Form Validation
- **On submit:** Client-side validation
- **Errors:** Inline, red text, icon (⚠️) + message
- **Success:** Toast notification (sonner) + redirect

---

## 6. Placeholder Guidelines

- **Colors:** Use design-system.md tokens
- **Spacing:** 8px base unit; 24px padding around cards
- **Typography:** Inter 16px body, 20px headings
- **Icons:** Heroicons (outline) for status, shadcn for interactive elements
- **States:** Default, hover, active, disabled, focus-visible (outline)
- **Responsive:** 
  - Mobile: 1 column (cards stack)
  - Tablet: 2 columns
  - Desktop: 3 columns (dashboard stats)