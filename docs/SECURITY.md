# Security rules (checked 2026-11-30)

| Area | What we do | Where |
|---|---|---|
| Tokens | Access + refresh token and the session only in `flutter_secure_storage` (Android Keystore). Never in drift, prefs, logs. | `core/storage/secure_store.dart` |
| Secrets | No password, key or token in code or git. The backend URL comes from `--dart-define`. `.env`, `*.jks`, `key.properties`, `google-services.json` are in `.gitignore`. | `.gitignore`, `core/config/env.dart` |
| HTTPS only | `Env.hasApiBaseUrl` is false for a non-HTTPS URL (plain `http` only in debug builds). Android: `usesCleartextTraffic="false"`. | `env.dart`, `AndroidManifest.xml` |
| Logs | `AppLogger` is silent in release. It logs only "METHOD /path": never bodies, headers, tokens, query values. | `core/utils/logger.dart`, `api_client.dart` |
| Logout | `signOut()` deletes tokens + session AND wipes the local database (cache, outbox, meta). Language choice is kept. | `session_provider.dart`, `AppDatabase.wipe()` |
| Expired token | 401 → one refresh for all calls → retry once. Refresh rejected → session cleared → router sends user to Login. No internet does NOT log out. | `api_client.dart` |
| Biometric login | Optional fingerprint / face unlock (`local_auth`). Asked once after the first password login; switch in Profile. We store ONLY an on/off flag (`biometric_login` in secure storage). The password is never stored; the session is the refresh token already in the Keystore. When on, idle time (15 min) or an app restart LOCKS the app (unlock screen) instead of logging out. Fallback = "Use password" (logs out, normal login). Logout deletes the flag. Phones with no enrolled biometrics never see the option. | `core/auth/biometric_service.dart`, `app_lock.dart`, `platform/auth/unlock_screen.dart` |
| Input checks | `Validators` (email, phone, amount, length) in every form; server still validates. Login checks email format. | `core/utils/validators.dart` |
| DEV tools | `Env.devTools` = `kDebugMode && DEV_TOOLS` → can never be true in a release build (fake sign-in, widget gallery). | `env.dart` |
| Backup | `allowBackup=false`: tokens and DB are not copied to Google backup / adb backup. | `AndroidManifest.xml` |
| Release build | R8 minify + shrink on; Dart obfuscation with the command below; signing from `android/key.properties` (not in git). | `android/app/build.gradle.kts` |

## Release build command
```
flutter build apk --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=API_BASE_URL=https://<backend-host>
```
Keep `build/symbols` (private) to read crash stack traces later. Never pass `DEV_TOOLS` in release.

## Release signing (owner does once)
1. `keytool -genkey -v -keystore salora-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias salora`
2. Create `android/key.properties` (git-ignored): `storePassword=...`, `keyPassword=...`, `keyAlias=salora`, `storeFile=C:/path/salora-release.jks`.
3. Back up the `.jks` and passwords somewhere safe. Losing them = cannot update the app on Play.
Without `key.properties` the release APK is signed with the debug key (OK for testing, NOT for Play).

## Known gaps (to do later)
- No certificate pinning (add only if the backend team asks).
- Logout while offline bills are waiting would delete them: the logout guard (OFFLINE_SYNC.md §3) must be built together with the outbox sync.
- The test login is never stored in the repo; pass it only in the terminal.
