# Salora POS (Android) - handover, version 1.1.2

For the company team that publishes the app on Google Play. Everything here is about the **build we deliver**;
the Play Console account, store listing, testers, privacy policy, content rating and publishing are yours.

> Status: **final** (2026-12-09). Built from commit `e48a288` on `release/1.1.2`; QA passed (section 8).

## 1. Build files

| File | Path in the repo build folder | Size | SHA-256 |
|---|---|---|---|
| Android App Bundle (upload this to Play) | `build/app/outputs/bundle/release/app-release.aab` | 64.4 MB (67,543,298 bytes) | `f0589a30105433b2ffee2a85b98804db751dadc21559308b6dc10cd7c2f45229` |
| Universal APK (all phones, for QA) | `build/app/outputs/flutter-apk/app-release.apk` | 66.1 MB (69,290,446 bytes) | `e366a13644cd34e642f9a28287745437140be21ce39e9925f47abb4433fa2b01` |
| arm64 APK (modern phones, small, for sharing) | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | 24.8 MB (25,976,998 bytes) | `e85ecb50edc419203ce63718d44abe840579387aeb9d2c68d600ed3d6ab928f5` |

Check a file after you receive it: `certutil -hashfile <file> SHA256` (Windows) or `sha256sum <file>`.

| Item | Value |
|---|---|
| Application ID (package name) | `lk.salora.pos` (final - it can never change after the first Play upload) |
| Version name / version code | `1.1.2` / `6` (every upload needs a higher version code) |
| Min SDK / target SDK / compile SDK | 24 (Android 7.0) / **36** (Android 16, current Play rule) / 36 |
| 16 KB memory pages | Supported: all native libraries are 16 KB aligned and `zipalign -c -P 16` passes |
| Code protection | Dart obfuscation, R8 minify + resource shrink |

### Signing
Signed with **our upload key** (to be used with **Play App Signing**: Google keeps the app signing key, we keep the
upload key). The keystore file and its passwords are never sent; the mobile developer keeps them offline with a backup.

`apksigner verify --print-certs app-release.apk`:
```
Signer #1 certificate DN: CN=Salora POS, O=Salora, C=LK
Signer #1 certificate SHA-256 digest: 89903f3caa81c7b80075c91f7ebb29c61546aa2176e33c8cc3a6658bd8a90b1f
Signer #1 certificate SHA-1 digest: 4d321e45dfbaf2cfb2c9a8b7cc2644fb1694f145
```
When you create the app in Play Console, choose Play App Signing and upload this AAB; the certificate above becomes
the **upload certificate**. Please send us the **app signing key SHA-1 and SHA-256** from Play Console
(Setup > App signing) - we need them for Firebase in version 1.2.0.

## 2. How to rebuild
Flutter **3.47.5** (stable), Android SDK 36, NDK 28.2.13676358, Java 17.
```
flutter pub get
flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info \
  --tree-shake-icons --dart-define-from-file=env/prod.json
```
`env/prod.json` holds only `API_BASE_URL` (https). `tool/build_apk.ps1` builds all three files and zips the debug
symbols (needed to read crash stack traces) outside the repo.

## 3. What changed since 1.1.1
- Dashboard: the 4 summary cards are simpler: value + "vs yesterday" change only (no trend ring, no "Total Count",
  no "Appointment rate"); all cards the same height in English, Sinhala and Tamil.
- Navigation: bottom bar has 4 tabs (Dashboard, Appointments, POS, Products); "More" is removed and every other page
  is in the side menu (☰), which now starts with the user's name and role. The Android Back button closes the menu.
- A user who may see only one Dashboard card gets it full width; "Forgot password" keeps the e-mail after "Resend".
- POS: the back button cannot leave a payment half-way (the cashier always sees the receipt or the error, no double
  bills); haptic feedback on payment result.
- Profile: "Delete my account" (password confirmation) - see section 6.
- Security: one-time warning on rooted phones (the app keeps working).
- Look: content-shaped loading placeholders, smooth loading fades, Android 12+ brand splash (no white flash),
  Android 13 themed icon, accessibility labels and 48 dp touch targets.
- Android: target API 36, 16 KB page support; library updates.
Full list: `CHANGELOG.md`.

