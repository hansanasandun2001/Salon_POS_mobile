# Offline DB + SyncEngine — design (Phase 1 plan, 2026-11-28)

Expands ARCHITECTURE.md §7. Read this before any task that touches `lib/core/db/` or `lib/core/sync/`.

## 1. Rules this design must keep
1. `core/` never knows "salon". So core tables are **generic**; modules put their data in them by key.
2. A bill made offline is **never lost** and **never sent twice** (client UUID = idempotency key).
3. Network errors never mark a bill "failed" — only a real business error (4xx from backend) does.
4. One sync run at a time. Oldest bill first.
5. Tokens are per business (`/auth/switch-salon` gives a new token) → sync only rows of the **active** business.

## 2. Database: `lib/core/db/app_database.dart` (drift, file `salora.sqlite`, schemaVersion 1)
Three tables. All have `business_id` so switching business never mixes data.

### `outbox` — pending offline writes (one row = one action, e.g. one bill)
| column | type | note |
|---|---|---|
| id | text PK | client UUID v4 = `Idempotency-Key` |
| business_id | text | |
| module | text | `'salon'` |
| type | text | `'salon.checkout'` — picks the handler |
| payload_json | text | exact request body |
| local_number | text | `OFF-<device4>-0001`, shown on local receipt |
| status | text | `pending` / `syncing` / `done` / `failed` |
| attempts | int | default 0 |
| last_error | text? | message for the Sync problems screen |
| next_attempt_at | datetime? | back-off; null = now |
| server_id | text? | real invoice id after success |
| server_number | text? | real invoice number after success |
| created_at | datetime | original offline time → sent as `client_created_at` |
| updated_at | datetime | |
Index: `(business_id, status, created_at)`.

### `cache_entries` — read-only offline copy of lists (services, products, customers, staff, appointments…)
| column | type | note |
|---|---|---|
| business_id | text | PK part |
| collection | text | PK part, e.g. `'salon.services'` |
| item_id | text | PK part (backend id) |
| json | text | the backend item as-is |
| search_text | text | lower-case name/phone for `LIKE` search |
| sort_key | text | e.g. name or start time |
| updated_at | datetime | |
Why one generic table: no core → module import, no migration for each new POS type. Data is small (hundreds of rows).
Refresh = replace the whole collection in one transaction (delete + insert). A module's repository maps `json` → its model.

### `meta` — small key/value
`key` text PK, `value` text. Keys: `device_id` (UUID, created once), `bill_counter.<business_id>` (int),
`cache_synced_at.<business_id>.<collection>` (ISO time → "Updated 10 min ago").

### DAOs (in `lib/core/db/`)
- `OutboxDao`: `enqueue(...)` (in one transaction: next local number + insert), `watchPendingCount(businessId)`,
  `nextDue(businessId, now)`, `markSyncing/markDone/markFailed/reschedule`, `resetStuckSyncing()`, `purgeDone(olderThan: 7 days)`,
  `watchFailed(businessId)`, `delete(id)`, `updatePayload(id, json)` (edit a failed bill).
- `CacheDao`: `replaceCollection(biz, coll, items)`, `watchCollection(biz, coll, {search})`, `getItem(...)`, `syncedAt(...)`.
- `MetaDao`: `deviceId()`, `nextBillNumber(biz)`.

Opening: `NativeDatabase.createInBackground(File(join(appDocs, 'salora.sqlite')))` from `package:drift/native.dart`
(sqlite3 3.x ships the native lib via build hooks). If Android cannot find sqlite at runtime → ask owner to add `drift_flutter`.
Tests: `NativeDatabase.memory()`.

## 3. Sync: `lib/core/sync/`
### `connectivity.dart`
`isOnlineProvider` = `StreamProvider<bool>` from `connectivity_plus` (any interface ≠ none).
Note: "has Wi-Fi" ≠ "backend reachable"; the SyncEngine treats a network error as offline anyway.

### `outbox_handler.dart` (contract — modules implement, core calls)
```dart
abstract class OutboxHandler {
  String get type;                          // 'salon.checkout'
  /// Send one row. Return server id/number. Throw ApiException on error.
  Future<OutboxResult> send(OutboxRow row, ApiClient api);
}
```
`PosModule` gets `List<OutboxHandler> get outboxHandlers` (task: PosModule contract). The engine looks up by `row.type`.
Salon's checkout handler posts to `/api/v1/salon/invoices/checkout` with header `Idempotency-Key: <row.id>`
and body = payload + `client_created_at`.

### `sync_engine.dart`
Triggers: app start (after session loaded), connectivity → online, every 3 min while online + app in foreground,
right after `enqueue`, and the "Sync now" button. A `_running` flag makes extra triggers no-ops (single flight).

