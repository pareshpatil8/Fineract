# Skill: RBT Spacing System

## When to Use

Apply this skill when laying out components, defining gaps between elements, configuring density modes, setting border radius, stroke widths, or determining component dimensions across breakpoints.

---

## Density Modes

The RBT system supports three density modes to serve different workflow needs:

### Normal
- Balanced spacing for standard enterprise workflows
- Default mode for most screens
- Use for: forms, settings pages, general CRUD interfaces

### Compact
- Optimized for dense operational screens, data tables, and treasury workflows
- Reduces whitespace to maximize information density
- Use for: trading desks, transaction monitoring, operations dashboards, multi-column data tables

### Relaxed
- Generous spacing for analytics dashboards and customer-facing experiences
- Increases breathing room for visual comfort
- Use for: executive dashboards, client portals, reporting views, onboarding flows

---

## Spacing Scale (Resolved Pixel Values)

| Token | Normal | Compact | Relaxed | Usage |
|-------|--------|---------|---------|-------|
| `rbt-spacing/1` | **2px** | 2px | 4px | Tight grouping: inline elements, icon-to-label gaps |
| `rbt-spacing/2` | **4px** | 2px | 8px | Compact internal: internal component padding |
| `rbt-spacing/3` | **8px** | 4px | 12px | Related items: gap between closely related fields |
| `rbt-spacing/4` | **12px** | 8px | 16px | Component internal: padding within cards, inputs |
| `rbt-spacing/5` | **16px** | 12px | 24px | Standard: default gap between sibling components |
| `rbt-spacing/6` | **24px** | 16px | 32px | Group separation: space between groups of content |
| `rbt-spacing/7` | **32px** | 24px | 40px | Section internal: space within major sections |
| `rbt-spacing/8` | **40px** | 32px | 48px | Section separation: gap between distinct sections |
| `rbt-spacing/9` | **48px** | 40px | 56px | Large layout: major divisions |
| `rbt-spacing/10` | **56px** | 56px | 56px | Maximum: page margins, hero spacing |

---

## Radius Tokens (3 Personality Modes)

The radius system adapts to the application personality:

| Token | Formal | Customer Facing | Casual |
|-------|--------|----------------|--------|
| `rbt-radius/1` | **4px** | 8px | 16px |
| `rbt-radius/2` | **8px** | 16px | 32px |
| `rbt-radius/3` | **16px** | 32px | 32px |
| `rbt-radius/4` | **32px** | 32px | 32px |

### Radius Mode Guidelines

| Mode | Use For |
|------|---------|
| **Formal** | Treasury systems, banking ops, compliance, operations dashboards |
| **Customer Facing** | Client portals, customer onboarding, external-facing tools |
| **Casual** | Internal tools, prototyping, innovation labs |

### Radius Usage by Component

| Component | Recommended Radius |
|-----------|--------------------|
| Buttons | `rbt-radius/1` |
| Cards / Panels | `rbt-radius/2` |
| Modals / Dialogs | `rbt-radius/2` |
| Input fields | `rbt-radius/1` |
| Tags / Chips | `rbt-radius/4` (pill shape) |
| Tooltips | `rbt-radius/1` |
| Avatars | `rbt-radius/4` (full circle) |

---

## Stroke Widths

| Token | Value | Usage |
|-------|-------|-------|
| `stroke/0` | **0.5px** | Hairline borders, subtle separators |
| `stroke/1` | **1px** | Default borders, input outlines, table grid lines |
| `stroke/2` | **1.5px** | Emphasized borders, active input focus rings |
| `stroke/3` | **2px** | Heavy borders, selected item indicators, key dividers |

---

## Component Dimensions (Responsive Breakpoints)

### Breakpoint Definitions

| Breakpoint | Range | Screen |
|-----------|-------|--------|
| Mobile | <= 768px | 440 x 956px |
| Laptop | 769 - 1440px | 1366 x 694px |
| Desktop | > 1440px | 1920 x 1080px |

