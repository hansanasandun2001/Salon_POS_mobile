# Salora POS Mobile

Android app (Flutter) for the **Salora POS** SaaS backend. One app hosts every POS type as a
plug-in module; the first module is **Salon** (dashboard, appointments, POS terminal / checkout,
web orders, customers, services, staff, products, ledger, settings, packages, notifications).
Languages: English, Sinhala, Tamil. Light and dark theme.

Screenshots: [`docs/screenshots/`](docs/screenshots/) (app) and [`docs/design/`](docs/design/) (Figma draft).

## Requirements
| Tool | Version |
|---|---|
| Flutter | **3.47.5** stable (same as CI, `.github/workflows/ci.yml`) |
| Android Studio | latest stable, with Android SDK 36 + an emulator (API 34+) |
| JDK | **17** (Android Studio's bundled JDK is fine) |
| OS | Windows, macOS or Linux. Android only for now (iOS later) |

## Setup
```bash
git clone https://github.com/hansanasandun2001/Salon_POS_mobile.git
cd Salon_POS_mobile
flutter pub get
cp env/prod.example.json env/prod.json   # then set API_BASE_URL (https://...)
```
`env/prod.json` is git-ignored. Never commit real URLs with secrets, keystores or `key.properties`.

### Run / debug
- **VS Code:** pick a configuration in `.vscode/launch.json` and press F5.
- **Command line:**
  ```bash
  flutter run --dart-define-from-file=env/prod.json
  ```
- Dev tools (fake sign-in, widget gallery) only in debug: add `--dart-define=DEV_TOOLS=true`.

### Build a release APK
```powershell
powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1          # Windows
./tool/build_apk.sh                                                  # macOS / Linux
```
The script builds an obfuscated, minified APK with the live URL from `env/prod.json`, plus a
small `arm64-v8a` APK for sharing on WhatsApp and an `.aab` for Google Play. It is signed with
the upload keystore when `android/key.properties` exists (see `docs/SECURITY.md`), otherwise with
the debug key. Debug symbols go to `build/debug-info/` (keep them outside git, zip them per version).

## Tests and checks
```bash
flutter analyze --no-fatal-infos
dart format --output=none --set-exit-if-changed lib test
flutter test                       # unit + widget tests (test/ mirrors lib/)
flutter test --coverage            # writes coverage/lcov.info
flutter test integration_test      # smoke test on a running emulator
```

## Folder map
```
lib/
  main.dart, app.dart        start-up, root widget (theme, language, router)
  core/                      app-wide plumbing: config (Env), network (ApiClient), auth, storage,
                             router, theme tokens, l10n, utils, reusable widgets
  platform/                  features shared by ALL POS types: auth (login, register, reset),
                             shell (header, bottom nav, drawer), profile
  modules/
    pos_module.dart          the PosModule contract
    module_registry.dart     the ONLY place a new POS type is registered
    salon/                   the Salon module
      features/<feature>/{data,domain,presentation}/
  l10n/                      app_en.arb, app_si.arb, app_ta.arb (+ generated code)
test/                        mirrors lib/
integration_test/            app start smoke test
android/                     Android project (manifest, Gradle, R8 rules)
tool/                        build scripts
docs/                        project docs - start with docs/README.md
```
Data flow: Screen → Provider (Riverpod) → Repository → ApiService / local DB. Screens never call Dio.

## Contributing
Read [`CONTRIBUTING.md`](CONTRIBUTING.md) and [`docs/README.md`](docs/README.md).

## License
Proprietary - all rights reserved. See [`LICENSE`](LICENSE).
