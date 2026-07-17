# Skill: RBT Color Token Usage

## When to Use

Apply this skill when creating or reviewing UI components, selecting colors for states, or implementing themed surfaces in the RBT design system.

---

## Token Architecture

The RBT color system uses a three-tier architecture:

### Tier 1 — Brand Tokens (raw palette)

Never use directly in components; always reference through semantic or surface tokens.

### Tier 2 — Semantic Tokens (intent-based)

Use these to communicate meaning and state in the UI.

### Tier 3 — Surface/Component Tokens (applied contexts)

Use these for specific UI contexts (buttons, tables, navigation, etc.).

---

## App/Semantic Color Tokens (Resolved)

| Token | Hex | Alias Source |
|-------|-----|-------------|
| `rbt/app/primary` | `#146ef5` | rbt/brand/primary/color-60 |
| `rbt/app/accent` | `#f59b14` | rbt/brand/accent/color-60 |
| `rbt/app/success` | `#409a31` | rbt/brand/semantic/success/color-80 |
| `rbt/app/error` | `#ff4838` | rbt/brand/semantic/error/color-70 |
| `rbt/app/warning` | `#ffa33c` | rbt/brand/semantic/warning/color-70 |
| `rbt/app/info` | `#626ff2` | rbt/brand/semantic/info/color-70 |
| `rbt/app/background` | `#eef2f8` | — |
| `rbt/app/bnw/black` | `#131416` | — |
| `rbt/app/bnw/white` | `#ffffff` | — |

---

## Brand Color Scales (Full Palette)

### Primary Scale (`rbt/brand/primary/`)

| Step | Hex | Notes |
|------|-----|-------|
| color-0 | `#e7f0fe` | Lightest tint, hover backgrounds |
| color-10 | `#d0e2fd` | Selected/active backgrounds |
| color-20 | `#b8d3fc` | Pressed states, table headers |
| color-30 | `#a1c5fb` | |
| color-40 | `#72a8f9` | |
| color-50 | `#438bf7` | |
| color-60 | `#146ef5` | **RBT Primary** (app/primary) |
| color-70 | `#1058c4` | Hover on primary buttons |
| color-80 | `#0c4293` | Pressed/clicked on primary buttons |
| color-90 | `#082c62` | Side nav hover |
| color-100 | `#062149` | Side nav expanded |
| color-110 | `#041631` | Side nav background |
| color-120 | `#020b18` | |
| color-130 | `#000000` | |

### Accent Scale (`rbt/brand/accent/`)

| Step | Hex | Notes |
|------|-----|-------|
| color-0 | `#fef5e7` | |
| color-10 | `#fdebd0` | |
| color-20 | `#fce1b8` | |
| color-30 | `#fbd7a1` | |
| color-40 | `#f9c372` | |
| color-50 | `#f7af43` | |
| color-60 | `#f59b14` | **RBT Accent** (app/accent) |
| color-70 | `#c47c10` | |
| color-80 | `#935d0c` | |
| color-90 | `#623e08` | |
| color-100 | `#492e06` | |
| color-110 | `#311f04` | |
| color-120 | `#180f02` | |
| color-130 | `#000000` | |

### Neutrals Scale (`rbt/brand/neutrals/`)

| Step | Hex | Usage |
|------|-----|-------|
| color-0 | `#ffffff` | Surface color-00, white base |
| color-10 | `#fafbfc` | Surface new/subtle |
| color-20 | `#f6f7f9` | Surface new/light, table row hover |
| color-30 | `#f1f3f6` | Surface color-01, button table hover |
| color-40 | `#edeff3` | Stroke color/00 |
| color-50 | `#dadfe6` | State disabled/00, button table clicked |
| color-60 | `#d1d7e0` | Surface color-02, stroke color/01 |
| color-70 | `#b2b9c4` | Surface color-03, stroke color/02, button primary disabled |
| color-80 | `#939ba7` | Stroke color/03, button secondary disabled |
| color-90 | `#757e8b` | Icon color/01, state disabled/02 |
| color-100 | `#656f7d` | Stroke color/04 |
| color-110 | `#56606e` | Tag inactive icon |
| color-120 | `#465160` | |
| color-130 | `#374252` | Icon color/02 |

