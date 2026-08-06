# Skill: RBT Typography System

## When to Use

Apply this skill when setting text styles, creating content hierarchies, or building typographic layouts for enterprise financial interfaces.

---

## Design Intent

Typography tokens are optimized for readability in dense enterprise and financial workflows. The system prioritizes rapid scanning of high-volume data.

---

## Type Scale (Resolved Pixel Values)

| Token | Size | Role | Typical Use Cases |
|-------|------|------|-------------------|
| `rbt/txt/size/xs` | **10px** | Caption | Metadata, timestamps, footnotes, table cell secondary info, badge labels |
| `rbt/txt/size/sm` | **12px** | Secondary | Labels, breadcrumbs, tag text, helper text, column headers, tooltips |
| `rbt/txt/size/md` | **14px** | Body (default) | Body copy, table cell primary data, form inputs, descriptions, buttons |
| `rbt/txt/size/lg` | **16px** | Emphasized body | Emphasized content, sub-headings, navigation items, KPI labels |
| `rbt/txt/size/xl` | **18px** | Section heading | Card titles, section headers, modal titles, sidebar headings |
| `rbt/txt/size/xxl` | **24px** | Page heading | Page titles, dashboard headers, main navigation labels |
| `rbt/txt/size/xxxl` | **32px** | Display / Hero | Hero headings, onboarding titles, large display numbers |

---

## Text Color Tokens (Resolved Hex Values)

| Token | Hex | Source | Usage |
|-------|-----|--------|-------|
| `rbt/txt/color/primary` | `#202124` | black/color-70 | Main body text, headings, primary content |
| `rbt/txt/color/secondary` | `#5b5d61` | black/color-50 | Supporting text, descriptions, less prominent labels |
| `rbt/txt/color/tertiary` | `#797a80` | black/color-40 | Placeholder text, disabled labels, metadata |
| `rbt/txt/color/light` | `#96989e` | black/color-20 | Watermark text, very low-emphasis content |
| `rbt/txt/color/link` | `#146ef5` | primary/color-60 | Hyperlinks, clickable text, navigation links |
| `rbt/txt/color/white` | `#ffffff` | — | Text on dark backgrounds (nav, buttons, overlays) |

---

## Hierarchy Guidelines

### Recommended hierarchy per view type:

#### Data Tables
| Element | Size Token | Color Token |
|---------|-----------|-------------|
| Column header | `sm` (12px) | `txt/color/secondary` |
| Cell primary data | `md` (14px) | `txt/color/primary` |
| Cell secondary info | `xs` (10px) | `txt/color/tertiary` |
| Table title | `xl` (18px) | `txt/color/primary` |

#### Forms
| Element | Size Token | Color Token |
|---------|-----------|-------------|
| Field label | `sm` (12px) | `txt/color/secondary` |
| Input value | `md` (14px) | `txt/color/primary` |
| Helper/error text | `xs` (10px) | `txt/color/tertiary` or semantic |
| Section heading | `lg` (16px) | `txt/color/primary` |

#### Dashboards
| Element | Size Token | Color Token |
|---------|-----------|-------------|
| Page title | `xxl` (24px) | `txt/color/primary` |
| KPI value | `xxl` (24px) or `xxxl` (32px) | `txt/color/primary` |
| KPI label | `sm` (12px) | `txt/color/secondary` |
| Card title | `lg` (16px) | `txt/color/primary` |
| Card body | `md` (14px) | `txt/color/secondary` |

#### Modals
| Element | Size Token | Color Token |
|---------|-----------|-------------|
| Modal title | `xl` (18px) | `txt/color/primary` |
| Body content | `md` (14px) | `txt/color/primary` |
| Footer actions | `md` (14px) | varies |

---

## Financial Data Typography

| Data Type | Recommended Size | Alignment | Notes |
|-----------|-----------------|-----------|-------|
| Currency amounts | `md` (14px) or larger | Right-aligned | Use tabular/monospace numerals |
| Percentages | `md` (14px) | Right-aligned | Include +/- prefix with color coding |
| Account numbers | `sm` (12px) | Left-aligned | May use monospace for alignment |
| Transaction IDs | `xs` (10px) | Left-aligned | Secondary reference data |
| Date/time | `xs` (10px) or `sm` (12px) | Left-aligned | Depends on prominence |
| KPI/headline numbers | `xxl` (24px) or `xxxl` (32px) | Left or center | Dashboard hero numbers |

---

## Usage Rules

1. Default to `rbt/txt/size/md` (14px) for all body content — this is the baseline
2. Use `rbt/txt/size/xs` (10px) sparingly for supporting metadata; never for primary content
3. Data tables: headers use `sm` (12px), cell data uses `md` (14px), secondary cell info uses `xs` (10px)
4. Financial figures and amounts should use `md` (14px) or higher for readability
5. Maintain max 3 size levels per view to avoid visual noise in dense interfaces
6. Page headings (`xxl` = 24px) should appear once per view at the top level only
7. `xxxl` (32px) is reserved for hero/display contexts only — never in dense operational views
8. Always pair size tokens with appropriate color tokens for proper hierarchy
9. Links must always use `rbt/txt/color/link` (#146ef5) — never underline-only without color

---

## Density Considerations

- **Compact mode:** Reduce line-height, not font size. Token sizes remain constant across all density modes.
- **Normal mode:** Standard line-height (typically 1.4-1.5x font size).
- **Relaxed mode:** Increase line-height and paragraph spacing for dashboards and reporting views.
- Never go below `xs` (10px) — financial data requires minimum legibility thresholds.
- Button text is always `md` (14px) regardless of density mode.

---

## Contrast Requirements

| Text Color | Background | Contrast Ratio | WCAG Level |
|------------|-----------|----------------|------------|
| `primary` (#202124) | `surface/color-00` (#ffffff) | >15:1 | AAA |
| `secondary` (#5b5d61) | `surface/color-00` (#ffffff) | >7:1 | AAA |
| `tertiary` (#797a80) | `surface/color-00` (#ffffff) | >4.5:1 | AA |
| `light` (#96989e) | `surface/color-00` (#ffffff) | ~3.5:1 | AA Large only |
| `white` (#ffffff) | `app/primary` (#146ef5) | >4.5:1 | AA |

Note: `txt/color/light` does NOT meet AA for small text — use only for decorative or large text.
