# Security (release 1.1.0, checked 2026-12-03)

Status: ✅ done and tested · ⚠ done, needs owner / backend action · ❌ not done (reason)

## Checklist
| # | Area | What we do | Where | Status |
|---|---|---|---|---|
| 1 | Release build | Dart `--obfuscate --split-debug-info=build/debug-info`; R8 `isMinifyEnabled` + `isShrinkResources` with `proguard-android-optimize` + `proguard-rules.pro`; `--tree-shake-icons`. Same flags in CI. | `tool/build_apk.*`, `android/app/build.gradle.kts`, `.github/workflows/ci.yml` | ✅ |
| 2 | Debug symbols | Zipped per version **outside git** (`%USERPROFILE%\keys\symbols\salora-pos-<version>-debug-info.zip`, or `SALORA_SYMBOLS_DIR`), next to the keystore backup. Read a crash: `flutter symbolize -i <stack.txt> -d <unzipped>/app.android-arm64.symbols`. | `tool/build_apk.*` | ✅ |
| 3 | Signing | Upload keystore outside the repo (`C:\Users\New\keys\salora-upload.jks`) via git-ignored `android/key.properties`. Without it the build falls back to the debug key (testing only). `apksigner verify --print-certs` must show `CN=Salora POS`. | `build.gradle.kts` | ✅ |
| 4 | HTTPS only | `Env.isSafeBaseUrl` rejects `http://` in release (debug may use http). `network_security_config.xml`: cleartext off, system CAs only (no user-installed CAs). Debug build only: http to `10.0.2.2` / `localhost`. `usesCleartextTraffic="false"`. | `core/config/env.dart`, `res/xml/network_security_config.xml`, `src/debug/res/xml/...` | ✅ |
| 5 | Certificate pinning | **Not used, on purpose**: the backend runs on Azure App Service, whose TLS certificate is renewed and rotated by Microsoft without notice. A pinned app would stop working for every user on the day it rotates, and only a new APK could fix it. HTTPS + system CAs + no user CAs is the safe choice for now. Revisit if the backend moves to its own long-lived key (pin the public key, with a backup pin). | – | ✅ (decision) |
| 6 | Token storage | Access + refresh token, session and the biometric flag only in `flutter_secure_storage` (Android Keystore-backed). Nothing sensitive in drift (no offline data yet) and the app has no shared_preferences. Device settings (language, theme, idle time, staff policies) are stored with a `pref_` prefix and are not secrets. | `core/storage/secure_store.dart` | ✅ |
| 7 | Wipe | Logout **and** "session expired" (refresh rejected) call `signOut()`: tokens, session, biometric flag and the whole local DB are deleted. Sign-in / switch business also wipe the DB. Language and theme stay (phone settings). | `session_provider.dart`, `api_client.dart` | ✅ |
| 8 | Biometric | Only an on/off flag; tied to the stored session: at start-up the lock shows only when session AND refresh token exist, otherwise everything is wiped. A fresh password login resets the flag. | `core/auth/*`, `secure_store.dart` | ✅ |
| 9 | Backup | `allowBackup="false"`, `fullBackupContent="false"` and `dataExtractionRules` that exclude everything from cloud backup **and** Android 12+ device-to-device transfer (`allowBackup=false` alone does not stop device transfer). | `AndroidManifest.xml`, `res/xml/data_extraction_rules.xml` | ✅ |
| 10 | Manifest | Merged release manifest checked 2026-12-03. Permissions: INTERNET, ACCESS_NETWORK_STATE, USE_BIOMETRIC (+ USE_FINGERPRINT and the dynamic-receiver permission merged by local_auth / AndroidX); no storage, camera or location. Exported: only `MainActivity` (launcher, required) and AndroidX `ProfileInstallReceiver` (protected by the system `DUMP` permission). Everything else (url_launcher WebViewActivity, share / image_picker file providers, share receiver, startup provider) is `exported=false`. `resizeableActivity="true"`, no fixed orientation. | `AndroidManifest.xml` | ✅ |
| 11 | Screenshots | `FLAG_SECURE` on the lock screen only (owner decision 1A, 2026-12-03): no screenshot, screen recording or Recents preview of the locked app. Receipts can still be shared. | `MainActivity.kt`, `core/platform/secure_screen.dart` | ✅ |
| 12 | Logs | `AppLogger` is silent in release. In debug it logs only `METHOD /path` (never bodies, headers, tokens, query values such as phone numbers). No `print` / `debugPrint` outside the logger; no Dio `LogInterceptor`. | `core/utils/logger.dart`, `api_client.dart` | ✅ |
| 13 | Input | `Validators` (email, Sri Lankan phone, password ≥ 6, amounts) on every form; every `AppTextField` is limited to 200 characters (1000 multi-line) unless it sets its own `maxLength`; e-mail and search are trimmed; URLs built from user text use `Uri(queryParameters:)` / `Uri.encodeComponent` (WhatsApp, deep links). The server still validates. | `core/utils/validators.dart`, `core/widgets/app_text_field.dart` | ✅ |
| 14 | DEV tools | `Env.devTools = kDebugMode && DEV_TOOLS` → impossible in a release build. | `env.dart` | ✅ |
| 15 | Secrets in git | Scan 2026-12-03 of the **whole history** (gitleaks is not installed, so: every file ever added, grep of every added line for `storePassword`, `keyPassword`, `BEGIN ... PRIVATE KEY`, `password = '...'`, API keys, JWTs, and an exact search for the real QA passwords and the keystore password). **Nothing found**: no `.jks`, `key.properties`, `env/prod.json` or password was ever committed. Only placeholders (`storePassword=...` in docs) and a test fake (`password: 'secret'`). Nothing to rotate because of git. | – | ✅ |
| 16 | Dependencies | `flutter pub outdated` 2026-12-03: every direct dependency is on its latest major. Patch / minor updates (go_router 18.1.5, local_auth_android 2.3.1, sqlite3 3.9.2 and 10 transitive) were tried and **reverted** to ship the set that was tested all day (the build error seen then, `LocalAuthPlugin` not found, came back with the old versions too and was a stale Gradle cache fixed by `flutter clean`). Apply them at the start of the next release. Majors waiting: `cross_file` 0.4 (transitive, needs image_picker / share_plus to move), `material_ui` migration (Flutter upgrade, ROADMAP). Dependabot checks pub + GitHub Actions weekly. | `.github/dependabot.yml` | ⚠ upgrades next release |
| 17 | Test passwords | The QA admin password was seen typed into the **e-mail** field in a phone screenshot (2026-12-03). | – | ⚠ owner: change that password |
| 18 | Server side | Server does not gzip responses (`openapi.json` 459 KB plain) - performance, not security. Refresh-token lifetime / rotation still unanswered (BACKEND_QUESTIONS Part 1 #4). | BACKEND_QUESTIONS Part 8 | ⚠ backend |

## Release build
```powershell
powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1     # universal + arm64 APK + AAB + symbols zip
apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```
`apksigner` is in `%LOCALAPPDATA%\Android\Sdk\build-tools\<version>\`.

## Release signing (owner, once - already done for 1.0.0)
1. `keytool -genkey -v -keystore salora-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias salora`
2. `android/key.properties` (git-ignored): `storePassword=...`, `keyPassword=...`, `keyAlias=salora`, `storeFile=C:/Users/New/keys/salora-upload.jks`.
3. Back up the `.jks`, the passwords and the symbols zips together, offline. Losing the keystore = cannot update the app on Play.

## Known gaps (later)
- Logout while offline bills wait would delete them: the logout guard comes with offline checkout (OFFLINE_SYNC.md §3).
- No root / emulator detection (not needed for a salon POS; the server is the source of truth).
- The QA logins live only in `C:\Users\New\keys\` and are passed on the command line for tests, never written to the repo.

# Security - release 1.1.2 (checked 2026-12-09)

Re-checked items 1-16 above: still true (build flags, symbols outside git, signing `CN=Salora POS`, HTTPS-only config,
no pinning, secure storage, wipe on logout / expiry, no backup / device transfer, FLAG_SECURE on the lock screen,
silent logger, input limits, dev tools impossible in release). New and changed items:

| # | Area | What we do | Where | Status |
|---|---|---|---|---|
| 19 | Rooted phone | Package-free native check (su binaries, Magisk folders, `test-keys`). One-time warning dialog "This phone is rooted. Your salon data may be less safe."; the app keeps working (owner decision: warn, never block). Emulators are only logged. Hidden roots (Magisk DenyList) are not caught - fine for a warning. | `DeviceIntegrity.kt`, `core/platform/device_integrity.dart`, `platform/shell/root_warning.dart` | ✅ (unit tests; real rooted phone not available) |
| 20 | Refresh token in logs | A broken refresh answer logged the `FormatException`, whose source can be the token body (debug builds only). Now only the message is logged. `grep` of `lib/`: no `print`, no `debugPrint` outside the logger, no Dio `LogInterceptor`. | `api_client.dart` | ✅ |
| 21 | Payment safety | Back button (Android / shell) is ignored while a payment request runs, so the cashier always sees the receipt or the error and does not pay twice; double tap on Complete sends one request (test). | `checkout_page.dart`, `core/state/blocking_task.dart` | ✅ |
| 22 | Account deletion | Profile -> "Delete my account": password confirm, server deletes, app wipes tokens + local DB. Backend endpoint missing (BACKEND_QUESTIONS Part 11); until then the app says "not available on the server yet" - never a fake success. | `platform/account/` | ⚠ backend |
| 23 | Target API 36 + 16 KB | `targetSdk = 36` pinned (Play rule since 2026-08-31). All native libraries (`libapp`, `libflutter`, `libsqlite3`, `libdartjni`; arm64 + x86_64) have LOAD alignment 0x4000 or 0x10000 and `zipalign -c -P 16` passes -> ready for the 16 KB rule (updates from 2027-02-01). | `build.gradle.kts` | ✅ |
| 24 | Permissions (merged release manifest) | INTERNET, ACCESS_NETWORK_STATE (offline banner), USE_BIOMETRIC + USE_FINGERPRINT (fingerprint / face unlock; the second is for Android 6-8), `lk.salora.pos.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (AndroidX, signature-level, internal). Nothing unused. Release B will add BLUETOOTH_CONNECT / BLUETOOTH_SCAN (`neverForLocation`), BLUETOOTH / BLUETOOTH_ADMIN (`maxSdkVersion=30`) and POST_NOTIFICATIONS, each asked at the moment of use. | `AndroidManifest.xml` | ✅ |
| 25 | Secrets in git | gitleaks is not installed. Scan of every file ever added (no `.jks`, `.keystore`, `key.properties`, `google-services.json`, `env/prod.json`, `.p12`, `.pem`) and of every line added since `v1.1.1` (passwords, private keys, JWTs, Google API keys): nothing found. | – | ✅ |
| 26 | Dependencies | `flutter pub outdated` 2026-12-09: go_router 18.1.5 -> 18.2.0 and local_auth_android 2.3.1 -> 2.3.2 applied (analyze + all tests + release build pass). Left for later: sqlite3 3.9.x, code_assets / hooks / native_toolchain_c / record_use (the 1.1.1 attempt hung the release build), material_ui 1.13 (Flutter upgrade), cross_file 0.4 (major, needs image_picker / share_plus). | `pubspec.lock` | ⚠ rest later |
| 27 | Signing config | `key.properties` values are trimmed (a trailing space after the keystore path broke the build). The file and the keystore stay outside git; the upload key is ours, the Play app signing key stays with Google / the company (Play App Signing). | `build.gradle.kts` | ✅ |