### Black Scale (`rbt/brand/black/`)

| Step | Hex | Usage |
|------|-----|-------|
| color-0 | `#b4b6bd` | |
| color-10 | `#a5a7ae` | |
| color-20 | `#96989e` | Text color/light |
| color-30 | `#88898f` | |
| color-40 | `#797a80` | Text color/tertiary |
| color-50 | `#5b5d61` | Text color/secondary, tag inactive text |
| color-60 | `#3e3f43` | |
| color-70 | `#202124` | Text color/primary |
| color-80 | `#1a1a1d` | |
| color-90 | `#131416` | App bnw/black |
| color-100 | `#0d0d0e` | |

### Semantic/Error Scale (`rbt/brand/semantic/error/`)

| Step | Hex | Usage |
|------|-----|-------|
| 10 | `#ffedeb` | |
| 20 | `#ffdad7` | Tag error background |
| 30 | `#ffc8c3` | |
| 40 | `#ffb6af` | |
| 50 | `#ff9188` | |
| 60 | `#ff6d60` | |
| 70 | `#ff4838` | **App Error** |
| 80 | `#cf3a2d` | |
| 90 | `#9f2c22` | Tag error text |
| 100 | `#6f1d16` | |
| 110 | `#571611` | |
| 120 | `#3f0f0b` | |
| 130 | `#270806` | |

### Semantic/Info Scale (`rbt/brand/semantic/info/`)

| Step | Hex | Usage |
|------|-----|-------|
| 10 | `#eff1fe` | |
| 20 | `#e0e2fc` | Tag info background |
| 30 | `#d0d4fb` | |
| 40 | `#c0c5fa` | |
| 50 | `#a1a9f7` | |
| 60 | `#818cf5` | |
| 70 | `#626ff2` | **App Info** |
| 80 | `#4f5aca` | |
| 90 | `#3c45a2` | Tag info text |
| 100 | `#293179` | |
| 110 | `#1f2665` | |
| 120 | `#161c51` | |
| 130 | `#0c113d` | |

### Semantic/Success Scale (`rbt/brand/semantic/success/`)

| Step | Hex | Usage |
|------|-----|-------|
| 10 | `#edf9ec` | |
| 20 | `#dcf3d8` | Tag success background |
| 30 | `#caecc5` | |
| 40 | `#b9e6b1` | |
| 50 | `#96da8b` | |
| 60 | `#73cd64` | |
| 70 | `#50c13d` | |
| 80 | `#409a31` | **App Success** |
| 90 | `#307425` | Tag success text |
| 100 | `#204d18` | |
| 110 | `#183a12` | |
| 120 | `#10270c` | |
| 130 | `#081306` | |

### Semantic/Warning Scale (`rbt/brand/semantic/warning/`)

| Step | Hex | Usage |
|------|-----|-------|
| 10 | `#fff6eb` | |
| 20 | `#ffedd8` | Tag warning background |
| 30 | `#ffe3c4` | |
| 40 | `#ffdab1` | |
| 50 | `#ffc88a` | |
| 60 | `#ffb563` | |
| 70 | `#ffa33c` | **App Warning** |
| 80 | `#d08430` | |
| 90 | `#a16624` | Tag warning text |
| 100 | `#714718` | |
| 110 | `#5a3812` | |
| 120 | `#42290c` | |
| 130 | `#2b1906` | |

---

## Analytics/Chart Colors (`rbt/brand/analytics/`)

| Token | Hex |
|-------|-----|
| color-00 | `#012966` |
| color-01 | `#f88923` |
| color-02 | `#ce6607` |
| color-03 | `#39db53` |
| color-04 | `#2e9b3f` |
| color-05 | `#3f46ca` |
| color-06 | `#7326d4` |
| color-07 | `#de3d81` |
| color-08 | `#e8c700` |
| color-09 | `#2b7fff` |
| color-10 | `#00c951` |
| color-11 | `#ad46ff` |
| color-12 | `#ff6900` |

