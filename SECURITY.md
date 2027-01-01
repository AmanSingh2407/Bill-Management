# Security Architecture & Controls

## Authentication & Sessions
- Passwords hashed with `bcryptjs`; JWT access tokens are short-lived and carry `{ sub, sid, type: 'access' }`.
- Refresh tokens use rotation and reuse-revocation tracking in `user_sessions`.
- Client stores tokens exclusively via `FlutterSecureStorage`; offline JSON exports exclude secrets and tokens.

## Multi-Tenant Isolation
- Every tenant-scoped endpoint passes `authJwt` then `tenantGuard`, verifying active membership `(business_id, user_id)` in `business_members` and computing `req.tenant.permissions`.
- No SQL query reads or mutates tenant records without `WHERE ... business_id = ?`.
- Sensitive supplier bank account numbers (`bank_account_number`) are masked for non-`OWNER`/`ADMIN`/`ACCOUNTANT` roles.

## Input Validation & Injection Protection
- All mutation APIs enforce strict Zod schemas before entering service layers.
- `custom_fields` and `templates` explicitly reject `<script`, `javascript:`, `on*=`, and `eval(` patterns.
- SQLite and MySQL use parameterized queries exclusively.

## Financial Integrity
- All monetary figures are stored and calculated in integer paise (`BIGINT` / `IntColumn`).
- Finalized invoices are immutable (`INVOICE_IMMUTABLE` 409 Conflict); adjustments use Credit/Debit Notes or Cancellation workflows.
- Double-entry journal vouchers reject unbalanced debits/credits (`SUM(debit) != SUM(credit)`).
- Idempotency keys prevent duplicate stock deductions, purchases, payments, POS checkouts, and outbox sync replays.
