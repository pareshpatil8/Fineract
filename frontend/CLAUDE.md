# Claude Instructions: Mifos Theme Migration

This document guides Claude on the architectural rules, UI constraints, and component mapping for migrating the Mifos application theme. 

## 🎯 Migration Objective
Transform the legacy Mifos UI into a modern, accessible interface using the new Design System. Maintain the functional workflows defined in the [Mifos User Manual](https://mifosforge.jira.com/wiki/spaces/docs/pages/52035622/User+Manual) refer sublinks too.

---

## 🛠️ Technical Stack Constraints
*   **Framework:** Angular (latest stable compatible with Mifos Open Banking architecture).
*   **UI Libraries:** Angular Material.
*   **Styling Engine:** Tailwind CSS (v3+ or v4+ utilities).

---

## 🎨 Design Reference Tokens
Refer strictly to these external sources for layout and token values:
*   **Core Design System:** [Figma Token Board](https://www.figma.com/design/Mpn86F4pH7o86s4dGhCbnV) (Color palettes, typography scales, spacing tokens).
*   **Application Layout:** [Figma Layout Wireframes](https://www.figma.com/design/VytAffQsuL0NTdF5m7dyNV) (Shell, sidebar navigation, top header, content grid).

---

## 🧱 Component Implementation Matrix

### 1. Global Shell & Layout
*   Follow structural blueprints from the [Layout Figma](https://www.figma.com/design/VytAffQsuL0NTdF5m7dyNV).
*   Use **Tailwind CSS Grid/Flexbox** for the viewport layout wrapper.
*   Use **Angular Material Sidenav (`mat-sidenav`)** for the main responsive navigation.

### 2. Form Controls & Data Inputs
*   Prefer **Angular Material** for standard user inputs to ensure accessible forms (`mat-form-field`, `mat-input`, `mat-select`).
*   Style input states (hover, focus, error) using Tailwind utilities mapped to the [Figma Design System](https://www.figma.com/design/Mpn86F4pH7o86s4dGhCbnV).

### 3. Data Tables & Advanced Complex UI
*   Override Angular Material structural classes using Tailwind CSS (`@apply` or custom theme passes) to match Figma specs.

---

## 📋 Code Generation Instructions for Claude

### Styling Strategy
*   **Do not** inject hardcoded hex values (e.g., `#000000`).
*   **Do** use standard semantic Tailwind classes configured from the design system (e.g., `text-primary`, `bg-surface-100`).
*   Ensure full dark/light mode compatibility if tokens exist in the Design System.

## Recent Changes (ui-changes-clean branch)
- Dark mode: full dark/light theme toggle via Angular Material theming
- Collection sheet: staff name column, improved group filtering
- OnPush change detection applied across components for performance
- ~100+ labels fixed to Title Case in en-US.json
- Login template: removed nested HTML comment (NG5002 fix)

## Important Note

Use Context7 to check up-to-date documentation when needed for the implementation of new libraries or frameworks, or adding features using them

Integrate the Playwright MCP to automate headless browser verification of every UI update, asserting that rendered CSS properties and visual snapshots achieve 1:1 parity with the Figma theme tokens and architectural performance budgets.


## 🚦 Verification Checklist
Before outputting any code, verify:
1. Does this file match the structures in the [Layout Figma](https://www.figma.com/design/VytAffQsuL0NTdF5m7dyNV)?
2. Are the color styles correctly pulling from the [Design System Figma](https://www.figma.com/design/Mpn86F4pH7o86s4dGhCbnV)?
3. Are standard inputs and complex tables using Angular Material?
4. Are all functional requirements aligned with the [Mifos User Manual](https://mifosforge.jira.com/wiki/spaces/docs/pages/52035622/User+Manual)?