Semantic aliases for charts:
- blue: `#146ef5`
- error: `#ff4838`
- info: `#626ff2`
- success: `#409a31`
- warning: `#ffa33c`

---

## Component Color Tokens

### Button Tokens (`rbt/button/`)

#### Primary Button

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/button/primary/clicked` | `#0c4293` | primary/color-80 |
| `rbt/button/primary/disabled` | `#b2b9c4` | neutrals/color-70 |
| `rbt/button/primary/hover` | `#1058c4` | primary/color-70 |

Background default: `rbt/app/primary` = `#146ef5`
Text: `#ffffff`

#### Secondary Button

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/button/secondary/clicked` | `#d0e2fd` | primary/color-10 |
| `rbt/button/secondary/disabled` | `#939ba7` | neutrals/color-80 |
| `rbt/button/secondary/hover` | `#e7f0fe` | primary/color-0 |
| `rbt/button/secondary/stroke` | `#146ef5` | app/primary |
| `rbt/button/secondary/stroke-disabled` | `#b2b9c4` | neutrals/color-70 |
| `rbt/button/secondary/text` | `#146ef5` | app/primary |

Background default: transparent

#### Tertiary Button

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/button/tertiary/clicked` | `#b8d3fc` | primary/color-20 |
| `rbt/button/tertiary/disabled` | `#939ba7` | neutrals/color-80 |
| `rbt/button/tertiary/hover` | `#e7f0fe` | primary/color-0 |

#### Table Button

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/button/table/clicked` | `#dadfe6` | neutrals/color-50 |
| `rbt/button/table/disabled` | `#939ba7` | neutrals/color-80 |
| `rbt/button/table/hover` | `#f1f3f6` | neutrals/color-30 |

### Surface Tokens (`rbt/surface/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/surface/color-00` | `#ffffff` | neutrals/color-0 |
| `rbt/surface/color-01` | `#f1f3f6` | neutrals/color-30 |
| `rbt/surface/color-02` | `#d1d7e0` | neutrals/color-60 |
| `rbt/surface/color-03` | `#b2b9c4` | neutrals/color-70 |
| `rbt/surface/new/light` | `#f6f7f9` | neutrals/color-20 |
| `rbt/surface/new/subtle` | `#fafbfc` | neutrals/color-10 |

### Stroke Tokens (`rbt/stroke/color/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/stroke/color/00` | `#edeff3` | neutrals/color-40 |
| `rbt/stroke/color/01` | `#d1d7e0` | neutrals/color-60 |
| `rbt/stroke/color/02` | `#b2b9c4` | neutrals/color-70 |
| `rbt/stroke/color/03` | `#939ba7` | neutrals/color-80 |
| `rbt/stroke/color/04` | `#656f7d` | neutrals/color-100 |

### State Tokens (`rbt/state/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/state/disabled/00` | `#dadfe6` | neutrals/color-50 |
| `rbt/state/disabled/01` | `#b2b9c4` | neutrals/color-70 |
| `rbt/state/disabled/02` | `#757e8b` | neutrals/color-90 |
| `rbt/state/hover/hover` | `#e7f0fe` | primary/color-0 |
| `rbt/state/pressing/00` | `#b8d3fc` | primary/color-20 |

### Icon Color Tokens (`rbt/icon/color/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/icon/color/00` | `#ffffff` | white |
| `rbt/icon/color/01` | `#757e8b` | neutrals/color-90 |
| `rbt/icon/color/02` | `#374252` | neutrals/color-130 |
| `rbt/icon/color/03` | `#146ef5` | app/primary |

### Menu Tokens (`rbt/menu/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/menu/hover` | `#e7f0fe` | primary/color-0 |
| `rbt/menu/selected` | `#d0e2fd` | primary/color-10 |

### Side Navigation (`rbt/sideNav/`)

| Token | Hex | Source |
|-------|-----|--------|
| `background-color` | `#041631` | primary/color-110 |
| `expanded-color` | `#062149` | primary/color-100 |
| `hover-color` | `#082c62` | primary/color-90 |
| `selected-color` | `#0c4293` | primary/color-80 |

