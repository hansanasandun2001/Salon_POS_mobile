# Roadmap — one line = one Claude chat (then /clear)

Model hint: [O] = Opus (plan/design), [S] = Sonnet (code), [H] = do it yourself / Haiku is enough.

## Phase 0 — Setup (owner + Claude)
- [x] [H] Install Flutter SDK, Android Studio, create an Android emulator (Pixel, API 34+). `flutter doctor` all green. (Only Visual Studio is red; not needed for Android.)
- [x] [H] Unzip the Figma PNGs into `docs/design/` (rename: `01-account.png`, `02-home-appointments.png`, ...).
- [ ] [H] Learn Dart basics (dart.dev "Language tour") + Flutter codelab "Your first Flutter app" — 3–5 days.
- [x] [S] `flutter create` in the repo (org `lk.salora`, project name `pos` → package `lk.salora.pos`, Android only), add CLAUDE.md + docs/, `.gitignore`, `analysis_options.yaml` (flutter_lints).
- [x] [S] Add packages from CLAUDE.md stack, run `flutter pub get`, app shows "Hello" on emulator. First commit.

## Phase 1 — Core foundation  (screens: see ARCHITECTURE.md §11)
- [x] [S] `core/config/env.dart` + run config with `--dart-define`.
- [x] [S] Theme tokens + `app_theme.dart` exactly as `docs/DESIGN.md` §1 (Inter + Noto Sans Sinhala/Tamil).
- [x] [S] Widget kit part 1: AppButton, AppTextField, AppCard, ListRowCard, DisplayRow, StatusChip (DESIGN.md §2).
- [x] [S] Widget kit part 2: SearchBar, SegmentedTabs, HeroAmountCard, InfoBanner, Empty/Error/Loading views, OfflineBanner.
- [x] [S] A hidden "Widget gallery" screen that shows every widget (to check sizes on the emulator).
- [x] [S] l10n setup (en/si/ta ARB) + language switch provider.
- [x] [S] ApiClient (Dio) + ApiException + logger.
- [x] [S] SecureStore + session model (role + permissions) + `sessionProvider`.
- [x] [O] Design local DB (drift tables + outbox) and SyncEngine — plan only, split into tasks. → `docs/OFFLINE_SYNC.md`
- [x] [S] drift setup: `app_database.dart` with `outbox`, `cache_entries`, `meta` tables + DAOs + connectivity provider + OfflineBanner + DAO tests (OFFLINE_SYNC.md §2–3).
- [x] [S] Permissions: `can()`, `PermissionGate`, router guard, nav filtering.
- [x] [O] PosModule contract (+ `outboxHandlers`, OFFLINE_SYNC.md §3) + module_registry + ComingSoonModule + shell with bottom nav from module.
- [x] [S] go_router with auth redirect (splash → login / home).

## Phase 2 — Auth & POS selection
- [x] [S] Login screen + `/auth/login` + save session (owner and staff use the same login).
- [x] [S] Token refresh interceptor (`/auth/refresh`) + logout.
- [x] [S] Animated splash (logo fade+scale, plum→rose gradient) → first-run language picker → login. Keep language switcher on login.
- [ ] [S] Welcome screen + POS picker grid (from registry).
- [x] [S] Register step 1 owner details + `/register/initiate`. (2026-12-02, in-app 4-step flow)
- [x] [S] Register step 2 OTP (+ resend with cooldown).
- [x] [S] Register step 3 business details (common + module fields, slug check) + `/register/complete`. Live-tested: "QA Test Salon Dec2".
- [x] [S] Forgot password (initiate → OTP → confirm). (2026-12-01)
- [x] [S] `/auth/me` on start-up + business switcher (`/auth/switch-salon`). (switcher 2026-11-30; `/auth/me` refresh after every start 2026-12-03)