One run:
1. `resetStuckSyncing()` (app was killed mid-send; safe because of the idempotency key).
2. Loop: `row = nextDue(activeBusiness)`; none → stop.
3. `markSyncing` → `handler.send(row)`.
4. Result:
   - success → `markDone(serverId, serverNumber)`; after the loop, ask modules to refresh caches (stock changed).
   - `ApiException.isOffline` or `server` (5xx) → `reschedule(attempts+1, backoff)` and **stop the run** (internet is bad).
   - `unauthorized` → stop the run (ApiClient already tried refresh / logged out). Row back to `pending`.
   - `validation` / `forbidden` / `notFound` (4xx) → `markFailed(message)`; continue with the next row.
5. Back-off: 30 s, 1 m, 2 m, 5 m, 10 m, then every 30 m. Never gives up on network errors.

Providers: `appDatabaseProvider`, `outboxDaoProvider`, `pendingCountProvider` (stream, active business),
`failedCountProvider`, `syncEngineProvider`, `syncStateProvider` (idle / running / lastError / lastRunAt).

### UI hooks (later tasks)
- OfflineBanner shows when `isOnlineProvider == false`; text adds pending count ("3 bills waiting to sync").
- PendingSyncBadge on the shell when pending > 0. Sync problems screen lists `failed` rows: Retry (→ pending), Edit, Delete (confirm).
- Logout and business switch: if pending > 0 for that business → ConfirmSheet "N bills not synced. Sync now?" (block logout until 0 or forced with a second warning).

## 4. What needs the backend (added to BACKEND_QUESTIONS.md Q4)
`Idempotency-Key` on checkout, `client_created_at`, conflict rules (stock below zero, price changed), bulk endpoint.
Until answered we still build everything; only the salon checkout handler body may change.

## 5. Task split (also in ROADMAP.md)
1. **Phase 1** — drift setup: 3 tables + DAOs + `appDatabaseProvider` + `isOnlineProvider` + OfflineBanner shown on top of the app; unit tests for DAOs (in-memory).
2. **Phase 1** (PosModule task) — add `OutboxHandler` contract + `outboxHandlers` to `PosModule`.
3. **Phase 3** — cache salon lists into `cache_entries` (existing task "Cache services/products/customers/staff").
4. **Phase 3** — offline pay → `OutboxDao.enqueue` + local receipt (existing task).
5. **Phase 3** — SyncEngine + salon checkout handler + pending badge + logout/switch guard (existing task, expanded).
6. **Phase 3** — Sync problems screen (existing task).

## 6. Built in 1.2.0 (2026-12-09)
- **Schema v2** (`AppDatabase.schemaVersion = 2`, migration keeps v1 rows): outbox `user_id`, `depends_on`, `warning`,
  `receipt_json`; table `id_map` (temp id -> server id); status `needs_check`. Offline numbers
  `OFF-<device4>-<yyyyMMdd>-<seq>` (customers `OFFC-...`), counter per business and day.
- **Never lose a sale**: `AppDatabase.wipe()` (logout, session expiry, business switch) deletes only the cache and rows
  already on the server. Unsent rows stay and are sent when the SAME user logs in to that business again
  (`OutboxDao.nextDue(userId:)`).
- **SyncEngine** (`core/sync/sync_engine.dart`): oldest first, active business + user only; network error -> back-off
  30 s..30 min, never fails; 5xx -> failed after 6 tries; 4xx -> failed, next row continues; timeout -> `needs_check`
  unless the handler says a re-send is safe (checkout: NOT safe until the backend confirms `Idempotency-Key`,
  owner decision); temp ids mapped through `id_map`; a row waits for the temp id it depends on.
- **SyncRunner** (`platform/sync/sync_providers.dart`): first run after the shell's deferred start, back online,
  every 3 min while rows wait, right after an offline sale, "Sync now". Must stay *listened* (Riverpod 3 pauses
  providers that are only read).
- **Salon**: `CheckoutRequest` builds the body for online AND offline; `OfflineCheckoutStore` keeps the POS catalog
  (`salon.pos.services` / `salon.pos.products`) and saves sale + receipt + lower local stock in one transaction;
  `SalonCheckoutHandler` (Idempotency-Key, `client_created_at`, temp customer id, `stock_negative` /
  `price_changed` warnings); `SalonCustomerHandler` (new customer offline, links to an existing phone).
  `rememberOffline` keeps receipt settings (general + layout) and open appointments.
- **UI**: POS sells offline (walk-in / appointment, cash / card); a sale whose request had NO connection at all is
  saved offline too (a timeout is not). Receipt shows "Offline bill OFF-..." (server PDF after sync). Header badge +
  "Offline bills" screen (Sync now, Send again, It is on the server, OK, Delete never-accepted bills: owner /
  `deleteUnsentBills`). Logout warns about unsent bills; staff must sync first. Other screens are read-only offline:
  "+ Add" / Save / Delete explain "No internet, so this cannot be done now."
- **Read-only lists offline**: `ApiClient.get` keeps the last good answer of every `/api/v1/salon/...` GET (not PDFs,
  never auth) per business (`DbOfflineGetCache`, cache collection `http.get`) and returns it when there is no
  internet or no answer. So Customers, Staff, Products, Services, Appointments, Ledger, stats cards and detail pages
  that were opened online show their last data offline (the offline banner says so); pages / filters never opened
  online show the error view. Cleared at logout with the cache.
