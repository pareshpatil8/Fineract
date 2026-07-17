# Skill: RBT Component Design Guidelines

## When to Use

Apply this skill when designing, building, or reviewing components for the RBT design system. Ensures all components align with enterprise fintech design principles and use correct token values.

---

## Core Principles for Components

### Readability First
- Financial data must be immediately scannable
- Use clear visual hierarchy with typography tokens
- Numeric values should be right-aligned in tables
- Currency and percentage formatting must be consistent

### Consistency at Scale
- Every component must work across all enterprise modules
- Interaction patterns (hover, focus, active, disabled) must be uniform
- Component APIs should be predictable and composable

### Semantic Communication
- States must be communicated through semantic color tokens
- Success/error/warning colors map to financial outcomes (profit/loss/pending)
- Never rely on color alone — pair with icons or labels for accessibility

### Density Flexibility
- Every component must support compact, normal, and relaxed density modes
- Size variants (sm/md/lg) map to density configuration
- Padding and gaps adjust per density mode; content and font sizes remain stable

---

## Button Component

### Variants & Token Mapping

#### Primary Button
| State | Background | Text | Border |
|-------|-----------|------|--------|
| Default | `#146ef5` (app/primary) | `#ffffff` | none |
| Hover | `#1058c4` (primary/color-70) | `#ffffff` | none |
| Clicked/Active | `#0c4293` (primary/color-80) | `#ffffff` | none |
| Disabled | `#b2b9c4` (neutrals/color-70) | `#ffffff` | none |

#### Secondary Button
| State | Background | Text | Border |
|-------|-----------|------|--------|
| Default | transparent | `#146ef5` (app/primary) | `#146ef5` 1px |
| Hover | `#e7f0fe` (primary/color-0) | `#146ef5` | `#146ef5` 1px |
| Clicked/Active | `#d0e2fd` (primary/color-10) | `#146ef5` | `#146ef5` 1px |
| Disabled | transparent | `#939ba7` (neutrals/color-80) | `#b2b9c4` 1px |

#### Tertiary Button
| State | Background | Text | Border |
|-------|-----------|------|--------|
| Default | transparent | `#146ef5` (app/primary) | none |
| Hover | `#e7f0fe` (primary/color-0) | `#146ef5` | none |
| Clicked/Active | `#b8d3fc` (primary/color-20) | `#146ef5` | none |
| Disabled | transparent | `#939ba7` (neutrals/color-80) | none |

#### Table Button (contextual actions in tables)
| State | Background | Text | Border |
|-------|-----------|------|--------|
| Default | transparent | inherited | none |
| Hover | `#f1f3f6` (neutrals/color-30) | inherited | none |
| Clicked/Active | `#dadfe6` (neutrals/color-50) | inherited | none |
| Disabled | transparent | `#939ba7` (neutrals/color-80) | none |

### Button Dimensions
- Height follows `rbt-cmpnt-size` per breakpoint:
  - sm: 36px (laptop) / 38px (desktop) / 40px (mobile)
  - md: 44px (laptop) / 48px (desktop) / 48px (mobile)
  - lg: 52px (laptop) / 60px (desktop) / 56px (mobile)
- Text size: `rbt/txt/size/md` (14px) always
- Inline padding (xs): 6px (`rbt/button/xs/padding/inline`)
- Border radius: `rbt-radius/1` (4px formal / 8px customer / 16px casual)

---

## Table Component

### Token Mapping

| Element | Token | Value |
|---------|-------|-------|
| Header background (standard) | `rbt/table/header/primary` | `#ffffff` |
| Header background (modal) | `rbt/table/header/modal` | `#b8d3fc` |
| Row hover | `rbt/table/row/hover` | `#f6f7f9` |
| Row selected (level 0) | `rbt/table/row/selected/00` | `#f6f7f9` |
| Row selected (level 1) | `rbt/table/row/selected/01` | `#e7f0fe` |
| Grid lines | `rbt/stroke/color/00` | `#edeff3` |
| Header text | `rbt/txt/color/secondary` | `#5b5d61` |
| Cell text primary | `rbt/txt/color/primary` | `#202124` |
| Cell text secondary | `rbt/txt/color/tertiary` | `#797a80` |

### Table Dimensions per Breakpoint

#### Header Height (`rbt-table-size/header`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 36px | 36px | 40px |
| md | 44px | 48px | 52px |
| lg | 52px | 56px | 60px |

#### Row Height (`rbt-table-size/row`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 44px | 48px |
| md | 48px | 52px | 56px |
| lg | 56px | 60px | 64px |