## Phase 3 — Salon MVP (the money path)
- [x] [S] Salon dashboard: summary cards (+ 1 chart). (Today/week/month tabs, role-based cards, chart, top lists. "Upcoming appointments" list comes with the Appointments task.)
- [x] [S] Dashboard redesign 1/3: colour tokens (blue/orange/green/red gradients) + shared widget kit in `lib/core/widgets/dashboard/` (GradientStatCard, ChartCard, BarChartView, RankedProgressList, PeriodChip, PeriodPickerSheet) + add to widget gallery + DESIGN.md.
- [x] [S] Dashboard redesign 2/3 (+ This year / Last 7 / Last 30 days via `from`/`to`, like the web): rebuild dashboard screen to match web (header + "Today ▾" chip, 2×2 gradient cards, Services + Products bar charts each with own "Last 7 days ▾" chip, Top products/services progress lists, Payment types). Section-wise providers; real backend data only (ring % only on Appointments card = `appointment_rate`). Check si/ta.
- [x] [S] Dashboard redesign 3/3: nicer placeholder tabs (no email dump), one AppBar style on every tab.
- [x] [S] Web wording everywhere (Appointments, POS Terminal, Revenues ...), header bar (search, bell, POS Terminal, avatar), side drawer by permission, dashboard matched to the web screenshot (4 cards + honest % rings, Summary chip, "Orders Based on ..." charts, top lists). Bottom nav = 4 main screens.
- [x] [S] Appointments list (by date, status filter, pull-to-refresh). (done 2026-11-30)
- [x] [S] Appointment details + change status / cancel. (done; status flow Open → Approved → In Progress → Done needs invoice)
- [x] [S] Create appointment (customer, services, staff, time). (done; also edit)
- [x] [O] Plan checkout flow (cart, payments, invoice, offline save) before coding.
- [x] [S] Cache services/products/customers/staff in drift (refresh on open + pull).
- [x] [S] Checkout: cart + billing reading from local DB.
- [x] [S] Pay online → `/invoices/checkout`; pay offline → save bill + outbox row + local receipt.
- [x] [S] SyncEngine + salon checkout OutboxHandler: idempotency key, retry with back-off, pending badge, logout/switch guard (OFFLINE_SYNC.md §3).
- [x] [S] "Sync problems" screen (failed bills: retry / edit / delete).
- [x] [S] Invoice view + PDF share + WhatsApp send. (receipt page + text share + WhatsApp deep link done; PDF download later)

## Phase 4 — Catalogue & customers
- [x] [S] Services list/search + add/edit + toggle. (done)
- [x] [S] Products list + stock in/adjust. (done)
- [x] [S] Customers list + details + history. (done)

## Phase 5 — Offline + release
- [x] [S] Read-only offline cache for appointments / dashboard.
- [x] [H] Offline test day: airplane mode, make 10 bills, turn internet on, check backend. Done 2026-12-09 (1.2.0): 9 of 10 bills synced once, 1 lost by a wrong manual "It is on the server" tap -> confirm dialog added.
- [x] [S] App icon, splash, app name, version. (Salora POS, 1.1.0+4)
- [x] [S] Release signing + `flutter build apk` / appbundle. (`tool/build_apk.*`: universal + arm64 APK + AAB, 2026-12-03)
- [ ] [H] Google Play internal testing track.

## Phase 6 — Later
- [x] Staff management screens (add staff, set roles) (list/add/edit/toggle/delete done; roles & permission editor later)
- [x] Ledger (permission `viewFinancialLedger`): Income (read-only), Expenses (add/edit/delete + categories), Transactions (read-only). There is NO separate "Reports" module in the web, so the app has none either. Totals come from the `/ledger/*/stats` or `/summary` endpoints if they work, else from the server-filtered list. (Income, Expenses, Transactions done)
- [x] Bluetooth thermal printer
- [ ] iOS build
- [ ] POS type #2 module (when backend is ready) — start with [O]