## 4. Data the app collects and sends (for the Data safety form)
| Data | Why | Where it goes |
|---|---|---|
| Account e-mail and password (login) | sign in | backend (Azure); the password is never stored on the phone |
| Staff names, roles | staff management, who made a sale | backend |
| Customer names and phone numbers (entered by the salon) | appointments, bills, WhatsApp receipt links | backend |
| Business data: services, products, stock, appointments, invoices, payments, expenses | the POS itself | backend |
| Login tokens, app settings (language, theme, lock time) | stay signed in | only on the phone, in Android encrypted storage |

- All traffic is HTTPS to the company backend on Azure. No third-party analytics, **no ads, no location, no contacts
  access, no data sold or shared** with third parties.
- Data is not backed up to Google Drive and is not copied to a new phone (backup disabled).
- Logout and session expiry delete tokens and the local data on the phone.
- **Version 1.2.0 will add**: crash reports (Firebase Crashlytics: stack trace, app version, phone model, a hashed
  business id - no names, phones or e-mails) and a push notification token (Firebase Cloud Messaging). Please update
  the Data safety form and the privacy policy for 1.2.0.

## 5. Android permissions
| Permission | Why |
|---|---|
| `INTERNET` | talk to the backend |
| `ACCESS_NETWORK_STATE` | show the "no internet" banner and disable actions that need the server |
| `USE_BIOMETRIC`, `USE_FINGERPRINT` | optional fingerprint / face unlock (the second only matters on Android 6-8) |
| `lk.salora.pos.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | added by AndroidX; internal to the app, nothing to declare |

No camera, storage, location, contacts or phone permissions. 1.2.0 will add Bluetooth (receipt printer, asked when
the user picks a printer) and notifications (asked after login).

## 6. Known limitations / waiting on the backend
- **Account deletion**: Google Play requires in-app account deletion. The button is in Profile; the backend has no
  deletion endpoint yet (asked: `DELETE /api/v1/auth/me` with the password). Until it is live the app shows "not
  available on the server yet". If Play review needs it before then, give Play a web deletion link as well.
- Web Orders actions (Mark Ready / Cancel) are untested live because the web store cannot create orders yet (web bug).
- Offline sales, refunds, Bluetooth printing and push notifications come in 1.2.0.
- Other open backend items: `docs/BACKEND_QUESTIONS.md`.

## 7. How to test (for your QA)
1. Install the universal APK (or use Play internal testing with the AAB).
2. Log in with your **test salon** owner account (we never put a real password in documents).
3. Check: Dashboard cards and charts; Appointments (create, edit, cancel, check out); POS (add a service and a
   product, Cash Full, Complete Checkout, receipt, Share PDF / WhatsApp); Customers, Staff, Services, Products,
   Ledger (Income / Expenses), Settings, Packages from the ☰ menu; Profile (language en / si / ta, theme, logout).
4. Repeat as a **staff** user with few permissions: pages without permission must not show.
5. Turn the internet off: a banner shows and actions that need the server are disabled with a reason.

## 8. Test report and screenshots
- Test report: `docs/TEST_REPORT_2026-12-09_1.1.2.md`. Summary: 222 automated tests pass; end-to-end sale on a test
  salon passes; owner and low-permission staff checked on the Android 14 emulator in English, Sinhala and Tamil, light
  and dark, 360 dp with large text, offline and slow network; 2 × 5000-event monkey runs without an app crash; no app
  errors in the logs. 4 bugs were found and fixed during QA. Please also check on a real Android 16 phone (the
  Android 17 preview emulator was unstable).
- Screenshots (QA test salon, no personal data), `docs/handover/screenshots/1.1.2/`:
  `01_dashboard_en_light.png`, `02_drawer_owner_en.png`, `03_pos_en.png`,
  `05_products_en.png`, `06_dashboard_ta_dark_360dp_font1.3.png`, `07_drawer_ta_dark_360dp_font1.3.png`,
  `08_pos_offline_ta.png`, `10_staff_dashboard_si.png`, `11_staff_drawer_si.png`, `12_splash_si.png`.
  `02_drawer_owner_en.png` shows the test owner's name only. Use 01, 03, 06 and 12 for a store listing if needed.
