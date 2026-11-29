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
- 2026-11-30 — The ring % appears only on the Bookings card, from the backend `appointment_rate`. Why: it is the only real percentage the API sends.
- 2026-11-30 — `docs/WEB_REFERENCE.md` is the reference for features and API (facts from the web app). Do not open the web repo. Why: saves tokens, keeps one source of truth.
- 2026-11-30 — Dashboard filters: summary chip = Today / This week / This month / This year; chart chips = Last 7 days (default) / Last 30 days. Ranges the backend has no name for are sent as `from`/`to` (YYYY-MM-DD) like the web. Not yet tested on the live API. Why: matches the web; backend confirmation asked in BACKEND_QUESTIONS.
- 2026-11-30 — Each dashboard section has its own provider and its own loading / empty / error state. Why: one failing chart must not break the screen.
- 2026-11-30 — Payment type names shown from the raw backend key, capitalised, until the backend lists the keys. Why: no translation list exists yet.
- 2026-11-30 — Tax is always 0 at checkout (same as the web) until the backend answers. Why: the web ignores the tax setting; unknown if the backend applies tax.
- 2026-11-30 — Ledger = Income, Expenses, Transactions under `viewFinancialLedger`; there is NO "Reports" module. Why: the web has none.

## Roles and permissions
- 2026-11-29 — Users are owner OR staff; every nav item, route and sensitive button is gated by `can('<permission>')`. Why: staff must never see owner-only data.
- 2026-11-30 — Full access (owner) only for roles `admin, owner, salon_admin, salon_manager, superuser` (exact match, case-insensitive) or the backend `is_superuser` flag. Everyone else uses the login `permissions` map; a missing map means no access. Why: same rule as the web; the old loose `contains` check could grant access to look-alike roles.
- 2026-11-30 — Roles and permissions are data (from the backend), not hard-coded per screen. Why: salons can create custom roles.

## Open decisions (waiting for the backend)
- Exact owner role value, full permission key list, tax handling, `from`/`to` support, server-side pagination, settings stored only in the browser. See `docs/BACKEND_QUESTIONS.md`.