## Phase 7 — Finish the whole app (plan 2026-11-30, built chunk by chunk, push after each)
Every chunk: real backend only, web wording, permission-aware, skeleton / empty / error+retry / pull-to-refresh / offline message, validation, confirm-before-delete, success snackbar, session-expired -> login, si/ta fit, haptics, a11y labels, tests, `flutter analyze` clean.
- [x] A1. % rings only when exact (only Appointments `appointment_rate`); removed the made-up rings.
- [x] A2. Premium UI: floating nav bar, gradient/raised header, soft-shadow cards, glow primary button, dialogs/sheets/snackbars, page transitions. DESIGN.md updated.
- [x] C0. Shared list kit: `PagedListView` (skeleton, empty, error+retry, pull-to-refresh, load-more), `ConfirmDialog`, success/error snackbar helper, shared list/ paging models.
- [x] B1. Appointments: list (search/status/date, server filter), calendar day strip, details, create/edit, status change, cancel.
- [x] B2. Customers: list + search, profile, history, add/edit.
- [x] B3. Services: list + add/edit/toggle (+ categories). (categories live under Settings)
- [x] B4. Staff: list, add/edit, toggle, roles. (roles dropdown only; no role editor)
- [x] B5. Products: list, add/edit, stock in / adjustment, movements. (movements API wired in repo, no history screen yet)
- [x] B6. POS Terminal / Checkout: cart (services + products), discount, payment, receipt (+ offline outbox, see Phase 3 tasks). (ONLINE only. Offline outbox/sync still open, see Phase 3 tasks)
- [x] B7. Ledger: Income, Expenses (add/edit/delete + categories), Transactions.
- [x] B8. Packages, Notifications, Settings, Profile (edit name/phone, switch business, language, logout). (Profile edit name/phone not possible: no backend endpoint)
- [x] B9. Final QA pass: small phones, si/ta overflow, accessibility, offline. (docs/TEST_REPORT_2026-12-03.md)

## Phase 8 - Security / UI / speed pass (2026-11-30)
- [x] Dashboard Top lists: bars = value / highest value (test added).
- [x] Flat, simple bottom nav + app bar (DESIGN.md, DECISIONS.md updated).
- [x] Performance clean-up: unused packages removed, lazy lists, autoDispose providers, no heavy animations.
- [x] Security pass + `docs/SECURITY.md` (https only, wipe on logout, validators, release hardening).
- [x] LIVE check of every screen with a test login (the login was not available on 2026-11-30): confirm JSON shapes, fix parsers.
- [x] Offline checkout (drift outbox + SyncEngine) and cached lists.
- [x] Refund screen (logo upload, staff roles/permission editor and invoice PDF are DONE). Refund: web has no screen, rules asked (BACKEND_QUESTIONS P2-6). Built in 1.2.0, OFF until the backend answers Part 12 B.
- [x] B9 QA pass: small phones, si/ta overflow, accessibility, offline. (2026-12-03, TEST_REPORT)

## Phase 9 - Biometric, web parity, extras (2026-11-30)
- [x] Login / app start always lands on the Dashboard; Profile is never first.
- [x] Biometric login (`local_auth`): offer once after first password login, switch in Profile, lock screen with "Use password" fallback, flag cleared on logout, hidden on phones without biometrics. SECURITY.md updated.
- [x] Notification bell polls every 45 s (web parity).
- [x] Invoice PDF: "Share PDF" on the receipt (`GET invoices/{id}/pdf`); real error shown if the server fails.

### Web parity check (WEB_REFERENCE.md vs app) - what is still different
Built and matching: dashboard (4 cards, charts, top lists, period chips), appointments (list/filters/stats/create/edit/status/cancel), POS checkout (cart, discount, full payment, receipt, WhatsApp), customers, services (+categories), staff, products (+stock in/adjust), ledger (income, expenses CRUD, transactions), settings (business profile + hours, categories, referrals, shared web), packages, notifications, profile/switch business.
Still missing or different (needs owner OK, a new package or a backend answer):
- [x] Plan-feature page locking ("PackageLockedView" by `features[]` keywords). Needs the exact feature strings from the backend (asked).
- [x] Staff roles / permission matrix editor (`salon/staff/roles` POST/PUT/DELETE). Big screen; list + dropdown exist.
- [x] Logo upload (`POST settings/logo`). Needs an image picker package (ask owner).
- [x] Customers: gender filter + sort (recent / visits / spent / name) and staff list sort. Done on the phone (server `sort_by` order unclear). (2026-12-02)
- [x] Appointments: search-by field modes, staff filter (2026-12-02). Time-conflict check (blocks double booking) 2026-12-03.
- [x] Refund screen (`POST invoices/{id}/refund`, permission `processRefunds`). The web has NO refund screen; rules asked. Built in 1.2.0 behind REFUNDS=true.
- [x] Services "Share" public catalog link. Needs the public web URL (asked).
- [x] Web-only settings: invoice layout + notification settings moved to the backend and are in the app (2026-12-01); staff policies stay phone-only like the web (they are enforced nowhere).
- [x] Offline checkout + outbox (Phase 3 tasks above).

