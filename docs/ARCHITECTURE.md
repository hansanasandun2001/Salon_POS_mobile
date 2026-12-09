# Architecture — Salora POS Mobile (Flutter)

## 1. Goals
1. One app for all 8–9 POS types. Salon first; new POS types are added as a new module folder + one line in the registry. No rewrites of auth, navigation or core.
2. Works on the backend that exists today (`/api/v1/auth/*`, `/api/v1/salon/*`), while the web app keeps changing.
3. Owner + staff from the start. Every screen and button is gated by the `role` + `permissions` that login returns.
4. Offline-first checkout: a bill can be made with no internet, saved on the phone, and synced to the backend later.
   Other data (appointments, catalogue, customers) is cached for reading offline.

## 2. Layers (feature-first, clean-ish)
```
UI (Screen / Widget)
   ↓ watches
Provider (Riverpod)            ← state, loading/error, refresh
   ↓ calls
Repository (domain interface → data impl)   ← decides API vs local DB
   ↓
ApiService (Dio)  +  LocalDb (drift / SQLite)  +  Outbox (pending offline writes)
                                   ↑
                    SyncEngine (runs when internet comes back)
   ↓
ApiClient (core/network)       ← base URL, Bearer token, refresh on 401, error → AppException
```
Why: the backend is still changing. When an endpoint changes, only `data/` changes; screens stay the same.

## 3. Folder layout
```
lib/
  main.dart                  # bootstrap: env, local DB, ProviderScope
  app.dart                   # MaterialApp.router, theme, locale
  core/
    config/env.dart          # API_BASE_URL from --dart-define
    network/api_client.dart  # Dio + interceptors
    network/api_exception.dart
    storage/secure_store.dart
    db/app_database.dart     # drift (SQLite): cached tables + outbox table
    sync/outbox.dart, sync_engine.dart, connectivity.dart
    auth/permissions.dart    # can('checkout.create'), PermissionGate widget
    router/app_router.dart   # go_router; asks the active module for its routes
    theme/ (colors, spacing, typography, app_theme.dart)
    widgets/ (app_button, app_text_field, app_card, empty_view, error_view, loading_view, offline_banner)
    utils/ (money.dart, dates.dart, validators.dart, logger.dart)
  l10n/ app_en.arb, app_si.arb, app_ta.arb
  platform/                  # shared by every POS type
    auth/        login, register (owner → OTP → business details), forgot password, session
    pos_picker/  "which POS do you want?" grid
    business/    current business, switch business (/auth/switch-salon), add business
    profile/     profile, language, logout
    shell/       home scaffold with bottom nav built from the active module
  modules/
    pos_module.dart
    module_registry.dart
    salon/
      salon_module.dart
      features/ dashboard/ appointments/ checkout/ services/ products/ customers/ staff/ ledger/
```

## 4. The POS module system (the key idea)
```dart
abstract class PosModule {
  String get id;              // 'salon' — must match the backend's POS type key
  String get apiPrefix;       // '/api/v1/salon'
  String nameKey(BuildContext c);   // localized name for the picker
  IconData get icon;
  bool get isAvailable;       // false → shown as "Coming soon" in the picker
  List<BusinessField> get registrationFields; // extra fields in "business details" step
  List<NavItem> get bottomNav;               // 4–5 tabs for this POS
  List<RouteBase> get routes;                // go_router routes for this POS
}
```
`module_registry.dart`:
```dart
final allModules = <PosModule>[
  SalonModule(),
  ComingSoonModule(id: 'retail', ...),   // placeholders until backend supports them
  ComingSoonModule(id: 'restaurant', ...),
];
PosModule moduleFor(String posType) => allModules.firstWhere((m) => m.id == posType);
```
- After login, the backend tells us the business (and later its POS type). `activeModuleProvider` picks the module.
- `shell/` builds the bottom navigation and routes from `activeModule`. Core code never says "salon".
- Adding POS #2 = create `modules/<type>/`, implement `PosModule`, add one line to the registry. Nothing else changes.
- Implemented (2026-11-28): `lib/modules/pos_module.dart` also has `outboxHandlers` and `permissionFor(location)`.
  The shell (`platform/shell/`) shows only the module's 2–4 bottom tabs (permission-filtered). Every other page
  (and the Profile header `/profile`: name + role) is in the side drawer (☰, `AppDrawer`), opened from the menu
  button of `ShellHeaderBar` on every top-level screen. No "More" tab or sheet since 1.1.2. Back on a drawer page
  goes to the home tab; back on the home tab = "press again to exit".
  Unknown backend POS type → `ComingSoonModule` (no crash). Salon permission keys: `modules/salon/salon_permissions.dart`.
- When two modules need the same feature (e.g. customers, invoices), move it to `platform/` then — not before.

