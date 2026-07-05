# SaaS Billing System

A database-first SaaS subscription & billing backend built on **Oracle APEX / ORDS**, with a custom admin dashboard frontend. Simulates the billing architecture of a real SaaS company: users subscribe to plans, invoices are generated, payments are processed, and a dashboard reports live metrics — with all business logic living in Oracle PL/SQL, not application code.

**Live demo:** (https://billingops-gamma.vercel.app/)

## Architecture

```
Frontend (HTML/CSS/JS)  →  ORDS REST API (/billing/*)  →  Oracle PL/SQL procedures / views  →  Oracle DB (12 tables, 3NF)
```

No application server — the browser talks directly to Oracle REST Data Services. Every write goes through a stored procedure; every read comes from an analytical view.

## Core lifecycle

User → Subscription → Invoice → Payment → Dashboard

| Layer        | Objects                                                                                                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Tables (3NF) | USERS, SUBSCRIPTION_PLANS, PLAN_FEATURES, SUBSCRIPTIONS, SUBSCRIPTION_HISTORY, INVOICES, INVOICE_LINE_ITEMS, PAYMENTS, PAYMENT_METHODS, USAGE_TRACKING, TAX_RATES, AUDIT_LOG |
| Procedures   | proc_create_user, proc_update_user_status, proc_create_subscription, proc_cancel_subscription, proc_generate_invoice, proc_process_payment, proc_add_payment_method          |
| Functions    | fn_get_plan_price, fn_calculate_tax                                                                                                                                          |
| Views        | vw_dashboard_summary, vw_active_subscriptions, vw_pending_invoices                                                                                                           |
| REST         | ORDS module `billing.v1` — 11 endpoints (see INTEGRATION-STEPS.md)                                                                                                           |

## Repository layout

```
billing-admin.html               Admin dashboard (single page)
js/api.js                        REST client (fetch → ORDS)
js/billing-admin.js              UI logic
billing_api_setup.sql            Views + ORDS module definition (run in SQL Workshop)
db_scripts/                      Table DDL (01-12), seed data, reset script
db_scripts/plsql/                All PL/SQL procedure/function sources
deploy/                          Clean static bundle for hosting (Vercel)
saas_billing_system_script.sql   Original APEX workspace export (source of db_scripts/)
INTEGRATION-STEPS.md             Frontend ↔ ORDS wiring + endpoint map
DEPLOY.md                        Deployment runbook
```

## Project history

The first iteration used a Node.js/Express gateway between the frontend and the database (visible in earlier commits). It was replaced with direct ORDS REST integration — one less moving part, and it keeps the database as the single owner of all business logic.

## Run it yourself

1. Oracle APEX workspace (free at apex.oracle.com) with RESTful Services enabled
2. Run the DDL + seeds from `db_scripts/` (order: tables 01→12, then seeds), then the PL/SQL in `db_scripts/plsql/`
3. Run `billing_api_setup.sql` in SQL Workshop → SQL Scripts
4. Set `API_URL` in `js/api.js` to your ORDS base URL and add your origin to the module's _Origins Allowed_
5. Serve the frontend: `python -m http.server 8000` → http://localhost:8000/billing-admin.html

## Design principles

Business logic inside PL/SQL; pricing and tax computed only in `fn_get_plan_price` / `fn_calculate_tax`; financial rows are never deleted (status changes only); referential integrity enforced by FKs; views are read-only reporting.