### Extra features a salon POS app needs (suggested, not asked)
Added now: pull-to-refresh on every list + dashboard (already there), offline banner (already there), app lock with biometrics, receipt PDF share, notification polling, low-stock info (products stat boxes + stock-status filter).
Suggested next (ordered):
1. [ ] Offline checkout + sync (biggest: salons lose internet).
2. [ ] Bluetooth thermal printer (receipt print) - needs a new package.
3. [ ] PIN app lock for phones without biometrics (same lock screen).
4. [ ] Push notifications (FCM) for new bookings / low stock - needs backend device-token endpoint.
5. [x] Dark mode (all colours are tokens, but screens use light-only surfaces; do after QA).
6. [x] Low-stock alert card on the Dashboard (uses `products/stats` low count). (2026-12-02)
7. [ ] Daily closing report (cash drawer count) - needs backend.
8. [ ] Customer birthday / "inactive customer" reminders - needs backend.
9. [ ] Calendar view per staff (day timeline) for appointments. (Month calendar done 2026-12-02; per-staff timeline still open)
10. [ ] Barcode / SKU scan in POS (camera package).

## Phase 10 - Web parity Dec 2026 (branch `feat/web-parity-dec`, WEB_REFERENCE d424053)
Status: DONE = built and tested (`flutter analyze` clean, `flutter test` green); NOT DONE = reason given. Nothing could be tried on a real phone in this session (no device / no live login), so every row still needs the owner's phone test.

| # | Gap (web change) | Status | Notes / why |
|---|---|---|---|
| 1 | POS Terminal blank screen | PARTLY | Could not reproduce (widget tests on small phone, si/ta, big text, offline, error and empty lists all build fine). Added a release-safe `ErrorWidget.builder` (friendly card instead of grey/blank), walk-in / appointment switch, category chips, Cash Full / Card Full. Needs a phone test; if still blank send `adb logcat -s flutter` |
| 2 | Landing on Profile after login | DONE | Router tests for login / cold start / unlock / logout-then-login; unlock now also forces `go('/')` |
| 3a | Settings: General (logo upload/remove, language, currency, time zone, hours, reset) | DONE | uses new package `image_picker` |
| 3b | Settings: Staff Settings (roles CRUD + active toggle, 15-key matrix, policies) | DONE | policies are saved on the phone only (owner decision) |
| 3c | Settings: Layout Settings (backend `settings/layout`) | DONE | used on the receipt (template for PDF, header/footer, logo, compact). Stylist / duration toggles are saved but the receipt has no stylist / duration data yet |
| 3d | Settings: Notification Settings (backend `notifications/preferences` + reset) | DONE | |
| 3e | Settings: Category tabs Product / Service / Expense | DONE | |
| 3f | Settings: Referrals, Shared Web (locked without `shared web`) | DONE | |
| 3g | App-only Security section for every user (biometric + idle lock time) | DONE | biometric switch kept on Profile too (owner decision) |
| 4a | Plan gating by keywords + "Upgrade Package" view | DONE | not locked while loading / on error; no plan = only Dashboard |
| 4b | Packages: Staff / Services / Products limits | DONE | |
| 4c | Notifications: delete one, clear all, mark read / all, All/Unread, tap opens link, settings shortcut | DONE | needs live check: endpoints may not exist on the server yet (BACKEND_QUESTIONS) |
| 4d | FCM device token | NOT DONE | owner said no Firebase for now (needs Firebase project + `google-services.json` + backend answer) |
| 4e | Platform announcements / maintenance banner | DONE | |
| 4f | Share links for Services and Products (C10) | DONE | `Env.shareWebUrl` (default `https://salorashare.netlify.app`) |
| 4g | Relative logo URL fix (C11) | DONE | `resolveMediaUrl` |
| 4h | WhatsApp text without PDF link (C12) | DONE | already text only |
| 4i | Success / error snackbar after every create / update / delete / status change (C8) | DONE | |
| 4j | Appointment card + buttons (C9) | DONE | Approve, Checkout, View, Edit; Print / Share bill added 2026-12-02 (D11) |
| 4k | Settings "Staff Settings" login policies enforced | NOT DONE | the web does not enforce them either |
| 4l | Offline checkout, Bluetooth printer, refunds screen | NOT DONE | older roadmap items, out of scope for this task |