### Component Size: `rbt-cmpnt-size` (General Input/Button Height)

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 36px | 38px |
| md | 48px | 44px | 48px |
| lg | 56px | 52px | 60px |

### Top Navigation: `rbt-topNav-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 48px | 56px | 56px |
| md | 56px | 64px | 72px |
| lg | 64px | 72px | 80px |

### Side Navigation: `rbt-sideNav-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 0px (hidden) | 256px | 280px |
| md | 0px (hidden) | 280px | 320px |
| lg | 0px (hidden) | 320px | 360px |

### Tab Navigation: `rbt-tabNav-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 36px | 38px |
| md | 48px | 44px | 48px |
| lg | 56px | 52px | 56px |

### Table Header: `rbt-table-size/header`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 36px | 36px | 40px |
| md | 44px | 48px | 52px |
| lg | 52px | 56px | 60px |

### Table Row: `rbt-table-size/row`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 40px | 44px | 48px |
| md | 48px | 52px | 56px |
| lg | 56px | 60px | 64px |

### Checkbox: `rbt-checkbox-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 18px | 16px | 16px |
| md | 20px | 18px | 18px |
| lg | 24px | 20px | 20px |

### Radio Button: `rbt-radiobtn-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 18px | 16px | 16px |
| md | 20px | 18px | 18px |
| lg | 24px | 20px | 20px |

### Chip: `rbt-chip-size`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 24px | 22px | 24px |
| md | 28px | 26px | 28px |
| lg | 32px | 30px | 32px |

### Toggle: `rbt-toggle-size`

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

### Badge: `rbt-badge-size`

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

### Loader - Spinner: `rbt-loader-size/spinner`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 20px | 24px | 24px |
| md | 32px | 40px | 48px |
| lg | 48px | 56px | 64px |

### Loader - Bar: `rbt-loader-size/bar`

| Size | Mobile | Laptop | Desktop |
|------|--------|--------|---------|
| sm | 2px | 2px | 2px |
| md | 4px | 4px | 4px |
| lg | 6px | 6px | 8px |

---

## Spacing Application Rules

1. Use `spacing/5` as the default spacing between sibling components
2. `spacing/1` is for intra-component spacing only (icon + text, badge content)
3. Never mix density modes on the same screen — pick one and apply consistently
4. Data tables in compact mode: use `spacing/1` for cell padding, `spacing/3` for row gaps
5. Cards and panels: use `spacing/5` for internal padding in normal mode, `spacing/3` in compact
6. Page-level containers always use `spacing/10` for outer margins regardless of density mode
7. Form field gaps: `spacing/4` in normal mode, `spacing/3` in compact
8. Button groups (inline): `spacing/3` gap between buttons
9. Section titles to content: `spacing/4` in normal, `spacing/3` in compact
10. Modal internal padding: `spacing/6` in normal mode

---

## Quick Reference — Common Patterns

### Card Layout (Normal mode)
```
Padding: spacing/5 (16px)
Title to content gap: spacing/4 (12px)
Content items gap: spacing/3 (8px)
Card to card gap: spacing/5 (16px)
Border radius: radius/2 (8px formal)
Border: stroke/1 (1px) in stroke/color/00 (#edeff3)
```

### Data Table (Compact mode)
```
Cell padding horizontal: spacing/3 (4px compact)
Cell padding vertical: spacing/2 (2px compact)
Header height: 36-56px (per breakpoint and size variant)
Row height: 44-64px (per breakpoint and size variant)
Border: stroke/0 (0.5px) in stroke/color/00 (#edeff3)
```

### Form Layout (Normal mode)
```
Field to field gap: spacing/4 (12px)
Label to input gap: spacing/2 (4px)
Section to section gap: spacing/7 (32px)
Input height: rbt-cmpnt-size/md (44px laptop)
Input border radius: radius/1 (4px formal)
Input border: stroke/1 (1px) in stroke/color/01 (#d1d7e0)
```
