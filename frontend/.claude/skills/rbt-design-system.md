# RBT Design System — Foundation Reference

## Overview

The RBT Design System is optimized for enterprise fintech workflows, treasury systems, banking operations, dense data interfaces, and AI-readable Figma Make Kit generation.

---

## 01 — Design Principles

| Principle | Description |
|-----------|-------------|
| Readability First | Optimize interfaces for rapid scanning and high-volume financial operations |
| Consistency at Scale | Maintain consistent interaction patterns and layouts across enterprise modules |
| Semantic Communication | Use color, spacing, and hierarchy to communicate workflow meaning and operational states |
| Density Flexibility | Support compact and relaxed layouts depending on workflow complexity and user needs |

---

## 02 — Color Foundations

**Architecture:** Three-tier color system — Brand (raw palette) > Semantic (intent) > Surface (containers).

### App/Semantic Tokens (Resolved Values)

| Token | Hex | Purpose |
|-------|-----|---------|
| `rbt/app/primary` | `#146ef5` | Primary actions, selected states, links |
| `rbt/app/accent` | `#f59b14` | CTA emphasis, highlights |
| `rbt/app/success` | `#409a31` | Positive values, confirmations, profit |
| `rbt/app/error` | `#ff4838` | Errors, destructive actions, loss |
| `rbt/app/warning` | `#ffa33c` | Caution, pending, at-risk |
| `rbt/app/info` | `#626ff2` | Informational, tooltips |
| `rbt/app/background` | `#eef2f8` | App background |
| `rbt/app/bnw/black` | `#131416` | Pure black reference |
| `rbt/app/bnw/white` | `#ffffff` | Pure white reference |

### Surface Tokens

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/surface/color-00` | `#ffffff` | neutrals/color-0 |
| `rbt/surface/color-01` | `#f1f3f6` | neutrals/color-30 |
| `rbt/surface/color-02` | `#d1d7e0` | neutrals/color-60 |
| `rbt/surface/color-03` | `#b2b9c4` | neutrals/color-70 |
| `rbt/surface/new/light` | `#f6f7f9` | neutrals/color-20 |
| `rbt/surface/new/subtle` | `#fafbfc` | neutrals/color-10 |

### Text Color Tokens

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/txt/color/primary` | `#202124` | black/color-70 |
| `rbt/txt/color/secondary` | `#5b5d61` | black/color-50 |
| `rbt/txt/color/tertiary` | `#797a80` | black/color-40 |
| `rbt/txt/color/light` | `#96989e` | black/color-20 |
| `rbt/txt/color/link` | `#146ef5` | primary/color-60 |
| `rbt/txt/color/white` | `#ffffff` | — |

---

## 03 — Typography Foundations

**Purpose:** Optimized for readability in dense enterprise and financial workflows.

### Type Scale (Resolved Pixel Values)

| Token | Size | Usage |
|-------|------|-------|
| `rbt/txt/size/xs` | 10px | Caption, metadata, timestamps, footnotes |
| `rbt/txt/size/sm` | 12px | Secondary labels, breadcrumbs, column headers |
| `rbt/txt/size/md` | 14px | Default body text, table cells, form inputs |
| `rbt/txt/size/lg` | 16px | Emphasized body, sub-headings |
| `rbt/txt/size/xl` | 18px | Section headings, card titles, modal titles |
| `rbt/txt/size/xxl` | 24px | Page headings, dashboard headers |
| `rbt/txt/size/xxxl` | 32px | Hero headings, display text |

---

## 04 — Spacing Foundations

### Density Modes (Resolved Pixel Values)

| Token | Normal | Compact | Relaxed |
|-------|--------|---------|---------|
| `spacing/1` | 2px | 2px | 4px |
| `spacing/2` | 4px | 2px | 8px |
| `spacing/3` | 8px | 4px | 12px |
| `spacing/4` | 12px | 8px | 16px |
| `spacing/5` | 16px | 12px | 24px |
| `spacing/6` | 24px | 16px | 32px |
| `spacing/7` | 32px | 24px | 40px |
| `spacing/8` | 40px | 32px | 48px |
| `spacing/9` | 48px | 40px | 56px |
| `spacing/10` | 56px | 56px | 56px |

### Spacing Usage Guidelines

| Token | Meaning | Usage |
|-------|---------|-------|
| `spacing/1` | Tight grouping | Inline elements, icon-to-label gaps, badge padding |
| `spacing/2` | Compact internal | Internal component padding in compact mode |
| `spacing/3` | Related items | Gap between closely related form fields or list items |
| `spacing/5` | Standard component | Default gap between components, card padding |
| `spacing/8` | Section separation | Gap between distinct content sections |
| `spacing/10` | Large layout | Page margins, major section divisions |

---

## 05 — Radius Tokens

### Radius Modes (Personality)

| Token | Formal | Customer Facing | Casual |
|-------|--------|----------------|--------|
| `rbt-radius/1` | 4px | 8px | 16px |
| `rbt-radius/2` | 8px | 16px | 32px |
| `rbt-radius/3` | 16px | 32px | 32px |
| `rbt-radius/4` | 32px | 32px | 32px |

---

## 06 — Stroke Widths

| Token | Value |
|-------|-------|
| `stroke/0` | 0.5px |
| `stroke/1` | 1px |
| `stroke/2` | 1.5px |
| `stroke/3` | 2px |

---

## 07 — Icon Sizes

| Token | Value |
|-------|-------|
| `icon/xs` | 14px |
| `icon/sm` | 18px |
| `icon/md` | 24px |

---

## 08 — Modal Widths

| Token | Value |
|-------|-------|
| `modal/xs` | 300px |
| `modal/s` | 375px |
| `modal/m` | 500px |
| `modal/l` | 800px |
| `modal/xl` | 1140px |

---

## 09 — Breakpoints & App Dimensions

| Breakpoint | Screen Width | Screen Height |
|------------|-------------|---------------|
| Mobile (<=768px) | 440px | 956px |
| Laptop (769-1440px) | 1366px | 694px |
| Desktop (>1440px) | 1920px | 1080px |

Default app dimension: 1366x768px (browser viewport: 1366x694px).

---

## 10 — Token Naming Convention

All tokens follow the pattern: `rbt/{category}/{property}`

- Colors: `rbt/brand/*`, `rbt/app/*`, `rbt/surface/*`
- Typography: `rbt/txt/size/*`, `rbt/txt/color/*`
- Spacing: `rbt-spacing/{scale}`
- Radius: `rbt-radius/{level}`
- Components: `rbt/{component}/{variant}/{property}`

---

## 11 — Financial Context Color Mapping

| Financial State | Token | Color |
|----------------|-------|-------|
| Profit / Gain | `rbt/app/success` | `#409a31` |
| Loss / Decline | `rbt/app/error` | `#ff4838` |
| Pending / At-risk | `rbt/app/warning` | `#ffa33c` |
| Informational | `rbt/app/info` | `#626ff2` |
| Active / Selected | `rbt/app/primary` | `#146ef5` |
