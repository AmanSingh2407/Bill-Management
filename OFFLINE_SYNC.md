# Offline-First Synchronization Architecture

## Local-First Execution
1. Every write (`customer`, `product`, `category`, `unit`, `supplier`, `invoice`, `payment`, `expense`, `template`, `pos_checkout`, `stock_adjustment`) commits to Drift SQLite (`AppDatabase`) immediately using client-generated UUIDv4 IDs.
2. Offline mutations enqueue into `SyncOutbox` in dependency order (`business_settings` -> `category` -> `unit` -> `customer` -> `supplier` -> `product` -> `invoice` -> `payment` -> `expense`).
3. `ConnectivityService` verifies actual backend reachability via `POST /api/v1/sync/heartbeat` rather than trusting OS Wi-Fi/Cellular radio state alone.

## Idempotency & Conflict Resolution
- Every outbox item carries a UUID `operationId` stored in `sync_logs` (`uq_sync_op`). Retried deliveries return `DUPLICATE_IGNORED` instead of re-applying stock/financial mutations.
- Concurrent catalog/customer/template modifications with stale `baseVersion` trigger `409 VERSION_CONFLICT` logged into `SyncConflicts`, surfacing "Keep Local" vs "Use Cloud" resolution without silently overwriting data.
- Finalized invoices cannot be overwritten offline or online (`INVOICE_IMMUTABLE`).
- Offline-created drafts use temporary provisional identifiers (`tempLocalNumber`); finalized sequential invoice numbers are assigned transactionally on the server (or from server-reserved ranges `invoice_number_ranges`).
