# Decisions log

Short, dated list of important decisions and WHY. Add one line here every time we decide something new.
Format: `- YYYY-MM-DD — decision. Why: reason.`

## Project and workflow
- 2026-11-28 — One app hosts every POS type as a plug-in module (`PosModule` + `module_registry`). Why: the company runs 8–9 POS types; a new type must not need a rewrite.
- 2026-11-28 — Stack fixed: Riverpod, go_router, Dio (single ApiClient), freezed, drift, secure storage, gen-l10n. Why: one consistent way of working for a beginner owner. New packages need approval.
- 2026-11-28 — Owner is a beginner: explain in simple words; WORKFLOW.md says Sinhala script for explanations. Why: owner must understand every step.
- 2026-11-29 — Work faster and more independently; ask only for new packages, deleting data, plan/design changes or real doubts. Why: the APK is needed soon (~85–90% done).
- 2026-11-30 — Commit and push to `main` only (no feature branches) for now. Why: single developer, speed; owner asked for it (overrides the old "branch per task" rule).
- 2026-11-30 — Format only the files we changed, never the whole project. Why: avoids huge noisy diffs.
- 2026-11-30 — Every task ends with: ROADMAP tick, DECISIONS / BACKEND_QUESTIONS update if needed, commit, push. Why: the docs are the project's memory.

## Product and UI
- 2026-11-28 — Dev-only tools (fake sign-in, widget gallery) are hidden behind `--dart-define=DEV_TOOLS=true` and only in debug builds (`Env.devTools`). Why: release builds must never show test tools.
- 2026-11-28 — Offline checkout must work (save to drift + outbox, sync later with a client UUID). The Figma "Checkout unavailable offline" screen is NOT followed. Why: salons lose internet; sales must not stop.
- 2026-11-29 — Splash (animated) → first-run language picker → login; language is loaded before the first frame; no language switcher on the login screen (it lives in More). Why: clean first impression, no flicker.
- 2026-11-29 — ~~Bottom-nav label "Bookings"~~ — REPLACED on 2026-11-30, see the "same words as the web" line below.
- 2026-11-30 — Use the exact same words as the web app everywhere (Appointments, Services, Customers, Staff, Products, Ledger, Income, Expenses, Settings, Packages, Logout, POS Terminal, Summary, Revenues, Sold Products, Total Count, Orders Based on Services / Products, Last 7 Days ...). "Bookings" is gone. Long labels are fixed with layout (fewer tabs, 12 sp single-line labels), never by renaming. si/ta translate the same meaning. Why: staff use web and mobile side by side.
- 2026-11-29 — Launcher icon built from the brand logo on the brand background. Why: matches the web brand.
- 2026-11-30 — Dashboard follows the web layout: header + period chip, 2×2 gradient cards, two bar charts (each with its own chip), progress lists, payment types. Why: users know the web screen.
- 2026-11-30 — The last summary card spans the full width when the card count is odd. Why: no empty hole in the grid.
- 2026-11-30 — Every main tab uses one `AppHeaderBar` (title + muted subtitle + actions). Why: consistent look.
- 2026-11-30 — Placeholder tabs show icon + "Coming soon" only, no user email. Why: looked like a debug screen.
- 2026-11-30 — Text always in ARB (en/si/ta); Sinhala/Tamil run 15–20% wider, so no fixed text heights. Why: three languages are supported.