## Phase 10 – Web parity + audit Dec 2026 (branch `feat/master-fix-dec1`, 2026-12-01)
Tested on the Android emulator (Pixel 6a, API 36) against the LIVE backend with the owner login. Staff login could not be tested live (see D3).

| # | Problem found | Status | How / why |
|---|---|---|---|
| A1 | Release APK opened on "API_BASE_URL is missing" | FIXED | `tool/build_apk.ps1` / `.sh` + `env/prod.json` (gitignored), `env/prod.example.json` committed |
| A1b | Release APK login always said "No internet" | FIXED | INTERNET + ACCESS_NETWORK_STATE were missing in the main AndroidManifest (debug adds them). Connect timeout 30s; timeout shows "server is slow". Release APK checked on the emulator: login, lock/unlock, all tabs, sale INV-2026-0004, Light/Dark |
| A2 | POS Terminal blank (no header) | FIXED | Cause: theme `FilledButton.minimumSize = Size.fromHeight` (infinite width) → the "Add" button in a ListTile failed layout. POS rebuilt like the web checkout; sticky Grand Total + Complete; real sale INV-2026-0003 done on the emulator |
| A3 | App opens Profile after login / start / unlock | FIXED | Router read a stale `permissionsProvider` → home = /more. Now built from the session; router tests added |
| A4a | Unlock screen stuck spinning after Cancel / wrong finger | FIXED | `local_auth` throws `LocalAuthException`; all errors now = not verified; "Use password" always on; unit test |
| A4b | App locked again right after unlocking (idle) | FIXED | idle clock restarts on unlock / sign-in |
| A4c | Dashboard visible for a moment before the lock on cold start | FIXED | every route waits on the splash until the lock state is known |
| A4d | Expired session → login with no explanation | FIXED | "Your session has expired" banner; test with a fake server (refresh 500 / 401). Live refresh now returns 200 |
| A4e | Phone without fingerprint: Security page showed nothing | FIXED | switch shown off with the reason |
| A5 | Status bar overlap / white icons on white | FIXED | banner took the top padding twice; overlay styles: light icons on plum, dark icons on light pages (and dark mode) |
| B1 | Appearance Light / Dark / System | DONE | device setting, applied at start-up; every main screen checked in dark mode |
| B2 | Settings → Security for every user | DONE | biometric switch + auto-lock time (5/15/30/60) |
| C1 | Settings cards / wording differ from the web | FIXED | same 7 cards, order, titles, descriptions; app-only "This phone" (Security, Appearance, Language) |
| C2 | General Settings: no web tabs; currency/time zone shown twice ("LKR" + "LKR (Rs.)") | FIXED | tabs Salon Profile / Financial & Regional / Daily Operations, web labels, codes as stored by the server |
| C3 | Logo upload / remove | FIXED + live tested | PNG/JPG/WEBP/GIF ≤ 5 MB (server rejects SVG). Old logo file was already 404 on the server (backend storage, BACKEND_QUESTIONS P6-2) |
| C4 | Categories: name only, no success message | FIXED | code CAT-01, description, item count, active, success / error snackbars; live CRUD tested |
| C5 | Referrals layout differs from the web | FIXED | Share Your Code (copy + WhatsApp), 3 stats, how it works, history / "No Referrals Yet" |
| C6 | Shared Web public link wrong (`<api>/public/salons/..`) | FIXED | `SHARE_WEB_URL/salon/<slug>` + open; SEO title/description added; publish/unpublish live tested |
| C7 | Staff roles: delete returns 500 | NOT FIXED – backend | DELETE staff/roles/{id} → 500 (BACKEND_QUESTIONS P6-1); the app shows "server problem (error 500)" |
| C8 | Shared Web theme colours, business hours, holidays | NOT DONE | the app edits switches, contacts, SEO; the rest stays on the web (time) |
| D1 | Backend reasons hidden (403 "Plan limit reached…" showed "no permission") | FIXED | every 4xx shows the backend text; 5xx shows the code |
| D2 | Bottom nav differs from the web (C15) | FIXED | Dashboard, Appt, POS, Products, More (sheet + Logout) – owner answer 6A |
| D3 | Staff with few permissions not tested on a device | NOT DONE – backend | salon is at its plan limit (10/10 staff): creating a test staff → 403. Covered by unit tests (router, More sheet, permissions). Asked for a staff test account |
| D4 | Forgot password = "Coming soon" | FIXED | 3-step reset (code e-mail not tested with a real inbox) |
| D5 | Create a salon account = "Coming soon" | FIXED 2026-12-02 | in-app 4-step registration; web page only as fallback on 404/405 |
| D6 | Profile name "-" | FIXED | name made from the e-mail like the web |
| D7 | Dashboard card title "Appointme / nts" | FIXED | one line, shrinks to fit |
| D8 | Floating "Add" buttons purple (Material default) | FIXED | brand rose |
| D9 | Language picker said "change this on the login screen" | FIXED | "...later in Settings" |
| D10 | Revenues card "Total Count: 2,200" is money, not a count | NOT FIXED – backend | same as the web (`payments`); asked again (P6-6) |
| D11 | Appointment card "Print" button | FIXED 2026-12-02 | Print / Share bill on invoiced cards + View (loads the invoice on tap) |
| D12 | FCM push, offline checkout + outbox, Bluetooth printer, refund screen | NOT DONE | owner decision / older roadmap items / web has no refund screen |