### Table Typography
- Header text: `rbt/txt/size/sm` (12px), `rbt/txt/color/secondary` (#5b5d61)
- Cell primary data: `rbt/txt/size/md` (14px), `rbt/txt/color/primary` (#202124)
- Cell secondary data: `rbt/txt/size/xs` (10px), `rbt/txt/color/tertiary` (#797a80)
- Financial values: right-aligned, use semantic colors for positive/negative

---

## Tag/Badge Component

### Tag Color Variants

| Variant | Background | Icon | Text |
|---------|-----------|------|------|
| Error | `#ffdad7` | `#ff4838` | `#9f2c22` |
| Success | `#dcf3d8` | `#409a31` | `#307425` |
| Warning | `#ffedd8` | `#ffa33c` | `#a16624` |
| Info | `#e0e2fc` | `#626ff2` | `#3c45a2` |
| Inactive | `#f6f7f9` | `#56606e` | `#5b5d61` |

### Tag Decorative Palette (12 colors)
For categorical tags without semantic meaning:

| # | Hex | # | Hex |
|---|-----|---|-----|
| 0 | `#cce0ff` | 6 | `#ccf6ff` |
| 1 | `#ffcccc` | 7 | `#ccdcff` |
| 2 | `#ffe7cc` | 8 | `#d3ccff` |
| 3 | `#fffbcc` | 9 | `#efccff` |
| 4 | `#d2ffcc` | 10 | `#ffccec` |
| 5 | `#ccffed` | 11 | `#ffcccd` |

### Badge Dimensions

#### Height

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 28px | 24px | 26px |
| md | 36px | 32px | 34px |

#### Width

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 44px | 40px | 40px |
| md | 56px | 56px | 56px |

---

## Navigation Components

### Side Navigation

| Token | Hex | Source |
|-------|-----|--------|
| Background | `#041631` | primary/color-110 |
| Item expanded | `#062149` | primary/color-100 |
| Item hover | `#082c62` | primary/color-90 |
| Item selected | `#0c4293` | primary/color-80 |
| Text/Icons | `#ffffff` | white |

#### Side Nav Widths

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 0px (hidden) | 256px | 280px |
| md | 0px (hidden) | 280px | 320px |
| lg | 0px (hidden) | 320px | 360px |

### Top Navigation

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 48px | 56px | 56px |
| md | 56px | 64px | 72px |
| lg | 64px | 72px | 80px |

### Tab Navigation

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 36px | 38px |
| md | 48px | 44px | 48px |
| lg | 56px | 52px | 56px |

### Menu (Dropdown/Context)

| State | Token | Hex |
|-------|-------|-----|
| Hover | `rbt/menu/hover` | `#e7f0fe` |
| Selected | `rbt/menu/selected` | `#d0e2fd` |

---

## Icon Component

### Sizes

| Token | Value | Usage |
|-------|-------|-------|
| `icon/xs` | 14px | Inline with small text, badges, tags |
| `icon/sm` | 18px | Inline with body text, buttons, list items |
| `icon/md` | 24px | Standalone icons, navigation, action buttons |

### Colors

| Token | Hex | Usage |
|-------|-----|-------|
| `rbt/icon/color/00` | `#ffffff` | Icons on dark backgrounds (nav, primary buttons) |
| `rbt/icon/color/01` | `#757e8b` | Default/secondary icons |
| `rbt/icon/color/02` | `#374252` | Emphasized/primary icons |
| `rbt/icon/color/03` | `#146ef5` | Interactive/action icons |

---

## Modal Component

### Width Variants

| Size | Width | Use Case |
|------|-------|----------|
| xs | 300px | Confirmations, simple alerts |
| s | 375px | Single-field forms, status messages |
| m | 500px | Standard forms, content dialogs |
| l | 800px | Complex forms, data previews, multi-step flows |
| xl | 1140px | Full data tables, dashboards, comparison views |

### Modal Styling
- Border radius: `rbt-radius/2` (8px formal)
- Background: `rbt/surface/color-00` (#ffffff)
- Overlay: use opacity variant of black at 50%
- Title: `rbt/txt/size/xl` (18px), `rbt/txt/color/primary` (#202124)
- Internal padding: `spacing/6` (24px normal mode)

---

## Form Input Components

### General Input Component (`rbt-cmpnt-size`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 36px | 38px |
| md | 48px | 44px | 48px |
| lg | 56px | 52px | 60px |

### Checkbox (`rbt-checkbox-size`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 18px | 16px | 16px |
| md | 20px | 18px | 18px |
| lg | 24px | 20px | 20px |

### Radio Button (`rbt-radiobtn-size`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 18px | 16px | 16px |
| md | 20px | 18px | 18px |
| lg | 24px | 20px | 20px |

### Chip (`rbt-chip-size`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 24px | 22px | 24px |
| md | 28px | 26px | 28px |
| lg | 32px | 30px | 32px |

### Toggle (`rbt-toggle-size`)

#### Height

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 26px | 24px | 26px |
| md | 30px | 28px | 30px |
| lg | 34px | 32px | 34px |

#### Width

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 44px | 40px | 42px |
| md | 52px | 48px | 50px |
| lg | 60px | 56px | 58px |

---

## Loader Component

### Spinner (`rbt-loader-size/spinner`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 20px | 24px | 24px |
| md | 32px | 40px | 48px |
| lg | 48px | 56px | 64px |

### Bar (`rbt-loader-size/bar`)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 2px | 2px | 2px |
| md | 4px | 4px | 4px |
| lg | 6px | 6px | 8px |

---

## State Tokens (All Components)

| State | Token | Hex | Usage |
|-------|-------|-----|-------|
| Hover | `rbt/state/hover/hover` | `#e7f0fe` | Generic hover background |
| Pressing | `rbt/state/pressing/00` | `#b8d3fc` | Active/pressed state |
| Disabled bg | `rbt/state/disabled/00` | `#dadfe6` | Disabled background fill |
| Disabled border | `rbt/state/disabled/01` | `#b2b9c4` | Disabled border/outline |
| Disabled text | `rbt/state/disabled/02` | `#757e8b` | Disabled text color |

---

## Stroke/Border Tokens (All Components)

| Token | Hex | Usage |
|-------|-----|-------|
| `rbt/stroke/color/00` | `#edeff3` | Lightest — table grid lines, subtle separators |
| `rbt/stroke/color/01` | `#d1d7e0` | Default — input borders, card borders |
| `rbt/stroke/color/02` | `#b2b9c4` | Medium — focused input borders |
| `rbt/stroke/color/03` | `#939ba7` | Strong — emphasized borders |
| `rbt/stroke/color/04` | `#656f7d` | Strongest — high contrast borders |

### Stroke Widths
| Token | Value | Usage |
|-------|-------|-------|
| `stroke/0` | 0.5px | Hairline separators in dense data tables |
| `stroke/1` | 1px | Default borders (inputs, cards, buttons) |
| `stroke/2` | 1.5px | Focus rings, emphasized borders |
| `stroke/3` | 2px | Selected indicators, heavy dividers |

---

## Gradient Tokens

| Token | Hex | Source |
|-------|-----|--------|
| `gradient-01` | `#b8d3fc` | primary/color-20 |
| `gradient-02` | `#e7f0fe` | primary/color-0 |
| `gradient-03` | `#edeff3` | neutrals/color-40 |
| `gradient-01/01` | `#ffffff` | — |
| `gradient-01/02` | `#edf9ec` | success/10 |
| `gradient-01/03` | `#72a8f9` | primary/color-40 |

---

## Component Composition Rules

1. **Token-only styling** — Components must reference design tokens, never raw hex/px values
2. **State completeness** — Every interactive component needs: default, hover, focus, active, disabled states
3. **Financial context** — Components handling monetary values must support:
   - Positive/negative value coloring via semantic tokens (success=#409a31, error=#ff4838)
   - Right-aligned numeric content
   - Currency symbol positioning
4. **Responsive density** — Accept a `density` prop (compact/normal/relaxed) or inherit from layout context
5. **Breakpoint awareness** — Component sizes respond to breakpoint (mobile/laptop/desktop)
6. **Accessibility** — Minimum contrast ratios per WCAG 2.1 AA; keyboard navigation; ARIA labels for financial data context
7. **Border radius** — Always use radius tokens, adapts per personality mode (formal/customer/casual)
8. **Consistent disabled pattern** — bg: #dadfe6, border: #b2b9c4, text: #757e8b across all components

---

## Component Categories

| Category | Examples | Key Considerations |
|----------|----------|-------------------|
| Data Display | Tables, Cards, KPI tiles, Tags | Dense data, scanning speed, alignment |
| Input | Forms, Filters, Search, Checkbox, Radio, Toggle | Validation states, error messaging, sizing |
| Navigation | Tabs, Breadcrumbs, Sidebar, Top Nav | Module switching, deep hierarchies, dark theme (sidenav) |
| Feedback | Alerts, Toasts, Status badges, Loaders | Semantic color usage, urgency levels |
| Layout | Panels, Grids, Dividers, Modals | Density mode support, responsive behavior, modal widths |
| Actions | Buttons, Icon buttons, FABs | Primary/secondary/tertiary hierarchy, state tokens |