## Data and API
- 2026-11-30 — Show ONLY real backend data. Never copy web fake or hardcoded values (fake "+100%", gauge targets 50000 / 20, invented revenue ×2500 / ×3500, payment count 1) or web fallbacks that fake success (fake invoices, fake "upgrade sent"). On failure show the error. Why: wrong numbers in a POS destroy trust.
- 2026-11-30 — ~~Ring only on Bookings~~ — REPLACED by the honest ring formulas below (same day).
- 2026-11-30 — ~~Calculated previous-period rings~~ — REPLACED 2026-11-30 (see next lines). Old text: Summary ring % (never the web's fake targets 50000 / 20): **Appointments** = backend `appointment_rate`. **Revenues, Customers, Sold Products** = `round(current / previous * 100)` capped at 100, where `previous` = the same summary field for the SAME number of days right before the chosen range (Today → yesterday; This Week/Month/Year so far → same count of days before the start; Last 7/30 Days → the 7/30 days before). The previous range is read with `from`/`to`. If both are 0 → no ring; if previous is 0 and current > 0 → 100. 100% = same or higher than before. Long-press on the ring explains it. If the previous call fails the rings are hidden, the cards still show. Why: only real backend data, but still the % ring the web design has.
- 2026-12-02 — UPDATE to the next line: % rings are back on all 4 cards because the change % is now exact. Ring fill = `min(|change %|, 100)` with an up/down arrow inside; the signed pill (+18% / −5%, green ≥ 0, red < 0) + "vs yesterday / last week / last month / last year / previous 7 or 30 days" sit under the value. Source = server `*_change_pct`; if a field is missing the phone computes it from the same number of days right before (`previousRange`, pure + tested). Previous 0 → "New" (no ring); both 0 → 0%. `appointment_rate` moved to a text line on the Appointments card and is never used as the change. Why: web `c7fe7d7` shows the change; only exact numbers are drawn.
- 2026-11-30 — % rings: shown ONLY when exactly calculable from real backend data. Today that is only **Appointments = backend `appointment_rate`**. Revenues / Customers / Sold Products rings are REMOVED (the "this period ÷ previous period, capped at 100" value was not an exact percentage; a ring cannot show >100%, so it faked "100%"). They come back only when the backend sends a real percent (asked in BACKEND_QUESTIONS #9). Why: never show a made-up number in a POS.
- 2026-11-30 — Premium look: floating rounded bottom nav (selected tab = rose gradient pill with label, others icon-only, haptic tick), header bar with subtle gradient + rounded bottom + plum-tinted shadow, cards with soft shadow, primary button with rose gradient + glow, rounded dialogs/sheets, floating plum snackbars, fade-forward page transitions. Brand colours unchanged (plum/rose). Shadow + gradient tokens live in `app_colors.dart` (`AppShadows`, `AppColors.gradient*`). Why: modern 3D feel requested by the owner.
- 2026-11-30 — "This Week" is assumed to start on Monday when we calculate the previous range. Why: the backend does not say; asked in BACKEND_QUESTIONS.
- 2026-11-30 — "Total Count" on Revenues = backend `payments` (same as the web); on the other cards = the card's own number (same as the web). Why: match the web; `payments` may really be money, asked in BACKEND_QUESTIONS.
- 2026-11-30 — Dashboard cards are exactly 4 (Revenues blue, Appointments orange, Customers green, Sold Products red) like the web; the old "Cancelled" card was removed. Chart cards show "Total: N bookings / sales" (sum of the real chart points).
- 2026-11-30 — `docs/WEB_REFERENCE.md` is the reference for features and API (facts from the web app). Do not open the web repo. Why: saves tokens, keeps one source of truth.
- 2026-11-30 — Dashboard filters: summary chip = Today / This week / This month / This year; chart chips = Last 7 days (default) / Last 30 days. Ranges the backend has no name for are sent as `from`/`to` (YYYY-MM-DD) like the web. Not yet tested on the live API. Why: matches the web; backend confirmation asked in BACKEND_QUESTIONS.
- 2026-11-30 — Each dashboard section has its own provider and its own loading / empty / error state. Why: one failing chart must not break the screen.
- 2026-11-30 — Payment type names shown from the raw backend key, capitalised, until the backend lists the keys. Why: no translation list exists yet.
- 2026-11-30 — Tax is always 0 at checkout (same as the web) until the backend answers. Why: the web ignores the tax setting; unknown if the backend applies tax.
- 2026-11-30 — Ledger = Income, Expenses, Transactions under `viewFinancialLedger`; there is NO "Reports" module. Why: the web has none.

- 2026-11-30 — Header (`ShellHeaderBar`) on every main page: menu button, title, search, notification bell, POS Terminal button, profile avatar with initials (name + role next to it only on wide screens; tap = profile page). Search and bell show "Coming soon" until built. Why: same header as the web, adapted for phones.
- 2026-11-30 — Side drawer like the web sidebar (logo, Dashboard, Appointments, Services, Customers, Staff, Products, Ledger > Income/Expenses, date + live time, Settings, Packages, Logout). Rows come from `PosModule.drawerItems` / `drawerFooterItems` and are hidden by permission; unbuilt pages open "Coming soon". Why: new POS types bring their own menu; staff never see pages they cannot open.
- 2026-11-30 — Bottom nav has the 4 main screens only (Dashboard, Appointments, POS Terminal, Customers); the "More" tab is gone (profile = avatar, language/logout stay on the profile page, everything else = drawer). On drawer-only pages no tab looks selected. Why: 5 tabs made "Appointments" wrap; fixed by layout, not by renaming.
- 2026-11-30 — `Session.roleName` keeps the raw backend role text for display only; permissions still come from the permissions map. Why: show "Admin / Salon manager" like the web without role checks in screens.

## Roles and permissions
- 2026-11-29 — Users are owner OR staff; every nav item, route and sensitive button is gated by `can('<permission>')`. Why: staff must never see owner-only data.
- 2026-11-30 — Full access (owner) only for roles `admin, owner, salon_admin, salon_manager, superuser` (exact match, case-insensitive) or the backend `is_superuser` flag. Everyone else uses the login `permissions` map; a missing map means no access. Why: same rule as the web; the old loose `contains` check could grant access to look-alike roles.
- 2026-11-30 — Roles and permissions are data (from the backend), not hard-coded per screen. Why: salons can create custom roles.

## Open decisions (waiting for the backend)
- Exact owner role value, full permission key list, tax handling, `from`/`to` support, server-side pagination, settings stored only in the browser. See `docs/BACKEND_QUESTIONS.md`.

- 2026-11-30: UI simplified. Flat bottom nav (`AppNavBar`, icon+label, top divider, plum selected + rose line), flat white app bar with divider, solid rose buttons, only a faint card shadow. Removed gradientRose/Plum/Header, raised/button shadows and the floating pill. Why: owner wants clean, simple, professional, no 3D/glow.

- 2026-11-30: Security pass. HTTPS-only base URL (http only in debug), `allowBackup=false`, cleartext off, DEV tools impossible in release, logout wipes the local DB, `Validators` helper, release signing via `key.properties` + R8 + `--obfuscate`. Removed unused packages `cupertino_icons`, `riverpod_annotation`, `riverpod_generator`. See docs/SECURITY.md.

- 2026-11-30: Phase 7 built. Every list screen uses the shared kit (`PagedNotifier` + `PagedListView`, `core/data/paged.dart`, `core/widgets/lists/`): server-side `page`/`page_size`/`search`, skeleton, empty, error + retry, pull-to-refresh, load-more. If the server ignores `page` and repeats rows, load-more stops (no duplicates).
- 2026-11-30: JSON is read with tolerant readers (`J` in `core/data/json_read.dart`, snake_case AND camelCase) because many responses are untyped in OpenAPI and no test login was available. Models are plain Dart classes, not freezed, to keep builds fast. TO DO: live check, then tighten.
- 2026-11-30: Repository = one concrete class per feature in `data/` (no separate interface). Swapping the backend means overriding its provider. Shared pickers live in `modules/salon/shared/catalog_providers.dart`.
- 2026-11-30: Detail and form pages open with `pushPage` (root navigator, no bottom nav). Tab roots stay go_router routes.
- 2026-11-30: Finer permissions (`createAppointments`, `editCancelAppointments`, `manageCustomers`, `manageInventory`, `applyDiscounts`) ARE checked in the app (the web ignores them). Owner passes everything. Screens: services need `manageServices`, staff + settings `manageStaff`, ledger `viewFinancialLedger`.
- 2026-11-30: POS Terminal is ONLINE only for now; offline shows the real network error (no fake invoice). Discount = absolute Rs. amount, full payment required, tax always 0 (web rules). Receipt = in-app page + text share + WhatsApp `wa.me` link.
- 2026-11-30: Package upgrade shows the real error on failure (the web fakes success). Notifications can only be marked read (no delete endpoint). Header search icon removed (each list has its own search).
- 2026-11-30: Profile: business list from `/auth/me` memberships, switch via `/auth/switch-salon` wipes the local DB first. Editing own name/phone has no endpoint (asked).
- 2026-11-30: LIVE check done with a test login (login never stored). Shapes match the tolerant parsers; fixed customer history camelCase keys. Details in API.md "LIVE check" and BACKEND_QUESTIONS Part 3.
- 2026-11-30: Live server returns 500 on POST /auth/refresh with a valid token. App now treats a 5xx refresh as 'session expired' (back to login) instead of hanging. Asked backend (Part 3, item 0).
- 2026-11-30: Fresh sign-in always goes to the home tab (router listens for null -> session). Transactions removed from the drawer (the web hides it too; route kept). Dashboard Top Services/Products/Payment types have their own period chip (default 30 days, top 5) like the web. POS Terminal can pick an open appointment and has 5/10/15% discount shortcuts. Products: tap opens a detail sheet for everyone (actions only for managers). Settings: weekly business hours + currency/time zone.
- 2026-11-30: Web vs mobile compare pass: stat boxes always fit (3 in a row, 4 as 2x2), appointments get Today/Total/Upcoming/Cancelled boxes + phone, services show category labels + Popular + description, staff roles Title Case + email, customers show last visit + '1 visit', income shows sale id + description, expense categories Title Case, bell shows unread badge (PosModule.unreadBadge).
- 2026-11-30: POS "needs internet" banner now shows only when offline (it was always visible). Notifications screen has All / Unread tabs like the web. Services and Products screens show the server stat boxes (`services/stats`, `products/stats`). Settings has a Shared web page (`settings/shared-web` GET/PATCH, publish/unpublish) - live-checked.
- 2026-11-30: App bar and bottom nav are both plum (same as the web sidebar), white icons/text. Auto logout after 15 min without a touch or in background (`core/auth/idle_logout.dart`, like the web policy; constant `idleLogoutAfter`). POS Terminal lists products/services inline with tabs, search and Add buttons (like the web) instead of a bottom sheet. Package button says "Switch to this plan".
- 2026-11-30: Biometric login added (package `local_auth`, owner approved). Only an on/off flag is stored; password never; the session = refresh token already in secure storage. First password login asks "Enable biometric login?" once; Profile has the switch. When on, app start and 15 min idle LOCK the app (`/unlock`) instead of logging out; "Use password" = logout. Logout clears the flag. Phones without enrolled biometrics never see it. Android: `FlutterFragmentActivity`, AppCompat launch theme, `USE_BIOMETRIC`.
- 2026-11-30: Login / app start always lands on the Dashboard (open to every logged-in user, router rule + `go('/')`); Profile is never the first page. Login controller no longer writes state after it was disposed (log error fixed).
- 2026-11-30: Notification bell polls every 45 s like the web (`notificationPollEvery`).
- 2026-11-30: Invoice PDF shared from the receipt via `share_plus` (file in the temp folder). Web parity gaps and the extra-features list live in ROADMAP Phase 9; items that need a new package or a backend answer were NOT built.

## Web parity Dec 2026 (2026-12-01)
- 2026-12-01: Branch `feat/web-parity-dec`, one commit per item, no push until the owner says OK (this task only; overrides "commit to main").
- 2026-12-01: New package `image_picker` (logo upload) approved. Firebase / FCM NOT added for now. Why: needs a Firebase project, `google-services.json` and a backend answer.
- 2026-12-01: Staff "Login & Shift Policies" are saved on the phone only (secure storage) and say so on screen. Why: the web keeps them in the browser and enforces nothing.
- 2026-12-01: Biometric switch lives on Profile AND on Settings > Security (same state). Settings route is open to every user; the web cards inside need `manageStaff`, Security needs nothing.
- 2026-12-01: Plan gating copies the web keyword rules exactly (`plan_access.dart`). While the plan is loading or the call fails nothing is locked; no active plan = only Dashboard (and Settings / Packages) stay open. Gating applies to owners too (same as the web).
- 2026-12-01: Notification `link` (web path) is mapped to an app route; unknown links show no "View".
- 2026-12-01: Receipt uses Layout Settings: PDF gets `template`, the on-screen / shared text gets header, footer, logo and compact rows. Why: the backend renders the PDF.
- 2026-12-01: A release-safe `ErrorWidget.builder` shows a friendly card instead of the grey / blank error box (debug keeps the red screen).
- 2026-12-01: Idle lock time is a device setting (5 / 15 / 30 / 60 min, default 15).
- 2026-12-01: After `flutter pub add` / `pub get` run `flutter gen-l10n` (generated l10n files are tracked in git and pub get removed them once).

## Master fix Dec 1 (branch `feat/master-fix-dec1`)
- 2026-12-01: Release builds use `tool/build_apk.ps1` / `.sh` with `--dart-define-from-file=env/prod.json` (gitignored; `env/prod.example.json` committed). Why: an APK built without API_BASE_URL opened on "API_BASE_URL is missing".
- 2026-12-01: The main AndroidManifest declares INTERNET and ACCESS_NETWORK_STATE; connect timeout 30s; a timeout says "server is slow", not "No internet". Why: release builds had no internet permission, and the Azure cold start takes over 15s.
- 2026-12-01: Theme buttons never use `Size.fromHeight` (infinite width). Why: it broke the POS Terminal layout (blank page). Widget tests now use the real `AppTheme`.
- 2026-12-01: POS Terminal = one scrolling column + sticky Grand Total / Complete bar, web sections (walk-in + Load Appointment, Retail Products / Extra Services, SKU search, category chips, cart, Customer Details, Billing Breakdown, Payments, Reset POS). Catalog shows 20 items + "Show more" (no nested scroll).
- 2026-12-01: Router redirect builds permissions + module from the session read inside the redirect (not `permissionsProvider`). Why: a stale value made "home" = Profile after login / start.
- 2026-12-01: Dark mode: neutral / status colour tokens are getters that follow the theme; `PaletteScope` switches the palette and rebuilds all widgets once. Appearance (Light / Dark / System, default System) is a device setting. Why: no rewrite of 50+ screens, and `const` widgets also update.
- 2026-12-01: Bottom nav = Dashboard, Appt, POS, Products, More (web C15; POS kept as a tab, owner answer 6A). More = sheet with the other pages + Logout.
- 2026-12-01: Errors show the backend's own reason for every 4xx (incl. 403 "Plan limit reached"); 5xx says "server problem (error N)". Why: the spec asks to show backend errors; the generic text hid real causes.
- 2026-12-01: Biometric: every `local_auth` error = "not verified" (it throws `LocalAuthException` now); "Use password" always enabled; idle clock restarts on unlock / sign-in. Session that cannot be renewed → login with "Your session has expired".
- 2026-12-01: Settings currency / time zone are sent as codes (`LKR`, `Asia/Colombo`, what the live server stores) and shown with the web labels. Logo: PNG/JPG/WEBP/GIF only (server rejects SVG).
- 2026-12-01: Forgot password built (initiate → 6-digit code with resend cooldown → new password). ~~"Create a salon account" opens the web registration page~~ - REPLACED 2026-12-02 by in-app registration (web page only on 404/405).
- 2026-12-01: Release APK for this hand-over is signed with the debug key (owner answer 4A). Play Store needs a real keystore later.

- 2026-12-01: Lock only with a valid saved login. At start-up the session AND refresh token must both exist, otherwise all stored data (incl. the biometric flag) is wiped and Login shows. A fresh password login resets the biometric flag, so the user must turn it on again. allowBackup stays false; logout already clears the flag.
- 2026-12-01: Release builds default API_BASE_URL to the live Azure URL when no dart-define is given (Android Studio / plain `flutter build apk` now work). Debug builds still have no default. A dart-define always wins.
- 2026-12-02: v1.0.0 tagged on main. Release APK is signed with the upload keystore outside the repo (C:\Users\New\keys\salora-upload.jks) via android/key.properties (gitignored); without it the build falls back to the debug key. CI (GitHub Actions) runs analyze, test and a release APK build on PRs and pushes to main; its APK is debug-signed.

## Final parity Dec 2 (branch `feat/final-parity-dec2`)
- 2026-12-02: Owner rules for this task: one branch from `origin/chore/release-setup` (not merged yet), one commit per item, no stop between items. Offline checkout, Bluetooth printer, FCM and refunds are for the next release.
- 2026-12-02: Password minimum is 6 everywhere (login, register, reset, staff login) via `Validators.minPasswordLength`. Why: same as the web and the server schema.
- 2026-12-02: Every password field uses `AppPasswordField` (eye icon, translated tooltip, autofill hints). OTP codes use `OtpCodeField` (6 boxes over one real field, so paste and SMS autofill work).
- 2026-12-02: In-app registration lives in `lib/platform/auth/register/` (POS-type neutral; the module's `registrationFields` are added to step 3). The session is saved when "Launch POS Dashboard" is tapped; if `register/complete` sends no refresh token the app logs in once with the same e-mail + password to get one.
- 2026-12-02: Calls that send an OTP e-mail (initiate, resend, register complete) wait up to 90 s. Why: the live server took 16-40 s and the app timed out at 30 s.
- 2026-12-02: District list = all 25 districts of Sri Lanka (the web file has 18). Terms text only, no link (owner).
- 2026-12-02: `Env.saloraWebUrl` default = https://sribeessalora.netlify.app (owner). Version 1.1.0+2.
- 2026-12-02: Sri Lankan phone rules (`core/utils/phone.dart`, `AppPhoneField`) on register, appointment, customer, staff and POS forms; numbers are sent as the normalized `0XXXXXXXXX` key; stored numbers are normalized when a form opens.
- 2026-12-02: Web Orders = feature `orders/`, drawer + More after Products, permission `viewProducts`, plan keyword `web order`. Status changes are optimistic and roll back on error. Stat cards use the server `total` per status (exact).
- 2026-12-02: Order checkout opens the POS Terminal as a pushed page (back = Web Orders) with the order items, customer, notes `Web Order #N - notes`, and sends `order_id` + `customer_id`.
- 2026-12-02: Customers are merged by phone on the phone (web B5): up to 500 records (5 pages of 100); search / gender / sort run on the merged list; stat cards use the merged list.
- 2026-12-02: Appointment "search by" narrows the server results on the phone; staff filter = server `staff_id`. Calendar = month grid (Sunday first) with the same filters, max 3 pages of 100 per month.
- 2026-12-02: Global search = header icon from `PosModule.globalSearch` (platform never imports the module). Groups are permission- and plan-gated; one failing group never hides the others.
- 2026-12-02: Salon data clean-up: `sessionScopeProvider` (user + business) rebuilds the API client, so every repository and data provider of the old salon is rebuilt; sign-in also wipes the local DB. Language and theme stay.
- 2026-12-02: General Settings shows the phone's language and changes it only when the user edits that field.
- 2026-12-02: New colour tokens `AppColors.info / infoBg` (blue, light + dark) for "Ready for Pickup"; `StatusKind.info`.
- 2026-12-02: Placing a test web order on the live public store was blocked by the assistant's safety check; Mark Ready / Cancel / order Checkout wait for a real Pending order.

## Release 1.1.0 last fixes (2026-12-02 evening)
- 2026-12-02: CI pins Flutter 3.47.5 (= the developer PC) and runs `flutter analyze --no-fatal-infos`. Why: `channel: stable` pulled a newer Flutter whose new deprecation infos failed CI. Migrating off deprecated `material.dart` waits for a Flutter upgrade (ROADMAP).
- 2026-12-02: Riverpod automatic retry is OFF app-wide (`ProviderScope(retry: noAutoRetry)`). Why: Riverpod 3 retries a failed provider forever and keeps it in `loading`, so `AsyncValue.when` never showed the error. Settings > Shared Web (and any page whose first load failed) stayed on the skeleton forever. Proven with a widget test; every screen already has its own Retry.
- 2026-12-02: Shared Web shows the public store link in its own card with "Copy link" and "View" buttons; for a draft page the link shows with "works after you publish".
- 2026-12-02: The "app shrinks with black borders" glitch = Android 16's predictive back-to-home animation (targetSdk 36), seen when a back swipe starts on the Dashboard (the app then closed). Proof: screenshot mid-swipe on the Pixel 6a API 37 emulator. Fix: `HomeShell` handles back itself (`PopScope`): other tab → Dashboard; on Dashboard "Press back again to exit" within 2 s. While the app handles back, Android does not draw that animation. Also `SystemChrome.setEnabledSystemUIMode(edgeToEdge)` at start-up so phones below Android 15 look the same. No layout wrapper / scale transition was involved.
- 2026-12-03: `SlowServerHint` (core widget) shows "Server is slow, please wait…" after 8 s while a call runs (forgot password, register, global search); buttons stay disabled while busy (no double submit).
- 2026-12-03: Global search = one provider per group (`searchGroupProvider`), so each group shows as soon as it arrives; a failed group shows its error, the others still show. The four full lists (appointments, customers, products, services; first 100) are kept for 60 s (`searchCacheFor`) and filtered on the phone per keystroke; failures are not cached. Web orders are still searched on the server.
- 2026-12-03: Long text never shows "…" or breaks inside a word (Tamil pass, 360x640 dp, font 1.3): header titles, nav labels, Total Count pill, narrow filter dropdowns (`fittedSelected`) and one-word stat labels shrink to fit; `ListRowCard` trailing is at most 40% of the row; `ChartCard` puts the chip under the title when the title needs more than ~55% of the width (so English on phones also shows the chip below). Tamil uses "செக்அவுட்" (not English "Checkout").
- 2026-12-03: The system navigation bar is transparent in every overlay style (edge-to-edge on all Android versions); the bottom nav sets light system icons. Why: Android 14 painted a light strip under the plum nav (checked on a new API 34 emulator, `Pixel_API34_QA`).
- 2026-12-03: Owner phone checklist lives in `docs/PHONE_CHECKLIST.md`.

## Release 1.1.0 final (branch `release/1.1.0-final`, 2026-12-03)
- 2026-12-03: Owner answers: 1A FLAG_SECURE on the lock screen only; 2A proprietary LICENSE; 3A `integration_test` + `flutter_driver` (Flutter SDK) for the smoke and frame-time tests; 4A delete the merged remote branches.
- 2026-12-03: Global search phone-matches only "phone-like" queries (>= 6 digits, nothing but digits / spaces / `+ - ( )`), so `ORD-001`, `INV-…`, `APT-…` never match a phone. Customers' plain substring match stays (typing "0771" still finds them).
- 2026-12-03: Chart card title + chip: `TitleChipLayout` measures the real chip; the title goes beside it only if it fits in 2 lines without breaking a word, else the chip goes under. Replaces the "title < 55 % of the width" guess.
- 2026-12-03: Bottom nav uses separate `nav*Short` ARB keys (one short word per tab, per language); the full words stay in the drawer / titles. Labels shrink inside equal slots, never ellipsis-glued.
- 2026-12-03: Letterboxing: app side = `resizeableActivity`, `android.max_aspect` 2.4, cutout `shortEdges`, full `configChanges`; language / theme never recreate the activity. Remaining black bars are the phone's per-app "full screen" setting (PHONE_CHECKLIST).
- 2026-12-03: Every list under a FAB ends with `AppSizes.fabClearance` (FAB 56 + margin 16 + 16).
- 2026-12-03: `AppTextField` limits input to 200 / 1000 (multi-line) characters by default.
- 2026-12-03: No certificate pinning (Azure rotates the certificate); HTTPS + system CAs only. Backup and device transfer excluded via `dataExtractionRules`.
- 2026-12-03: Release outputs = universal APK + arm64-v8a APK (WhatsApp) + AAB (Play); Dart symbols zipped per version to `%USERPROFILE%\keys\symbols`.
- 2026-12-03: Picker lists (active services / staff / sellable products) live in their feature, cached 2 min (`catalogCacheFor`) and dropped by that feature's list refresh and after a sale. Categories are not cached (edited from Settings).
- 2026-12-03: Non-critical start-up calls (notifications, platform config, `/auth/me` refresh) wait 3 s (`deferredStartProvider`); widget tests override it.
- 2026-12-03: The shell reads `/auth/me` once after start and updates role / permissions (owner edits apply without a new login); failures keep the saved session.
- 2026-12-03: Appointment form blocks a double booking of the same staff member (web rule; no service time = 45 min). If the day's list cannot be loaded the server decides.
- 2026-12-03: Font subsetting NOT done: needs `fonttools` on the PC, saves ~1 MB of a 23 MB arm64 APK and risks missing Sinhala / Tamil glyphs.
- 2026-12-03: `l10n.yaml` writes `build/untranslated_messages.json`; it must stay `{}` before a release.

## Login rate limit (branch `feat/login-rate-limit`, 2026-12-03)
- 2026-12-03: Server limits login to 5 wrong passwords = 5 min lock per e-mail + IP and 20 login requests / min per IP. New `ApiErrorType.rateLimited` = HTTP 429, or a 401 / 403 / 423 whose text says "too many / locked / lockout / rate limit". The wait is `Retry-After` (seconds or date), else "N minutes / seconds" in the text, else 5 min (lock text) or 1 min (plain 429); never more than 1 h.
- 2026-12-03: `LoginLock` (Riverpod, not autoDispose) keeps the lock end time and ticks every second from it, so a phone that slept shows the real time and leaving / re-opening Login keeps the lock. While locked: Sign in and the keyboard Done key are off, a red "Try again in m:ss minutes" (under a minute: seconds) replaces the error; when it ends the message disappears.
- 2026-12-03: Not live-tested: a fake e-mail never got locked (7 wrong tries = 401 each), and locking the real QA account was not worth it. The real lock text / status is unknown (BACKEND_QUESTIONS Part 9).

## Release 1.1.1 (branch `release/1.1.1`, 2026-12-03)
- 2026-12-03: Backend confirmed: the login lock (5 wrong passwords) and the rate limit (20 / min) both answer HTTP 429 (`HTTP_429_TOO_MANY_REQUESTS`) with NO `Retry-After` header. A 429 with no time in the header or the message now waits 5 minutes (`defaultRateLimitWait`), also for the plain rate limit. Why: owner decision, one simple rule.
- 2026-12-03: CI pins the NDK (`ndkVersion = "28.2.13676358"` = Flutter 3.47.5 default), caches `~/.gradle` and that NDK folder, and retries the release build once. Why: the first PR #5 build failed while the runner downloaded the NDK. Raise the NDK version in `build.gradle.kts` AND `ci.yml` together.
- 2026-12-03: Dependency upgrades retried after `flutter clean` + clearing `~/.gradle/caches`. KEPT: go_router 18.1.5, local_auth_android 2.3.1 (analyze, 205 tests and release build pass). REVERTED: the full `flutter pub upgrade` (sqlite3 3.9.2, code_assets 2.2.0, hooks 2.2.0, native_toolchain_c 0.19.6, record_use 1.1.1, material_ui 1.12.0, ...). Analyze and tests passed, but `flutter build apk --release` stopped making progress for 10+ minutes right after packing `libsqlite3.so` (Gradle daemon idle) and had to be killed. Try again one by one (sqlite3 first) in a later release.
- 2026-12-03: Web Orders live test (Mark Ready / Cancel / checkout with `order_id`) skipped again: the public store's "Add to in-store bag" button does nothing, so no ORD order can be created (web bug, reported to the web developer). Not an app problem.
- 2026-12-03: Live tests use only the QA account kept outside the repo; the `admin@gmail.com` account is never used or changed.
- 2026-12-03: CI actions moved to Node 24 versions (checkout v6, setup-java v5, cache v5, upload-artifact v6). Why: GitHub warned that Node 20 actions are deprecated. `subosito/flutter-action@v2` is a composite action (no Node), unchanged. Release 1.1.1 is tagged `v1.1.1` on main.

## Release 1.1.2 (branch `release/1.1.2`, 2026-12-09)
- 2026-12-09: Replies to the owner are in Sinhala script; code, commits and docs stay English (CLAUDE.md). Why: owner request.
- 2026-12-09: `applicationId` stays `lk.salora.pos` (owner confirmed with the company, answer 1a). It can never change after the first Play upload.
- 2026-12-09: Signing = our keystore is the Play **upload key**, with Play App Signing (answer 2a). The company keeps the Play app signing key; we never send the keystore or its passwords.
- 2026-12-09: Dashboard summary cards show only icon, title, value and the change pill + "vs ..." line. Removed the trend ring, the "Total Count" pill and the "Appointment rate" line (developer feedback: too complex). Every line is exactly one line high (text shrinks, never wraps), so all cards have the same height in en/si/ta.
- 2026-12-09: Bottom nav = the module tabs only (salon: Dashboard, Appointments, POS, Products). No "More" tab/sheet; every other page is in the ☰ drawer, which got the profile header (name + role -> Profile). Profile route renamed `/more` -> `/profile`.
- 2026-12-09: "Delete my account" in Profile: confirm dialog + password, then the server deletes and the app signs out (wipes tokens + local DB). The backend has no endpoint yet, so the app calls the proposed `DELETE /api/v1/auth/me {password}` behind `AccountDeletionRepository`; 404/405 = "not available yet" (never a fake success). Asked in BACKEND_QUESTIONS Part 11. The end-to-end test with a throwaway account waits for the endpoint (a throwaway account made now could not be deleted). Why: owner decision (no e-mail request).
- 2026-12-09: Root check = small Kotlin check in `DeviceIntegrity.kt` (su binaries, Magisk folders, test-keys), no package (answer 3a). Shows a one-time warning dialog on a rooted REAL phone and never blocks; emulators are only logged (our test images are often rooted). Trade-off: hidden roots (Magisk DenyList) are not caught, which is fine for a warning.
- 2026-12-09: Live QA uses ONLY a dedicated test salon. The login in `keys/qa_login.txt` turned out to be **Sribees Salon & Spa** (not a test salon): the integration test made one sale there (INV-2026-0013, Rs. 2,200, Conditioner) before this was noticed. Owner decision: do nothing more in Sribees; backend asked to void the invoice (BACKEND_QUESTIONS Part 11 #2). Before any live write, a script now checks the salon name.
- 2026-12-09: Mobile QA uses **QA Test Salon Dec2** only (owner login in `keys/qa_register.txt`, password reset today through the app) plus the low-permission staff user **QA Staff Customers** (`qa.staff.customers@example.com`, role `qa_customers_only` = only `viewCustomers`; login in `keys/qa_staff_login.txt`). `example.com` is a reserved domain, so no real inbox gets mail. Scripts check the salon name before any write.
- 2026-12-09: The shell's back handler closes an open drawer first (the "press again to exit" PopScope blocked the drawer's own back handling).
- 2026-12-09: A lonely last summary card - also when it is the only one - spans the full width (staff with one card had a half-width card); the skeleton follows the same rule.
- 2026-12-09: The API 37 (Android 17 preview) emulator was unstable (the system Settings app ANRs with the same monkey command; system hang; black screen after cold boot). Full QA ran on API 34; API 37 / a real Android 16+ phone stays on the re-test list.
- 2026-12-09: `gh` CLI is not installed on the PC: the owner opens / updates the PR in the browser from the pushed branch.

## Release 1.2.0 (branch `release/1.2.0`, started 2026-12-09)
- 2026-12-09: `v1.1.2` tagged on main `6a0027b` (owner answer Fa).
- 2026-12-09: Offline checkout is ON before the backend confirms idempotency (answer Ga): a sale is sent with `Idempotency-Key` + `client_created_at`; if the send times out the bill becomes "Check needed" and is NOT re-sent automatically (the owner checks the web, then "It is on the server" or "Send again"). Never lose a sale, no silent double bill.
- 2026-12-09: Offline scope: POS sale (walk-in or cached appointment; cash or card) and a NEW customer (name + phone). Web orders, bank / digital payments, edits and deletes need the internet; those buttons explain why offline.
- 2026-12-09: Stock conflict = accept the sale, mark "Synced with a note" (`stock_negative`); server total different from what was paid = `price_changed` note. Both shown in "Offline bills" until the owner taps OK.
- 2026-12-09: Logout / session expiry / business switch no longer delete unsent offline rows (they used to wipe the whole DB). Rows carry the user id; only that user's rows are sent with their token. Logout warns; only the owner (or staff with `deleteUnsentBills`) may log out before sending; the same permission deletes a never-accepted bill.
- 2026-12-09: Sync code that needs the module registry lives in `platform/sync/` (core must not import modules).
- 2026-12-09: Read-only offline lists = an offline copy of every business GET inside the one ApiClient (per business, cleared at logout), not a copy per model. Why: one place, no toJson for 7 models, also covers stats and detail pages. Limit: only pages / filters opened online before.
- 2026-12-09: Refunds built (full / partial by items, reason required, 7 days, cash or card, refund receipt, history on the bill) behind RefundRepository with the live amount endpoint + a fake for tests. The Refund button is OFF in releases (Env REFUNDS) until the backend answers Part 12 B (item refunds, stock back, ledger). Why: money - never ship a refund whose stock / ledger effect is unknown.