## Phase 10 - Final parity Dec 2 (branch `feat/final-parity-dec2`, web `1612806`, v1.1.0+2)
Tested on the emulator (Pixel, API 36) against the LIVE backend unless the row says otherwise.

| # | Item | Status | Notes |
|---|---|---|---|
| A1 | Eye icon on every password field (`AppPasswordField`) | DONE + emulator | login, reset, register, staff form; widget test |
| A2 | Forgot password fixes (6 chars, back per step, paste, email back to Login) | DONE + emulator | unknown e-mail, wrong code, resend, back checked; success path needs a real inbox |
| A3 | In-app registration (4 steps) | DONE + live | test salon "QA Test Salon Dec2" created, lands on Dashboard; OTP e-mail arrived |
| B1 | Web Orders + POS pickup checkout | DONE, PARTLY tested | list, stats, filters, Print bill tested live. Mark Ready / Cancel / order Checkout NOT tested: no Pending order on the live salon |
| B2 | Treatment / Allergy notes on checkout + customer history | DONE | widget test; live sale with notes not done |
| B3 | Appointments: calendar, future lock, edit hidden for cancelled, alternating colours, 10:00 time, deep link | DONE + emulator | |
| B4 | Sri Lankan phone rules | DONE | unit + widget tests, register live |
| B5 | Customers merged by phone, search, stats | DONE | unit tests; the live salon has no duplicate phones |
| B6 | Global search | DONE + emulator | |
| B7 | Clean salon data on login / register / switch / logout | DONE | API client rebuilt per user + business, local DB wiped; switch not tried live (test login has one salon) |
| B8 | Device language wins over server language | DONE | |
| C1 | POS blank screen | PARTLY | not reproducible; `ErrorWidget.builder` kept |
| C2 | Print on invoiced appointments / completed web orders | DONE + live (order) | |
| C3 | Customers gender + sort, staff sort, appointments staff filter + search-by | DONE | |
| C4 | Low-stock card | DONE | |
| C5 | QA: 360x640, Sinhala, font 1.3, dark | DONE (main screens) | no overflow in the log; Tamil not clicked through |
| C6 | `Env.saloraWebUrl` = https://sribeessalora.netlify.app | DONE | |
| C7 | v1.1.0+2, changelog | DONE | |