## 5. Main user flows
**New user**
Welcome → "Start a new business" → POS picker (available types enabled, others "Coming soon")
→ Owner details (name, email, phone, password, referral) → OTP verify → Business details (common fields + module's extra fields)
→ `register/complete` → token saved → Home of that module.

**Returning user**: Splash → token in secure storage? → `/auth/me` → Home. No token → Login.

**More than one business**: Profile → "My businesses" → pick one → `/auth/switch-salon` → new token → shell reloads with that business's module. "Add a business" → POS picker → business details.

## 6. Auth & session
- Store `access_token`, `refresh_token`, `user`, `salon` in `flutter_secure_storage`.
- Dio interceptor adds `Authorization: Bearer`. On 401: call `/api/v1/auth/refresh` once, retry; if it fails → clear session → Login.
- Keep `role` and `permissions` (login returns `permissions: {key: bool}`) in the session model.

### 6.1 Roles & permissions (owner + staff)
- Staff log in with the same login screen; the backend decides their role.
- `permissionsProvider` exposes `can(String key)`. Owner = all true.
- Gating in 3 places: (1) bottom-nav items hidden if not allowed, (2) go_router redirect blocks the route,
  (3) `PermissionGate` widget hides buttons (e.g. delete, refund, ledger).
- Each `PosModule` declares the permission key for each nav item / route, so new POS types follow the same rule.
- The backend still checks every request; mobile gating is only for a clean UI.
- Offline: permissions are cached with the session; a staff member offline can only do what they could do online.

## 7. Offline (bills offline, sync later)
Full design (tables, DAOs, SyncEngine rules, task split): `docs/OFFLINE_SYNC.md`.

Scope: **checkout / bills** work fully offline. Everything else is read-only offline (cached).
Appointment create/edit offline comes later, only if needed (double-booking risk).

**Local data (drift / SQLite)**
- Cached tables per business: services, products (+ stock), customers, staff, today's appointments, settings.
  Refreshed on app open, pull-to-refresh, and after each sync.
- `outbox` table: one row per offline action
  `{id (client UUID), business_id, type ('checkout'), payload_json, created_at, status (pending|syncing|done|failed), error, attempts}`.

**Making a bill offline**
1. Checkout screen reads services/products/customers from the local DB.
2. On "Pay", save the bill locally with a client UUID and a temporary number like `OFF-<device>-0001`; add an outbox row.
3. Show "Saved — will sync" and allow sharing a simple local receipt (no backend PDF yet).

**SyncEngine**
- Runs when connectivity returns, on app start, and every few minutes while online (one at a time, oldest first).
- Sends each outbox row to the backend with the client UUID as an **idempotency key** so a retry never creates a duplicate bill.
- Success → mark done, store the real invoice id/number from the backend, refresh caches.
- Business error (e.g. product out of stock, price changed) → mark failed, show it in a "Sync problems" screen
  for the owner to fix or delete. Network error → retry later with back-off.
- A badge shows the number of pending bills. Logout is blocked while bills are pending (or warns strongly).

**Needs from backend (must confirm before building)**
- Checkout endpoint must accept a client-generated id / `Idempotency-Key` header and return the same invoice on repeat.
- Accept the original offline `created_at` time so reports show the right date.
- Rules for stock going below zero and price changes made while the phone was offline.
- Ideally a bulk sync endpoint; otherwise we send one by one.

## 8. Printing & sharing
- Phase 1: invoice PDF from `/invoices/{id}/pdf` → share; WhatsApp via `/invoices/{id}/whatsapp`.
- Later: `PrinterService` interface with a Bluetooth ESC/POS implementation (needs a test printer).

## 9. Design system
- Full tokens, component list and the Figma review are in `docs/DESIGN.md`. Every screen uses only those tokens/widgets.
- Material 3, light theme first. Inter + Noto Sans Sinhala / Noto Sans Tamil fallback.

## 10. Open questions for the backend team
1. How is the POS type stored and sent? (field name on register/complete and in `/auth/me` / login response; e.g. `industry` or `pos_type`).
2. Is there (or will there be) an endpoint that lists POS types and which are live?
3. Will other POS types use `/api/v1/<type>/...` prefixes like salon?
4. Does `/auth/refresh` expect the refresh token in body or header? Access token lifetime?
5. Does `/auth/me` return all businesses of the user (for the switcher)?
6. CORS is not a concern for mobile, but is there rate limiting on OTP?
7. Offline sync: idempotency key on checkout, offline `created_at`, stock/price conflict rules (see 7).
8. Staff: list of permission keys and what each role gets by default.

## 11. Screen list (Phase 1–5) — Figma PNGs reviewed 2026-11-27 (see DESIGN.md §3); this list is the source of truth
Legend: (P) platform = all POS types, (S) salon module. [perm] = permission needed. NEW = not in the Figma draft.

**Start & auth (P)**
1. Splash (checks token)
2. Welcome — Login / Start a new business — NEW
3. Login (owner + staff)
4. Forgot password: email → OTP → new password
5. POS picker grid (salon enabled, others "Coming soon") — NEW
6. Register 1: owner details
7. Register 2: OTP verify
8. Register 3: business details (common + module fields, slug check)
9. Register done

**App shell (P)**
10. Home shell with bottom nav from the active module (items hidden by permission) — NEW
11. Offline banner + pending-sync badge (on every screen) — NEW
12. Profile / settings: language, my businesses, add business, logout — NEW (business switcher)
13. Sync problems: failed offline bills → retry / edit / delete [checkout.create] — NEW

**Salon (S)**
14. Dashboard: summary cards + 1 chart [dashboard.view]
15. Appointments list (date strip, status filter)
16. Appointment details (status change, cancel, history)
17. New / edit appointment (customer, services, staff, time)
18. Checkout: cart (services + products + customer) — works offline
19. Payment (cash / card / mixed, discount) — works offline
20. Bill done: online → invoice PDF / WhatsApp; offline → "Saved, will sync" + local receipt
21. Services list + add/edit
22. Products list + add/edit + stock in/adjust
23. Customers list + details/history

**Later (Phase 6)**: staff management, roles editor (Figma 06/07 have drafts), ledger (income/expenses/transactions), packages, Bluetooth print setup.
