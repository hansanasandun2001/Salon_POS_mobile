Always read docs/WORKFLOW.md first and follow it.

**At the start of every chat, read CLAUDE.md, WORKFLOW.md, DESIGN.md, ROADMAP.md, DECISIONS.md, API.md, WEB_REFERENCE.md and BACKEND_QUESTIONS.md before doing anything.** (This overrides "read only when the task needs it" below. Still never read the web repo, and read ARCHITECTURE.md / one Figma PNG only when the task needs them.)

# Salora POS Mobile — Claude Code rules

Flutter (Dart) Android app for the Salora POS SaaS backend. The company runs 8–9 POS types
(salon is the first). One app hosts every POS type as a plug-in "module".
Owner is a beginner developer: explain changes briefly in simple words. Reply in simple English
(or Singlish if the owner writes Singlish); use Sinhala script only when asked — it costs many more tokens.

## Read first (file guide)
- `docs/ARCHITECTURE.md` — folders, module system, data flow. Read before adding a feature or module.
- `docs/DECISIONS.md` — dated list of decisions and why. Add one line every time we decide something.
- `docs/BACKEND_QUESTIONS.md` — open questions for the backend team.
- `docs/ROADMAP.md` — phases and the task list. Tick a task `[x]` when it is done.
- `docs/DESIGN.md` — colors, font sizes, spacing, components, Figma flaws to avoid. Read before any UI task.
- `docs/design/*.png` — Figma screens; open only the ONE screen the task builds.
- `docs/WEB_REFERENCE.md` — read-only facts from the web app. Use it as the reference for features and API, but NEVER copy web
  fake/hardcoded values (fake "+100%" changes, gauge targets like 50000 / 20, invented revenues `×2500`) or web fallbacks that
  fake success (fake invoices, fake "upgrade sent"). Show only real backend data; on failure show the error.
- `docs/API.md` — backend endpoints we use. Do NOT open the web repo to find endpoints; ask the owner to add missing ones here.

## Future-proof (every task)
- Each feature lives in its own module/feature folder; never mix features. A new POS type = a new `modules/<type>/` folder + one line in `module_registry.dart`.
- API calls only behind repositories (Screen → Provider → Repository → ApiService / LocalDb). Swapping the backend or adding a cache must not touch screens.
- No hard-coded text, colors, roles, permission strings or URLs: use ARB, theme tokens, `Env`, and permission constants.
- Roles and permissions are data-driven (backend `permissions` map + `can()`), never `if (role == 'owner')` in screens.
- Design so later modules (inventory, ledger, packages, multi-branch, offline) can be added without rewriting existing code: small interfaces, no cross-module imports, shared code in `core/` or `platform/`.

## Token rules (Pro plan — keep usage low)
- Do ONE roadmap task per chat. Stop when it is done; the owner will `/clear`.
- Never read: `build/`, `.dart_tool/`, `android/.gradle/`, `ios/Pods/`, `*.g.dart`, `*.freezed.dart`, `pubspec.lock`, `.idea/`.
- Read only the files the task touches. Do not scan the whole `lib/`.
- No long explanations or summaries of unchanged code. Show the plan in ≤ 8 bullets, then edit.
- Ask before adding a new package.

## Stack (do not change without asking)
- Flutter stable, Dart null-safety, Android first (iOS later).
- State: `flutter_riverpod` (+ `riverpod_annotation` generators).
- Routing: `go_router`.
- HTTP: `dio` via the single client in `lib/core/network/api_client.dart` (auth header, refresh on 401, error mapping).
- Models: `freezed` + `json_serializable` (backend JSON is snake_case → use `@JsonKey` / `fieldRename: FieldRename.snake`).
- Secure tokens: `flutter_secure_storage`. Local DB + offline outbox: `drift` (SQLite). Network status: `connectivity_plus`. Ids: `uuid`.
- i18n: Flutter `gen-l10n`, ARB files `lib/l10n/app_en.arb`, `app_si.arb`, `app_ta.arb`. No hard-coded user-facing text.
- Charts: `fl_chart`. Share PDF/WhatsApp: `share_plus`, `url_launcher`.
- Config via `--dart-define=API_BASE_URL=...` (see `lib/core/config/env.dart`). Never hard-code URLs or secrets.

## Folder rules
```
lib/
  main.dart, app.dart
  core/        # app-wide plumbing: config, network, storage, router, theme, l10n, errors, widgets/
  platform/    # features shared by ALL POS types: auth, pos_picker, business_switcher, profile
  modules/
    pos_module.dart      # abstract PosModule contract
    module_registry.dart # list of all POS modules (the ONLY place a new POS is registered)
    salon/               # one folder per POS type
      salon_module.dart
      features/<feature>/{data,domain,presentation}/
```
- Each feature: `data/` (API service + DTO models + repository impl), `domain/` (entities, repository interface),
  `presentation/` (screens, widgets, providers).
- Code in `modules/salon/` must NOT import from another module. Shared code goes to `core/` or `platform/`.
- `core/` and `platform/` must NOT import from `modules/<type>/` (only via `PosModule` / registry).
- Reusable widgets → `lib/core/widgets/`. Screen-only widgets stay inside that feature's `presentation/widgets/`.
- File names `snake_case.dart`; classes `PascalCase`; one public widget per file.

## Coding rules
- Screens never call Dio directly: Screen → Provider → Repository → ApiService / LocalDb.
- Offline: checkout must work offline (save to drift + outbox, sync later with the client UUID as idempotency key).
  Other screens read from the local cache when offline and disable create/edit. See ARCHITECTURE.md §7.
- Permissions: users are owner OR staff. Gate every nav item, route and sensitive button with
  `can('<permission>')` / `PermissionGate`. Never assume owner. See ARCHITECTURE.md §6.1.
- Every API call returns typed models; handle loading / error / empty states with `AsyncValue.when`.
- Use theme tokens from `lib/core/theme/` (colors, spacing, text styles). No magic colors or sizes.
- Money: backend sends numbers; format with `lib/core/utils/money.dart` (LKR). Dates: `intl`.
- Keep widgets small (< ~150 lines); extract sub-widgets.
- Add `const` constructors where possible. No `print` — use `lib/core/utils/logger.dart`.

## Commands
- Get packages: `flutter pub get`
- Codegen: `dart run build_runner build --delete-conflicting-outputs`
- Run (emulator): `flutter run --dart-define=API_BASE_URL=https://<backend-host>`
- Analyze: `flutter analyze` — must be clean before a task is "done".
- Tests: `flutter test` (run only the test file you changed while fixing).
- Release APK: `flutter build apk --release --dart-define=API_BASE_URL=...`

## Definition of done (every task)
0. At the end of EVERY task: tick ROADMAP, add lines to DECISIONS.md, update BACKEND_QUESTIONS.md if anything changed, then commit and push.
1. `flutter analyze` has no errors. 2. The screen runs on the emulator (also check: as staff, and with internet off). 3. Text is in ARB files (en/si/ta).
4. Roadmap task ticked. 5. Tell the owner the git commit message to use (Conventional Commits, e.g. `feat(auth): login screen`).

## Git
- Branch per task: `feat/<short-name>`. Never push or force-push unless the owner asks.
- Never commit `.env`, keystores (`*.jks`, `key.properties`), or `google-services.json`.