## Phase 10 - Release 1.1.0 last fixes (2026-12-02/03, branch `feat/final-parity-dec2`, web `c7fe7d7`, v1.1.0+3)
Emulator: Pixel 6a API 37 (debug + release APK) against the LIVE backend.

| # | Item | Status | Notes |
|---|---|---|---|
| D1 | CI: Flutter pinned 3.47.5, `analyze --no-fatal-infos` | DONE | on `chore/release-setup` (PR #1) and merged into this branch |
| D2 | Dashboard % change vs previous period | DONE + live | server sends `*_change_pct` for every period; phone fallback tested (19 tests); Today on the emulator: +196% / +100% / +200% / +100%, same as the API |
| D3 | Shared Web stuck on the skeleton | DONE + emulator | cause: Riverpod 3 auto-retry hid every error; retry off app-wide. Offline -> error + Retry; Copy link works |
| D4 | App shrinks with black borders | DONE + emulator | Android 16 predictive back-to-home on the Dashboard; shell handles back now (press back again to exit) |
| D4b | Light strip under the bottom nav on Android 14 | DONE + emulator (API 34) | system nav bar transparent |
| D5 | Slow server hint + global search per group + 60 s cache | DONE + emulator | widget test for the hint; search by phone shows appointment, customer and web order #ORD-001 |
| D6 | Web Orders actions live test | WAITING | needs the 2 order numbers + which store (the QA salon has only ORD-001 Completed) |
| D7 | Forgot password end-to-end with a real inbox | DONE + live (2026-12-03) | QA Test Salon Dec2 owner: code from the inbox, new password logs in, old one 401, success SnackBar |
| D8 | Tamil pass (360x640, font 1.3, light + dark) | DONE + emulator (release APK) | Dashboard, Appointments, POS, Products, Customers, Web Orders, Settings, More, search, login, biometric dialog; fixes listed in DECISIONS 2026-12-03 |
| D10 | Phone checklist | DONE | `docs/PHONE_CHECKLIST.md` |
| D9 | v1.1.0+3, changelog | DONE | |
- [ ] Migrate off deprecated `material.dart` (to `material_ui`) when we upgrade Flutter (CI is pinned to 3.47.5 until then).

## Phase 10 - Release 1.1.0 final (2026-12-03, branch `release/1.1.0-final`, v1.1.0+4)
Emulators: Pixel 6a API 37 and API 34 (20:9), release APK, live backend. Details: `docs/TEST_REPORT_2026-12-03.md`.

| # | Item | Status | Notes |
|---|---|---|---|
| E1 | Web Orders live test (Ready → Checkout → Print; Cancel → refused) | WAITING | store entries were bookings (APT-020/021, shown in the app); needs 2 real ORD numbers |
| E2 | Search "ORD-001" no phone match | DONE + emulator | `Phone.isPhoneQuery` (>= 6 digits, no letters), unit tests |
| E3 | Forgot password end-to-end | DONE + live | see D7 above |
| E4 | Chart title + chip layout | DONE + emulator | `TitleChipLayout`, widget tests en/si/ta, scale 1.3 |
| E5 | Black bars / letterboxing | DONE + emulator | manifest + cutout; never letterboxed on API 34/37 in any test; phone settings in PHONE_CHECKLIST |
| E6 | Tamil nav labels glued | DONE + emulator | `nav*Short` keys, widget test at 360 dp / 1.3 |
| E7 | FAB covers last card; customer card wrapping; dropdown widths; login e-mail field | DONE + emulator | |
| E8 | Double-booking check (web rule) | DONE | unit tests; not tried live |
| E9 | `/auth/me` refresh after start | DONE | |
| E10 | Clean repo: README, CONTRIBUTING, LICENSE, docs index, templates, CODEOWNERS, Dependabot, CI format + coverage | DONE | |
| E11 | Performance: measure + fix (`docs/PERFORMANCE.md`) | DONE | arm64 APK 24.7 MB; Dashboard raster p99 361 → 58 ms |
| E12 | Security hardening (`docs/SECURITY.md`) | DONE | dependency upgrades postponed (reverted) |
| E13 | 0 untranslated si/ta, 48 unused ARB keys removed | DONE | |
| E14 | v1.1.0+4, CHANGELOG | DONE | |
- [x] Apply the postponed patch/minor dependency upgrades: go_router 18.2.0, local_auth_android 2.3.2 done in 1.1.2; sqlite3 3.9.x + native toolchain still later (release build hung in 1.1.1).
- [ ] Measure frame times on a real phone (`flutter run --profile` + DevTools); emulator raster times are not representative.

## Phase 11 - Release 1.1.2 (2026-12-09, branch `release/1.1.2`, v1.1.2+6)
Developer feedback, polish, Play-ready signed build. Details: `docs/TEST_REPORT_2026-12-09_1.1.2.md`, `docs/HANDOVER_1.1.2.md`.

- [x] 1a/1b Dashboard cards: no trend ring, no Total Count, no Appointment rate; same height in en/si/ta.
- [x] 1c Bottom nav 4 items, no "More"; drawer has every page + profile header; Back closes the drawer.
- [x] Part 2 polish: tokens, content-shaped skeletons, fades, splash, themed icon, haptics, tabular figures, a11y labels (`docs/UI_POLISH.md`).
- [x] Part 3 performance: cold start 1.30 s on API 34; build p99 ≤ 5.3 ms (`docs/PERFORMANCE.md`).
- [x] Part 4 security: root warning, refresh body never logged, deps, secret scan (`docs/SECURITY.md` 19-27).
- [x] Part 5 build: targetSdk 36, 16 KB, version 1.1.2+6, signed AAB + APKs, permissions audit, handover doc.
- [x] Part 5 "Delete my account" UI (password confirm) - live once the backend endpoint exists.
- [x] Part 5b QA: 222 tests, e2e flow, owner + staff on the emulator, monkey, logcat.
- [ ] [H] Owner: send BACKEND_QUESTIONS Part 11 (account deletion endpoint, void INV-2026-0013, keep the test salon).
- [ ] Live end-to-end test of account deletion with a throwaway account (after the endpoint exists).
- [ ] Re-test on API 37 / a real Android 16+ phone (API 37 emulator image unstable on 2026-12-09).

## Phase 12 - Release 1.2.0 (2026-12-10, branch `release/1.2.0`, v1.2.0+7)
Offline POS, printer, refunds, push + crash reports. Details: `docs/TEST_REPORT_2026-12-10_1.2.0.md`, `docs/HANDOVER_1.2.0.md`.
- [x] Offline checkout + new customers offline, SyncEngine, Offline bills screen, logout guard.
- [x] Offline read of Customers, Staff, Products, Services, Appointments, Ledger.
- [x] Offline test day (QA Test Salon Dec2) + "It is on the server" confirm dialog with amount and time.
- [x] Bluetooth printer 58 / 80 mm, text + picture (Sinhala / Tamil) mode, auto print, preview.
- [x] Refunds UI + rules (behind a flag until the backend answers).
- [x] FCM + Crashlytics code (off until google-services.json).
- [ ] [H] Owner: add google-services.json (docs/FIREBASE_SETUP.md), then test push + a test crash.
- [ ] [H] Test the printer with a real 58 mm and 80 mm Bluetooth printer (Sinhala receipt).
- [ ] [H] Backend: idempotency (Part 12 A1), refunds (Part 12 B), push events (Part 12 C).