### Table Tokens (`rbt/table/`)

| Token | Hex | Source |
|-------|-----|--------|
| `rbt/table/header/modal` | `#b8d3fc` | primary/color-20 |
| `rbt/table/header/primary` | `#ffffff` | surface/color-00 |
| `rbt/table/row/hover` | `#f6f7f9` | neutrals/color-20 |
| `rbt/table/row/selected/00` | `#f6f7f9` | neutrals/color-20 |
| `rbt/table/row/selected/01` | `#e7f0fe` | primary/color-0 |

### Tag Tokens (`rbt/tag/`)

#### Tag Backgrounds

| Variant | Hex | Source |
|---------|-----|--------|
| error | `#ffdad7` | error/20 |
| inactive | `#f6f7f9` | neutrals/color-20 |
| info | `#e0e2fc` | info/20 |
| success | `#dcf3d8` | success/20 |
| warning | `#ffedd8` | warning/20 |

#### Tag Icon Colors

| Variant | Hex | Source |
|---------|-----|--------|
| error | `#ff4838` | app/error |
| inactive | `#56606e` | neutrals/color-110 |
| info | `#626ff2` | app/info |
| success | `#409a31` | app/success |
| warning | `#ffa33c` | app/warning |

#### Tag Text Colors

| Variant | Hex | Source |
|---------|-----|--------|
| error | `#9f2c22` | error/90 |
| inactive | `#5b5d61` | black/color-50 |
| info | `#3c45a2` | info/90 |
| success | `#307425` | success/90 |
| warning | `#a16624` | warning/90 |

#### Tag Color Palette (12 decorative colors)

| Index | Hex |
|-------|-----|
| 0 | `#cce0ff` |
| 1 | `#ffcccc` |
| 2 | `#ffe7cc` |
| 3 | `#fffbcc` |
| 4 | `#d2ffcc` |
| 5 | `#ccffed` |
| 6 | `#ccf6ff` |
| 7 | `#ccdcff` |
| 8 | `#d3ccff` |
| 9 | `#efccff` |
| 10 | `#ffccec` |
| 11 | `#ffcccd` |

### Gradient Tokens

| Token | Hex | Source |
|-------|-----|--------|
| `gradient-01` | `#b8d3fc` | primary/color-20 |
| `gradient-02` | `#e7f0fe` | primary/color-0 |
| `gradient-03` | `#edeff3` | neutrals/color-40 |
| `gradient-01/01` | `#ffffff` | — |
| `gradient-01/02` | `#edf9ec` | success/10 |
| `gradient-01/03` | `#72a8f9` | primary/color-40 |

---

## Opacity Variants

Available at 5%, 15%, 25%, 50%, 75% for each semantic color:

| Base Color | 5% | 15% | 25% | 50% | 75% |
|------------|----|----|----|----|-----|
| accent (`#f59b14`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| black (`#131416`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| error (`#ff4838`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| info (`#626ff2`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| primary (`#146ef5`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| success (`#409a31`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| warning (`#ffa33c`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |
| white (`#ffffff`) | 5% opacity | 15% opacity | 25% opacity | 50% opacity | 75% opacity |

Use opacity variants for overlay backgrounds, skeleton loaders, disabled overlays, and translucent effects.

---

## Rules

1. Always use semantic tokens for interactive states — never hardcode hex values
2. Surface tokens define elevation hierarchy — `color-00` < `color-01` < `color-02` < `color-03`
3. Brand tokens are for design reference only; map through semantic/surface layers
4. Financial data should use `rbt/app/success` for positive and `rbt/app/error` for negative values
5. Warning states in treasury/banking workflows must use `rbt/app/warning` for pending or at-risk transactions
6. Tag colors use lighter scale steps (20) for backgrounds and darker steps (90) for text to ensure contrast
7. Button disabled states always use neutrals (70 for backgrounds, 80 for text)
8. Side navigation uses the darkest end of the primary scale (80-110)
9. For chart/analytics colors, use the dedicated `rbt/brand/analytics` palette — do not reuse semantic tokens
10. Opacity variants should only be used for overlays and translucent effects, never for solid backgrounds
