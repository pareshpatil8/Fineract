# Mifos X Web Application — Development Guide

> **Last Updated**: 2026-08-06
> **Reference**: [Mifos User Manual](https://mifosforge.jira.com/wiki/spaces/docs/pages/52035622/User+Manual)
> **Objective**: Comprehensive guide for ongoing development, design-system migration, and feature implementation.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [Architecture & Technology Stack](#2-architecture--technology-stack)
3. [Module Reference](#3-module-reference)
4. [Functional Domain Map](#4-functional-domain-map)
5. [Design System Migration Plan](#5-design-system-migration-plan)
6. [Module-by-Module Development Reference](#6-module-by-module-development-reference)
7. [Business Workflows & Lifecycle](#7-business-workflows--lifecycle)
8. [API Integration Patterns](#8-api-integration-patterns)
9. [Development Standards & Conventions](#9-development-standards--conventions)
10. [Testing Strategy](#10-testing-strategy)
11. [Migration Checklist per Module](#11-migration-checklist-per-module)

**Appendices**
- [A: Figma Design Resources](#appendix-a-figma-design-resources)
- [B: Key Configuration Files](#appendix-b-key-configuration-files)
- [C: Supported Languages](#appendix-c-supported-languages)
- [D: User Manual Page Map (Confluence Wiki)](#appendix-d-user-manual-page-map-confluence-wiki)
- [E: Loan Types & Methodologies](#appendix-e-loan-types--methodologies)
- [F: Global Configuration Flags](#appendix-f-global-configuration-flags)
- [G: Data Table Custom Fields](#appendix-g-data-table-custom-fields)
- [H: Glossary of Key Terms](#appendix-h-glossary-of-key-terms)

---

## 1. System Overview

Mifos X is an open-source core banking platform (CBS) designed for microfinance institutions (MFIs), credit unions, savings cooperatives, and FinTechs. The web application is the primary user interface for:

- **Back-office operations**: Managing clients, loans, savings, deposits, shares
- **Administrative functions**: Office hierarchy, employee management, system configuration
- **Financial management**: Chart of accounts, journal entries, financial reporting
- **Compliance & Audit**: Maker-checker workflows, audit trails, provisioning

### Core Business Domains

| Domain | Purpose |
|--------|---------|
| **Client Management** | Individual/entity onboarding, KYC, family members, documents |
| **Group Lending** | Groups, centers, GLIM/GSIM accounts, collection sheets |
| **Loan Management** | Loan origination, approval, disbursement, repayment, rescheduling |
| **Savings Management** | Savings accounts, deposits, withdrawals, interest posting |
| **Fixed & Recurring Deposits** | Term deposit accounts with maturity-based interest |
| **Share Accounts** | Share issuance, redemption, dividends |
| **Accounting** | Double-entry GL, journal entries, financial activity mappings |
| **Organization Setup** | Offices, employees, currencies, holidays, payment types |
| **System Administration** | Users, roles, permissions, codes, data tables, jobs, hooks |
| **Reporting** | BIRT reports, Pentaho reports, SMS-based reports |
| **Checker/Maker** | Four-eyes approval workflow for sensitive operations |

---

## 2. Architecture & Technology Stack

### Frontend Stack

| Technology | Version/Details |
|------------|----------------|
| **Framework** | Angular (Module-based + Standalone migration in progress) |
| **UI Library** | PrimeNG (migrating from Angular Material) |
| **CSS Strategy** | CSS variables via `theme.css`, PrimeNG utility classes, Tailwind CSS |
| **Theme** | PrimeNG Aura/Lara presets with custom design tokens |
| **i18n** | `@ngx-translate/core` — 12 locales (CS, EN, ES, DE, FR, IT, KO, LT, LV, NE, PT, SW) |
| **Auth** | Zitadel OIDC integration + Fineract basic auth fallback |
| **State** | Route resolvers + service-layer caching |
| **Routing** | Hash-based (`useHash: true`), lazy-loaded feature modules |
| **Charts** | Dashboard charts (amount collected/disbursed pie, client trends bar) |

### Backend API

- **Fineract Platform REST API** — The web app communicates with Apache Fineract via HTTP
- **Multi-tenancy** — Tenant identifier header-based routing
- **Server Configuration** — Configurable base URLs via `FINERACT_API_URLS` environment variable

### Project Structure

```
src/app/
├── core/                    # Auth, HTTP interceptors, route guards, logging
├── shared/                  # Shared components, pipes, directives, theming
├── login/                   # Login page & auth flow
├── home/                    # Dashboard (charts, recent activity)
├── navigation/              # Office-based navigation tree
├── settings/                # User preferences (language, date format, server)
├── search/                  # Global entity search
│
├── clients/                 # Client management (CRUD, view tabs)
├── groups/                  # Group management
├── centers/                 # Center management
│
├── loans/                   # Loan accounts (origination → closure)
├── savings/                 # Savings accounts
├── deposits/                # Fixed & recurring deposit accounts
├── shares/                  # Share accounts
├── collaterals/             # Collateral management
│
├── account-transfers/       # Fund transfers & standing instructions
├── collections/             # Collection sheets
├── remittances/             # Remittance processing
│
├── products/                # Product configuration (loan, savings, FD, RD, shares)
├── accounting/              # Chart of accounts, journal entries, rules
├── organization/            # Offices, employees, currencies, holidays, tellers
├── system/                  # Codes, data tables, roles, jobs, hooks, audit
├── users/                   # User management
├── reports/                 # Report runner (BIRT, Pentaho, Chart, Table/SMS)
├── tasks/                   # Checker inbox, approval queues
├── templates/               # Document templates
├── notifications/           # Notification center
├── analytics/               # Analytics dashboard
├── configuration-wizard/    # First-time setup wizard
├── profile/                 # User profile
└── zitadel/                 # OIDC callback handling
```

---

## 3. Module Reference

### 3.1 Client Management (`/clients`)

**Purpose**: Full lifecycle management of individual clients and legal entities.

**Sub-components**:
- `client-stepper/` — Multi-step client creation form
  - `client-general-step` — Name, DOB, gender, office, staff assignment
  - `client-address-step` — Address details
  - `client-family-members-step` — Family member records
  - `client-datatable-step` — Custom data fields
  - `client-preview-step` — Review before submission
- `clients-view/` — Client detail view with tabs:
  - `general-tab` — Summary, status, activation info
  - `address-tab` — Address records
  - `family-members-tab` — Family member list
  - `identities-tab` — ID documents (passport, national ID, etc.)
  - `documents-tab` — Uploaded documents
  - `notes-tab` — Free-text notes
  - `charges-tab` — Client-level charges
  - `datatable-tab` — Custom data tables
  - `personal-data-tab` — Extended personal information
- `client-actions/` — Status transitions: Activate, Close, Reject, Withdraw, Reactivate, Transfer, Assign/Unassign Staff

**Key Workflows**:
1. **Onboarding**: Create → (Pending) → Activate → Active
2. **Transfer**: Active client → Transfer to another office/group
3. **Closure**: Active → Close (with reason) or Reject/Withdraw

### 3.2 Group Management (`/groups`)

**Purpose**: Manage lending groups (Joint Liability Groups - JLGs).

**Sub-components**:
- `create-group/` — Create with office, staff, members
- `groups-view/` — View with tabs:
  - `general-tab` — Group summary
  - `committee-tab` — Group committee members & roles
  - `notes-tab` — Notes
  - `datatable-tabs` — Custom data
- `group-actions/` — Activate, Close, Assign Staff, Transfer Clients, Manage Members

**Key Concepts**:
- Groups aggregate clients for joint liability lending
- Each group belongs to an office and optionally a center
- Committee roles (chairperson, secretary, treasurer) can be assigned

### 3.3 Center Management (`/centers`)

**Purpose**: Manage centers — collections of groups for field operations.

**Sub-components**:
- `create-center/`, `edit-center/`
- `centers-view/` — General, notes, datatable tabs
- `center-actions/` — Activate, Close, Assign Staff

**Key Concepts**:
- Centers represent physical meeting points
- Centers → Groups → Clients (hierarchical)
- Collection sheets are generated per center

### 3.4 Loan Management (`/loans`)

**Purpose**: Complete loan lifecycle from origination to repayment/closure.

**Sub-components**:
- `loans-account-stepper/` — Multi-step loan creation:
  - `loans-account-details-step` — Product selection, client, amounts
  - `loans-account-terms-step` — Interest rates, tenure, repayment frequency
  - `loans-account-charges-step` — Fee/charge selection
  - `loans-account-schedule-step` — Repayment schedule preview
  - `loans-account-datatable-step` — Custom fields
  - `loans-account-preview-step` — Final review
  - `loans-active-client-members` — GLIM member selection
- `loans-view/` — Loan detail view with extensive tabs:
  - `general-tab` — Loan summary
  - `account-details` — Full account information
  - `repayment-schedule-tab` — Installment schedule
  - `transactions-tab` — Transaction history
  - `charges-tab` — Fees & penalties
  - `loan-collateral-tab` — Collateral pledged
  - `loan-documents-tab` — Supporting documents
  - `loan-delinquency-tags-tab` — Delinquency classification
  - `loan-tranche-details` — Multi-tranche disbursement
  - `standing-instructions-tab` — Auto-debit setup
  - `notes-tab` — Free-text notes
  - `original-schedule-tab` — Original vs current schedule
  - `reschedule-loan-tab` — Reschedule requests
  - `overdue-charges-tab` — Penalty charges
  - `floating-interest-rates` — Variable rate details
  - `loan-term-variations-tab` — Mid-term changes
  - `loan-buy-down-fees-tab` — Buy-down fee tracking
  - `loan-deferred-income-tab` — Deferred income details
  - `loan-originators-tab` — Loan originator tracking
  - `external-asset-owner-tab` — External asset ownership
  - `loan-account-dashboard` — Visual loan analytics
- `loan-account-actions/` — Lifecycle operations:
  - Approve, Reject, Withdraw, Undo Approval
  - Disburse, Undo Disbursal
  - Repayment, Prepay, Waive Interest
  - Write Off, Close, Reschedule
  - Foreclosure, Recovery Payment
- `glim-account/` — Group Loan Individual Monitoring (GLIM)
- `custom-dialog/` — Guarantor management, collateral, delinquency actions

**Key Workflows**:
1. **Origination**: Create → Submit → Approve → Disburse
2. **Repayment**: Make Repayment → (repeat) → Close
3. **Delinquency**: Missed Payment → Delinquency Tag → Collection Action
4. **Restructuring**: Reschedule Request → Approve Reschedule
5. **Write-off**: Write Off → Recovery Payment (optional)

### 3.5 Savings Management (`/savings`)

**Purpose**: Manage savings accounts — deposits, withdrawals, interest.

**Sub-components**:
- `savings-account-stepper/` — Multi-step creation:
  - `savings-account-details-step` — Product, client, field officer
  - `savings-account-terms-step` — Interest rate, compounding, posting
  - `savings-account-charges-step` — Fees
  - `savings-account-preview-step` — Review
  - `savings-active-client-members` — GSIM member selection
- `savings-account-view/` — View with tabs:
  - `general-tab` — Account summary
  - `transactions-tab` — Transaction list
  - `charges-tab` — Charges applied
  - `standing-instructions-tab` — Auto-transfer rules
  - `savings-documents-tab` — Documents
  - `notes-tab` — Notes
  - `datatable-tabs` — Custom data
- `saving-account-actions/` — Operations:
  - Activate, Approve, Reject, Withdraw by Client
  - Deposit, Withdrawal
  - Post Interest, Close Account
  - Assign/Unassign Staff, Manage (hold/release)
  - Undo Approval, Apply Annual Fees
- `gsim-account/` — Group Savings Individual Monitoring (GSIM)

### 3.6 Deposit Accounts (`/deposits`)

**Purpose**: Fixed deposit and recurring deposit account management.

**Sub-modules**:
- `fixed-deposits/` — Fixed deposit accounts:
  - Create, edit, view
  - Account actions (activate, approve, premature close, calculate interest, etc.)
- `recurring-deposits/` — Recurring deposit accounts:
  - Create, edit, view
  - Account actions (activate, approve, deposit, premature close, etc.)

### 3.7 Share Accounts (`/shares`)

**Purpose**: Manage share capital accounts.

**Sub-components**:
- `shares-account-stepper/` — Create with details, terms, charges
- `shares-account-view/` — General, transactions, charges, dividends tabs
- `shares-account-actions/` — Apply Shares, Approve, Activate, Redeem, Reject, Close

### 3.8 Account Transfers (`/account-transfers`)

**Purpose**: Fund transfers between accounts.

**Sub-components**:
- `make-account-transfers/` — One-time transfers
- `make-account-interbank-transfers/` — Inter-bank transfers
- `create-standing-instructions/` — Recurring auto-transfers
- `list-standing-instructions/` — View standing orders
- `list-transactions/` — Transfer transaction history
- `view-account-transfer/` — Transfer details

### 3.9 Collections (`/collections`)

**Purpose**: Field collection management.

**Sub-components**:
- `collection-sheet/` — Center/group-based bulk collection entry
- `individual-collection-sheet/` — Individual client collections

### 3.10 Remittances (`/remittances`)

**Purpose**: Cross-border/domestic remittance processing.

**Sub-components** (Multi-step wizard):
1. `search-remittance-step` — Find existing remittance
2. `search-beneficiary-step` — Find/select beneficiary
3. `beneficiary-details-step` — Beneficiary information
4. `transactional-profile-step` — Transaction profile
5. `remittance-details-step` — Amount, currency, channel
6. `confirm-payment-step` — Review & confirm
7. `payment-receipt-step` — Generate receipt

### 3.11 Products (`/products`)

**Purpose**: Configure financial product templates used for account creation.

**Sub-modules**:
- `loan-products/` — Loan product configuration (terms, interest, fees, accounting)
- `saving-products/` — Savings product configuration
- `share-products/` — Share product configuration (dividends)
- `fixed-deposit-products/` — FD product configuration
- `recurring-deposit-products/` — RD product configuration
- `charges/` — Fee & charge definitions
- `floating-rates/` — Variable interest rate tables
- `collaterals/` — Collateral type management
- `products-mix/` — Restrict concurrent product usage
- `manage-delinquency-buckets/` — Delinquency classification (ranges & buckets)
- `manage-tax-components/` — Tax component definitions
- `manage-tax-groups/` — Tax group aggregations
- `manage-tax-configurations/` — Tax configuration

### 3.12 Accounting (`/accounting`)

**Purpose**: Double-entry general ledger and financial operations.

**Sub-modules**:
- `chart-of-accounts/` — GL account tree (Assets, Liabilities, Equity, Income, Expense)
- `create-journal-entry/` — Manual journal entry posting
- `search-journal-entry/` — Search & filter journal entries
- `accounting-rules/` — Auto-posting rules configuration
- `closing-entries/` — Period-end closing entries
- `financial-activity-mappings/` — Map GL accounts to system activities
- `frequent-postings/` — Saved posting templates
- `periodic-accruals/` — Run periodic accrual entries
- `provisioning-entries/` — Loan loss provisioning
- `migrate-opening-balances/` — Opening balance migration
- `revert-transaction/` — Reverse posted entries

### 3.13 Organization (`/organization`)

**Purpose**: Organizational setup and operational configuration.

**Sub-modules**:
- `offices/` — Office hierarchy (head office → branches)
- `employees/` — Staff/employee records
- `currencies/` — Active currency configuration
- `holidays/` — Holiday calendar management
- `working-days/` — Working day configuration
- `payment-types/` — Payment method definitions
- `manage-funds/` — Fund source management
- `fund-mapping/` — Fund-to-product mapping
- `password-preferences/` — Password policy configuration
- `tellers/` — Teller/cashier management (tellers → cashiers → cash allocation)
- `sms-campaigns/` — SMS notification campaigns
- `loan-provisioning-criteria/` — Provisioning criteria rules
- `loan-originators/` — Loan originator entities
- `adhoc-query/` — Ad-hoc data queries
- `entity-data-table-checks/` — Data validation rules
- `bulk-import/` — Bulk data import (Excel templates)
- `bulk-loan-reassignment/` — Bulk loan officer reassignment
- `standing-instructions-history/` — Standing instruction audit
- `investors/` — External investor management

### 3.14 System Administration (`/system`)

**Purpose**: Platform configuration and administration.

**Sub-modules**:
- `roles-and-permissions/` — Role-based access control (RBAC)
- `codes/` — System code values (dropdowns, enumerations)
- `manage-data-tables/` — Custom data table definitions
- `manage-hooks/` — Webhook/event hook configuration
- `manage-jobs/` — Scheduler job management:
  - `scheduler-jobs/` — Background job scheduling
  - `workflow-jobs/` — Workflow job definitions
  - `cob-workflow/` — Close-of-Business workflow
- `manage-reports/` — Report definitions
- `manage-surveys/` — Survey/questionnaire builder
- `manage-external-events/` — External event configuration
- `audit-trails/` — System audit log viewer
- `configurations/` — Global system configuration:
  - `global-configurations-tab` — Feature flags & settings
  - `business-date-tab` — Business date management
- `configure-maker-checker-tasks/` — Maker-checker rule setup
- `entity-to-entity-mapping/` — Entity relationship mappings
- `external-services/` — External service integrations (S3, Email, SMS, Notification)
- `account-number-preferences/` — Account number format configuration
- `about-us/` — System version information
- `system-information/` — Runtime information

### 3.15 Users (`/users`)

**Purpose**: System user management.

- `create-user/` — New user creation (username, roles, office, staff link)
- `edit-user/` — Update user details
- `view-user/` — User profile view

### 3.16 Reports (`/reports`)

**Purpose**: Report generation and viewing.

**Report Types**:
- `birt/` — BIRT-based reports
- `pentaho/` — Pentaho reports
- `chart/` — Chart-based visual reports
- `table-and-sms/` — Tabular & SMS reports

### 3.17 Tasks / Checker Inbox (`/tasks`)

**Purpose**: Four-eyes (maker-checker) approval workflow.

**Sub-components**:
- `checker-inbox/` — Pending approval items
- `client-approval/` — Client-specific approvals
- `loan-approval/` — Loan approval queue
- `loan-disbursal/` — Loan disbursal queue
- `reschedule-loan/` — Loan reschedule approval

### 3.18 Supporting Modules

| Module | Purpose |
|--------|---------|
| `home/` | Dashboard with charts (amount collected/disbursed, client trends) |
| `navigation/` | Office-based entity navigation tree |
| `search/` | Global entity search |
| `settings/` | User preferences (language, date format, server selection) |
| `notifications/` | In-app notification center |
| `analytics/` | Analytics dashboard |
| `templates/` | Document template management |
| `configuration-wizard/` | First-time guided setup |
| `profile/` | User profile management |
| `login/` | Authentication (login page, background video) |
| `zitadel/` | OIDC callback handler |

---

## 4. Functional Domain Map

```
┌─────────────────────────────────────────────────────────────┐
│                        MIFOS X PLATFORM                      │
├──────────────┬──────────────┬──────────────┬────────────────┤
│   ADMIN      │  OPERATIONS  │  FINANCIAL   │  REPORTING     │
├──────────────┼──────────────┼──────────────┼────────────────┤
│ System       │ Clients      │ Accounting   │ Run Reports    │
│ - Roles      │ Groups       │ - Chart of   │ - BIRT         │
│ - Codes      │ Centers      │   Accounts   │ - Pentaho      │
│ - Data Tables│              │ - Journal    │ - Charts       │
│ - Jobs       │ Loans        │   Entries    │ - Table/SMS    │
│ - Hooks      │ - Originate  │ - Rules      │                │
│ - Surveys    │ - Approve    │ - Closings   │ Analytics      │
│ - Audit      │ - Disburse   │ - Accruals   │ Dashboard      │
│              │ - Repay      │ - Provision  │                │
│ Organization │ - Reschedule │              │                │
│ - Offices    │              │ Products     │ Checker Inbox  │
│ - Staff      │ Savings      │ - Loan Prods │ - Approvals    │
│ - Currencies │ - Deposit    │ - Saving Prods│- Disbursals   │
│ - Holidays   │ - Withdraw   │ - FD/RD Prods│                │
│ - Tellers    │ - Interest   │ - Share Prods│                │
│ - Payment    │              │ - Charges    │                │
│   Types      │ Deposits     │ - Tax        │                │
│ - Funds      │ - Fixed      │ - Delinquency│                │
│ - SMS        │ - Recurring  │              │                │
│              │              │              │                │
│ Users        │ Shares       │ Transfers    │                │
│ - Create     │ Collections  │ Remittances  │                │
│ - Roles      │              │              │                │
└──────────────┴──────────────┴──────────────┴────────────────┘
```

---

## 5. Design System Migration Plan

### Current State → Target State

| Aspect | Current (Legacy) | Target (My ORG) |
|--------|-----------------|------------------|
| UI Components | Angular Material (`mat-*`) | PrimeNG (`p-*`) |
| Theming | Material theme | PrimeNG Aura/Lara + custom tokens |
| CSS | Mixed inline + Material classes | CSS variables in `theme.css` + Tailwind |
| Icons | Material Icons | PrimeIcons + custom icons |
| Forms | `mat-form-field`, `matInput` | `p-inputtext`, `p-dropdown`, `p-calendar` |
| Tables | `mat-table` | `p-table` with sort, filter, paginator |
| Dialogs | `MatDialog` | PrimeNG `p-dialog` or `p-dynamicDialog` |
| Buttons | `mat-button` | `p-button` |
| Navigation | Material sidenav | PrimeNG `p-sidebar` / `p-menubar` |

### Component Mapping Reference

| Angular Material | PrimeNG Equivalent | Notes |
|-----------------|-------------------|-------|
| `mat-table` | `p-table` | Use lazy loading for large datasets |
| `mat-paginator` | Built-in `p-table` pagination | |
| `mat-sort-header` | Built-in `p-table` sorting | |
| `mat-form-field` | PrimeNG form layout | |
| `matInput` | `pInputText` | |
| `mat-select` | `p-dropdown` / `p-multiSelect` | |
| `mat-datepicker` | `p-calendar` | |
| `mat-checkbox` | `p-checkbox` | |
| `mat-radio-button` | `p-radioButton` | |
| `mat-slide-toggle` | `p-inputSwitch` | |
| `mat-dialog` | `p-dialog` / `DynamicDialog` | |
| `mat-snack-bar` | `p-toast` | |
| `mat-stepper` | `p-steps` + custom content | |
| `mat-tab-group` | `p-tabView` | |
| `mat-expansion-panel` | `p-accordion` | |
| `mat-autocomplete` | `p-autoComplete` | |
| `mat-chip` | `p-chip` / `p-chips` | |
| `mat-tree` | `p-tree` / `p-treeTable` | For chart of accounts, office hierarchy |
| `mat-menu` | `p-menu` / `p-tieredMenu` | |
| `mat-toolbar` | `p-toolbar` | |
| `mat-card` | `p-card` | |
| `mat-tooltip` | `pTooltip` | |
| `mat-progress-bar` | `p-progressBar` | |
| `mat-progress-spinner` | `p-progressSpinner` | |
| `mat-icon` | PrimeIcons (`pi pi-*`) | |

### Migration Priority (by business impact)

| Priority | Module | Reason |
|----------|--------|--------|
| P0 | Login, Home/Dashboard | First impression, daily landing page |
| P1 | Clients, Loans | Core business operations (highest traffic) |
| P1 | Savings, Deposits | Core banking operations |
| P2 | Groups, Centers | Field operations |
| P2 | Accounting | Finance team daily use |
| P3 | Products | Setup-time configuration (lower frequency) |
| P3 | Organization | Admin configuration |
| P4 | System, Users, Reports | Administrative (infrequent) |
| P4 | Tasks/Checker Inbox | Approval workflow |
| P5 | Remittances, Shares, Analytics | Specialized features |

---

## 6. Module-by-Module Development Reference

### 6.1 Per-Module CRUD Pattern

Every entity module follows a consistent pattern:

```
module/
├── module.ts                    # NgModule definition
├── module-routing.module.ts     # Route definitions with resolvers
├── services/                    # HTTP service layer
├── models/                      # TypeScript interfaces/models
├── common-resolvers/            # Route data resolvers
├── create-{entity}/             # Create form component
├── edit-{entity}/               # Edit form component
├── view-{entity}/               # View detail component
│   ├── general-tab/             # Summary tab
│   ├── *-tab/                   # Feature-specific tabs
│   └── {entity}-actions/        # Status transition actions
└── {entity}-stepper/            # Multi-step form (for complex entities)
    ├── {entity}-details-step/
    ├── {entity}-terms-step/
    ├── {entity}-charges-step/
    └── {entity}-preview-step/
```

### 6.2 Stepper Components (High Complexity)

These modules use multi-step wizards and need careful migration:

| Module | Stepper | Steps |
|--------|---------|-------|
| Clients | `client-stepper` | General → Address → Family → Datatable → Preview |
| Loans | `loans-account-stepper` | Details → Terms → Charges → Schedule → Datatable → Preview |
| Savings | `savings-account-stepper` | Details → Terms → Charges → Preview |
| Fixed Deposits | `fixed-deposit-account-stepper` | Details → Terms → Charges → Preview |
| Recurring Deposits | `recurring-deposits-account-stepper` | Details → Terms → Charges → Preview |
| Shares | `shares-account-stepper` | Details → Terms → Charges → Preview |
| Remittances | `remittance-stepper` | Search → Beneficiary → Details → Profile → Payment → Receipt |
| Loan Products | `loan-product-stepper` | Multi-step product configuration |
| Saving Products | `saving-product-stepper` | Multi-step product configuration |
| Share Products | `share-product-stepper` | Multi-step product configuration |
| FD Products | `fixed-deposit-product-stepper` | Multi-step product configuration |
| RD Products | `recurring-deposit-product-stepper` | Multi-step product configuration |
| SMS Campaigns | `sms-campaign-stepper` | Campaign configuration wizard |

### 6.3 Tab-Heavy Views (Complex UI)

These view components have many tabs and require systematic migration:

| Entity View | Tab Count | Key Tabs |
|------------|-----------|----------|
| `loans-view` | 18+ | General, Schedule, Transactions, Charges, Collateral, Documents, Delinquency, Tranche, Standing Instructions, Notes, Reschedule, Overdue, Floating Rates, Term Variations, Buy-Down, Deferred Income, Originators, External Asset Owner, Dashboard |
| `clients-view` | 9 | General, Address, Family, Identities, Documents, Notes, Charges, Datatable, Personal Data |
| `savings-account-view` | 7 | General, Transactions, Charges, Standing Instructions, Documents, Notes, Datatable |
| `groups-view` | 4+ | General, Committee, Notes, Datatable |
| `shares-account-view` | 4 | General, Transactions, Charges, Dividends |

---

## 7. Business Workflows & Lifecycle

### 7.1 Client Lifecycle

```
[Create Client] → Pending → [Activate] → Active
                                           ├── [Close] → Closed
                                           ├── [Transfer] → Active (new office)
                                           ├── [Reject] → Rejected
                                           └── [Withdraw] → Withdrawn
                                                └── [Reactivate] → Active
```

### 7.2 Loan Lifecycle

```
[Create Loan] → Submitted & Pending Approval
                    ├── [Approve] → Approved
                    │       ├── [Disburse] → Active
                    │       │       ├── [Make Repayment] → (repeat)
                    │       │       ├── [Prepay] → Closed - Obligations Met
                    │       │       ├── [Write Off] → Closed - Written Off
                    │       │       │       └── [Recovery Payment] → Recovery
                    │       │       ├── [Reschedule] → Rescheduled
                    │       │       ├── [Foreclosure] → Closed - Foreclosed
                    │       │       └── [Waive Interest] → Active (reduced)
                    │       └── [Undo Approval] → Submitted
                    ├── [Reject] → Rejected
                    └── [Withdraw] → Withdrawn
```

### 7.3 Savings Lifecycle

```
[Create Account] → Submitted & Pending Approval
                      ├── [Approve] → Approved
                      │       ├── [Activate] → Active
                      │       │       ├── [Deposit] / [Withdraw]
                      │       │       ├── [Post Interest]
                      │       │       ├── [Hold Amount] / [Release]
                      │       │       └── [Close] → Closed
                      │       └── [Undo Approval] → Submitted
                      ├── [Reject] → Rejected
                      └── [Withdraw by Client] → Withdrawn
```

### 7.4 Maker-Checker Workflow

```
[Maker creates action] → Pending Checker Approval
                              ├── [Checker Approves] → Action Executed
                              └── [Checker Rejects] → Action Cancelled
```

Maker-checker applies to: Client operations, Loan approvals/disbursals, Loan rescheduling, and other configurable operations.

---

## 8. API Integration Patterns

### 8.1 Service Layer Pattern

Each module has a service that wraps Fineract REST API calls:

```typescript
// Pattern: src/app/{module}/services/{module}.service.ts
@Injectable({ providedIn: 'root' })
export class LoansService {
  constructor(private http: HttpClient) {}

  getLoanAccount(loanId: string): Observable<any> {
    return this.http.get(`/loans/${loanId}`);
  }

  createLoan(payload: any): Observable<any> {
    return this.http.post('/loans', payload);
  }

  approveLoan(loanId: string, data: any): Observable<any> {
    return this.http.post(`/loans/${loanId}?command=approve`, data);
  }
}
```

### 8.2 Resolver Pattern

Route data is pre-loaded via resolvers:

```typescript
// Pattern: src/app/{module}/common-resolvers/{entity}.resolver.ts
@Injectable()
export class LoanAccountResolver implements Resolve<any> {
  constructor(private loansService: LoansService) {}

  resolve(route: ActivatedRouteSnapshot): Observable<any> {
    const loanId = route.paramMap.get('loanId');
    return this.loansService.getLoanAccount(loanId);
  }
}
```

### 8.3 Key Fineract API Endpoints

| Domain | Endpoint Pattern | Methods |
|--------|-----------------|---------|
| Clients | `/clients`, `/clients/{id}` | GET, POST, PUT, DELETE |
| Loans | `/loans`, `/loans/{id}?command=` | GET, POST, PUT |
| Savings | `/savingsaccounts`, `/savingsaccounts/{id}?command=` | GET, POST, PUT |
| Fixed Deposits | `/fixeddepositaccounts` | GET, POST, PUT |
| Recurring Deposits | `/recurringdepositaccounts` | GET, POST, PUT |
| Shares | `/shareaccounts` | GET, POST, PUT |
| Groups | `/groups`, `/groups/{id}` | GET, POST, PUT |
| Centers | `/centers`, `/centers/{id}` | GET, POST, PUT |
| Offices | `/offices` | GET, POST, PUT |
| Staff | `/staff` | GET, POST, PUT |
| Users | `/users` | GET, POST, PUT |
| GL Accounts | `/glaccounts` | GET, POST, PUT |
| Journal Entries | `/journalentries` | GET, POST |
| Products (Loan) | `/loanproducts` | GET, POST, PUT |
| Products (Savings) | `/savingsproducts` | GET, POST, PUT |
| Charges | `/charges` | GET, POST, PUT |
| Codes | `/codes`, `/codes/{id}/codevalues` | GET, POST, PUT |
| Data Tables | `/datatables` | GET, POST, PUT, DELETE |
| Jobs | `/jobs` | GET, POST, PUT |
| Reports | `/runreports/{reportName}` | GET |
| Audit | `/audits` | GET |

---

## 9. Development Standards & Conventions

### 9.1 Coding Standards

- **No inline styles** — Use PrimeNG utility classes, Tailwind CSS, or custom theme CSS variables
- **All colors/typography via CSS variables** defined in `assets/styles/theme.css`
- **WCAG 2.1 accessibility compliance** — Use proper ARIA attributes, keyboard navigation, contrast ratios
- **Preserve existing business logic** — Only update the presentation layer during migration
- **i18n**: All user-facing strings must use `translate` pipe or `TranslateService`

### 9.2 File Naming Conventions

```
{feature-name}.component.ts        # Component
{feature-name}.component.html      # Template
{feature-name}.component.scss      # Styles
{feature-name}.module.ts           # Module
{feature-name}-routing.module.ts   # Routing
{feature-name}.service.ts          # Service
{feature-name}.resolver.ts         # Resolver
{feature-name}.model.ts            # Interface/Model
```

### 9.3 Design Token Usage

```css
/* Use CSS variables from theme.css */
.my-component {
  color: var(--text-color);
  background: var(--surface-ground);
  border: 1px solid var(--surface-border);
  border-radius: var(--border-radius);
  font-family: var(--font-family);
}
```

### 9.4 PrimeNG Component Usage

```html
<!-- Preferred PrimeNG patterns -->
<p-table [value]="data" [paginator]="true" [rows]="10" [responsive]="true">
  <ng-template pTemplate="header">...</ng-template>
  <ng-template pTemplate="body" let-item>...</ng-template>
</p-table>

<p-button label="Submit" icon="pi pi-check" (onClick)="onSubmit()"></p-button>

<p-dropdown [options]="options" [(ngModel)]="selected" placeholder="Select..."></p-dropdown>
```

---

## 10. Testing Strategy

### 10.1 Verification Checklist

For each migrated component:

- [ ] Visual parity with Figma design specifications
- [ ] All component states work (default, hover, active, focused, disabled, error)
- [ ] Responsive layout at all breakpoints
- [ ] Keyboard navigation and screen reader compatibility
- [ ] RTL language support maintained
- [ ] Dark/light theme toggle works correctly
- [ ] All existing business logic preserved
- [ ] Form validations function identically
- [ ] API calls remain unchanged
- [ ] i18n translations display correctly

### 10.2 Playwright Verification

Use Playwright MCP for automated visual regression:

```typescript
// Verify CSS properties match Figma tokens
await expect(page.locator('.header')).toHaveCSS('background-color', 'var(--primary-color)');

// Verify responsive behavior
await page.setViewportSize({ width: 768, height: 1024 });
await expect(page.locator('.sidebar')).not.toBeVisible();
```

---

## 11. Migration Checklist per Module

Use this checklist when migrating each module:

### Pre-Migration
- [ ] Sync Figma design tokens via Figma MCP (`key: VytAffQsuL0NTdF5m7dyNV`)
- [ ] Sync component specs via Figma MCP (`key: Mpn86F4pH7o86s4dGhCbnV`)
- [ ] Review current module's component tree and templates
- [ ] Identify all Angular Material components to replace
- [ ] Document existing behavior (forms, validations, actions)

### Implementation
- [ ] Replace Angular Material imports with PrimeNG equivalents
- [ ] Update component templates (HTML) with PrimeNG markup
- [ ] Replace Material CSS classes with PrimeNG utilities / Tailwind / CSS variables
- [ ] Update component TypeScript for PrimeNG API differences
- [ ] Migrate dialog/modal components to PrimeNG Dialog
- [ ] Migrate table components to PrimeNG Table
- [ ] Migrate form components to PrimeNG form elements
- [ ] Migrate stepper components to PrimeNG Steps (if applicable)
- [ ] Update tab components to PrimeNG TabView
- [ ] Ensure theme tokens are applied consistently

### Post-Migration
- [ ] Run Playwright visual verification against Figma
- [ ] Test all CRUD operations end-to-end
- [ ] Test lifecycle state transitions
- [ ] Verify maker-checker workflow (if applicable)
- [ ] Test keyboard navigation and accessibility
- [ ] Test dark mode and light mode
- [ ] Test all supported languages
- [ ] Verify no regression in other modules
- [ ] Remove unused Angular Material imports

---

## Appendix A: Figma Design Resources

| Resource | Figma Key | Purpose |
|----------|-----------|---------|
| Design System | `Mpn86F4pH7o86s4dGhCbnV` | Component specs, controls, design elements |
| Layout Reference | `lxDuaGiMpg91pT89UE8u9t` | Page layouts, screen structure |
| Theme Tokens | `VytAffQsuL0NTdF5m7dyNV` | Colors, spacing, typography tokens |

## Appendix B: Key Configuration Files

| File | Purpose |
|------|---------|
| `src/environments/environment.ts` | API URLs, tenant config, session timeout |
| `src/assets/styles/theme.css` | CSS variables (design tokens) |
| `src/app/primeng-theme-preset.ts` | PrimeNG theme preset configuration |
| `src/app/app.module.ts` | Root module with all feature module imports |
| `src/app/keyboards-shortcut-config.ts` | Keyboard shortcut definitions |
| `CLAUDE.md` | AI development assistant instructions |

## Appendix C: Supported Languages

| Code | Language |
|------|----------|
| `en` | English |
| `cs` | Czech |
| `de` | German |
| `es` | Spanish |
| `fr` | French |
| `it` | Italian |
| `ko` | Korean |
| `lt` | Lithuanian |
| `lv` | Latvian |
| `ne` | Nepali |
| `pt` | Portuguese |
| `sw` | Swahili |

---

## Appendix D: User Manual Page Map (Confluence Wiki)

> Source: [Mifos X User Manual](https://mifosforge.jira.com/wiki/spaces/docs/pages/52035622/User+Manual)

### Top-Level Hierarchy

| Section | Page ID | Purpose |
|---------|---------|---------|
| How to Use This Manual | `80609360` | Manual usage instructions |
| For All Users | `80609374` | Universal features (search, navigation, reports) |
| For Administrators | `107020295` | Platform setup & configuration |
| For Operational Users | `107020300` | Day-to-day account & transaction management |
| Others - Mifos Dropdown | `112296020` | Settings, profile, help, signout |
| Data Import Tool | `107479051` | Bulk data import |
| Glossary of Terms | `85622977` | Microfinance terminology |
| Index | `112295966` | Alphabetical index |
| Reporting Documentation | `86671364` | Detailed reporting guide |
| Mobile Money Tool | `153387042` | Mobile money integration |
| Online Banking App 2.0 | `494206998` | Self-service online banking |

### For All Users — Subpages

- Sign In Page — Default Super User: `mifos` / `password`
- Welcome Page — Landing page with top navigation dropdowns
- Dashboard Page — System overview dashboard
- List Page / Menu Page / Form Page — Generic UI patterns
- Clients-Groups-Centers Navigation — Client hierarchy navigation
- Navigation Tool / Global Search
- Loan Product and Accounting with Mifos — Cross-cutting guide
- Standard Reports / Custom Reports / XBRL Reporting

### For Administrators — Subpages

**Initial System Setup (15-step workflow):**

| Step | Task | Key Details |
|------|------|-------------|
| 1 | Login | Default Super User credentials |
| 2 | Set up Offices | Head Office first, then branches (parent-child hierarchy) |
| 3 | Configure Currency | Admin > Organization > Currency Configuration |
| 4 | Define Holidays | Per-office or org-wide; "Pending for activation" status |
| 5 | Create Employees | Office assignment, loan officer designation, mobile for SMS |
| 6 | Define Working Days | Check/uncheck days as working/non-working |
| 7 | Create Data Tables | Custom fields (String, Number, Decimal, Date, Text, Dropdown) |
| 8 | Define System Codes | Code values (e.g., Customer Identifier types) |
| 9 | Define Roles & Permissions | Granular per-transaction permission control |
| 10 | Create Users | Office + role assignment; auto-generated or manual passwords |
| 11 | Configure Maker-Checker | Two-phase approval (disabled by default) |
| 12 | Global Configuration | System toggles (maker-checker, holiday transactions, etc.) |
| 13 | Accounting Setup | Chart of Accounts, Financial Activity mappings, opening balances |
| 14 | Define Charges | Fees and penalties for products |
| 15 | Define Products | Loan, Savings, FD, RD product templates |

**Admin Menu Structure:**
- Users — Create/edit/delete profiles, assign offices & roles, password management
- Organization (17 subpages) — Offices, Holidays, Employees, Currency, Funds, Bulk Loan Reassignment, Standing Instructions History, Teller/Cashier Management, Fund Mapping, Working Days, Password Preferences, Payment Types
- System (10+ subpages) — Data Tables, Audit Trails, Codes, Reports, Roles & Permissions, Scheduler Jobs, Maker-Checker, Global Config, Hooks, Account Number Preferences, Entity Mapping, Two-Factor Config, Surveys, External Services
- Products — Loan/Savings/Share/FD/RD Products, Charges, Product Mix
- Templates — Document template management

**Client-Group-Center Hierarchy:**
- Centers — Top organizational unit; determines meeting schedule; managed by single Loan Officer
- Groups — Multiple clients acting as a unit; can have group savings/loan accounts
- Individual Clients — Can act independently or as part of a group

**Accounting Setup (4-step process):**
1. Create Chart of Accounts (GL Setup)
2. Map accounts to Financial Activities (opening balance contra account)
3. Migrate opening balances (office-wise)
4. Map products with respective GL accounts (Loan, Savings, FD, RD)

### For Operational Users — Subpages

**Accounting Operations:**
- Add Journal Entries, Search Transactions, Frequent Postings
- Advanced Accounting Rules, Closing Entries, Accruals

**Loan Account Operations (30+ subpages):**
- How to Create a Loan Account Application
- Loan Account Fields
- How to Approve / Undo Approval
- How to Modify Application
- How to Reject / Withdraw / Delete
- How to Assign Loan Officer
- How to Add Charge / Collateral / Guarantor
- How to Disburse / Disburse to Savings / Undo Disbursal
- How to Make Repayments (Client / Group / JLG)
- How to Prepay / Waive Interest / Write-Off / Close
- Collection Sheet for Payments
- Reschedule Loan / Floating Rates / Variable Installments
- Interest Recalculation / Tranche Loan Process
- Term Vary Based on Loan Cycle
- How to Place Guarantee Funds On-Hold
- Group Loan Account / Bulk JLG Processing
- Loan Transactions Report / Track Performance History

**Savings / Deposits / Shares:**
- Savings Account lifecycle management
- Overdraft Account management
- Fixed & Recurring Deposit operations
- Share/Equity Account management
- Cash Transaction Processing

**Checker Inbox & Tasks:**
- Maker-checker workflow operational interface
- Approval queues for clients, loans, disbursals

**Side Bar Features:**
- Collection Sheet / Individual Collection Sheet
- Keyboard Shortcuts / Navigation / Help

---

## Appendix E: Loan Types & Methodologies

The Mifos platform supports multiple lending methodologies, each requiring distinct UI workflows:

### Individual Loans
- Single client, single loan
- Standard origination → approval → disbursement → repayment flow
- Most common loan type

### Group Loans
- Shared by all group members
- Useful for bank linkage / Self-Help Group (SHG) programs
- Single loan account, group-level repayment

### JLG (Joint Liability Group) Loans
- Individual client within a group
- Group guarantees the loan (Grameen methodology)
- Individual loan accounts, group meeting-based collection

### Bulk JLG Loans
- Apply JLG loan to multiple clients simultaneously
- Bulk processing for efficiency

### GLIM (Group Loan Individual Monitoring)
- Group loan with individual member tracking
- Each member's contribution tracked separately
- Implemented in `loans/glim-account/`

### Tranche Loans
- Multi-disbursement loans (disbursed in tranches)
- Tracked in `loans-view/loan-tranche-details`

### Repayment Methods
1. **Cash or negotiable payment** — Direct payment at office/teller
2. **One-time transfer from Savings** — Sweep from savings account
3. **Standing instructions** — Scheduled automatic transfers
4. **Collection sheet** — Bulk processing for groups/JLG at meetings

---

## Appendix F: Global Configuration Flags

Key system-wide configuration toggles that affect UI behavior:

| Flag | Effect |
|------|--------|
| `maker-checker` | Enables two-phase approval workflow |
| `reschedule-future-repayments` | Allows rescheduling future installments |
| `allow-transactions-on-non-working-days` | Permits transactions outside working days |
| `reschedule-repayments-on-holidays` | Auto-reschedules installments falling on holidays |
| `allow-transactions-on-holiday` | Permits transactions on holidays |

These flags should be considered when implementing date pickers, transaction forms, and approval workflows.

---

## Appendix G: Data Table Custom Fields

Data tables provide extensible custom fields for entities. Supported data types:

| Type | Usage |
|------|-------|
| String | Short text fields |
| Number | Integer values |
| Decimal | Currency/percentage values |
| Date | Date picker fields |
| Text | Long text / textarea |
| Dropdown | Selection from code values |

Data tables can be attached to: Clients, Loans, Savings, Groups, Centers, Offices.

The UI must dynamically render these fields based on the data table definition — this is handled by the `datatable-tab` components in each entity view.

---

## Appendix H: Glossary of Key Terms

| Term | Definition |
|------|-----------|
| **MFI** | Microfinance Institution |
| **CBS** | Core Banking System |
| **GL** | General Ledger |
| **JLG** | Joint Liability Group — group-based lending methodology |
| **SHG** | Self-Help Group — community savings/lending group |
| **GLIM** | Group Loan Individual Monitoring |
| **GSIM** | Group Savings Individual Monitoring |
| **COB** | Close of Business — end-of-day batch processing |
| **FD** | Fixed Deposit |
| **RD** | Recurring Deposit |
| **APR** | Annual Percentage Rate |
| **XBRL** | Extensible Business Reporting Language |
| **MIX** | Microfinance Information Exchange |
| **Maker-Checker** | Two-phase approval (maker creates, checker approves) |
| **Provisioning** | Loan loss provisioning for potential defaults |
| **Accrual** | Recognition of income/expense before cash flow |
| **Standing Instruction** | Scheduled automatic fund transfer |
| **Collection Sheet** | Bulk payment collection form for field operations |
| **Teller** | Cash management point (teller → cashier allocation) |
| **Tranche** | Partial disbursement of a loan |
| **Floating Rate** | Variable interest rate table |
| **Delinquency Bucket** | Classification tier for overdue loans |
| **Fund** | External funding source (e.g., donor funds, Kiva) |
