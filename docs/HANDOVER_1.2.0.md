# Salora POS (Android) - handover, version 1.2.0

For the company team that publishes the app on Google Play. Same rules as `docs/HANDOVER_1.1.2.md` (signing, Play
App Signing, how to rebuild); this file lists only what is new or different in 1.2.0.

> Status: **release candidate** (2026-12-11), PR #13, branch `release/1.2.0`. Push notifications and crash reports are
> built but stay OFF until the owner adds the Firebase file (section 6).

## 1. Build files

Built 2026-12-11 from commit `3aa0c80` (app code = `c264d70`; later commits are docs only) with `tool/build_apk.ps1` (Firebase OFF: no google-services.json).

| File | Path in the repo build folder | Size | SHA-256 |
|---|---|---|---|
| Android App Bundle (upload this to Play) | `build/app/outputs/bundle/release/app-release.aab` | 66.8 MB (70,094,820 bytes) | `105dbb9619e3a0180acf80825d6f30d1b6259d9f99e1024101fb9c256dbc16f8` |
| Universal APK (all phones, for QA) | `build/app/outputs/flutter-apk/app-release.apk` | 68.0 MB (71,276,209 bytes) | `e2287deca4740c211410070862179e3398cec3398b7eee3a9399415fd092d41f` |
| arm64 APK (modern phones, small) | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | 26.0 MB (27,241,686 bytes) | `40ca37fa9058be03f215dd3a83943d5ffc7a334ebfb2badb7fb81e378068b03a` |

`apksigner verify --print-certs`: certificate SHA-256 `89903f3caa81c7b80075c91f7ebb29c61546aa2176e33c8cc3a6658bd8a90b1f`
(the same upload certificate as 1.1.2). Debug symbols: zipped outside the repo (`keys/symbols/salora-pos-1.2.0_7-debug-info.zip`).

| Item | Value |
|---|---|
| Application ID | `lk.salora.pos` (unchanged) |
| Version name / version code | `1.2.0` / `7` |
| Min SDK / target SDK / compile SDK | 24 / **36** (Play rule) / 37 (needed by the notifications library; does not change behaviour) |
| Code protection | Dart obfuscation, R8 minify + resource shrink (as 1.1.2) |
| Signing | our upload key, same certificate as 1.1.2 (SHA-256 `89903f3c...a90b1f`) |

Rebuild: `powershell -ExecutionPolicy Bypass -File tool/build_apk.ps1` (Flutter 3.47.5, Android SDK 36 + 37,
NDK 28.2.13676358, Java 17). With `android/app/google-services.json` present the same command builds the app with
push + crash reports ON and uploads the Dart symbols to Crashlytics (needs the Firebase CLI).

## 2. What is new in 1.2.0
- **Offline sales**: POS works with no internet (walk-in or a saved appointment; cash or card). The bill gets an
  offline number `OFF-<phone>-<date>-<n>` and a receipt, and is sent by itself when the internet is back (each bill
  carries an `Idempotency-Key`, so a repeat never makes a second invoice once the backend supports it).
  New customers can also be added offline. Header badge + "Offline bills" screen (Sync now, Send again, problems).
- **Offline lists**: Customers, Staff, Products, Services, Appointments and Ledger show the last copy when offline
  (read-only).
- **Bluetooth receipt printer**: Settings > Printer. 58 mm and 80 mm. English prints as text; Sinhala / Tamil print
  as a picture so every letter is right. Auto print after a sale, 1-3 copies, test print, preview.
- **Refunds**: built, but switched OFF in this build until the backend confirms how item refunds work.
- **Push notifications** (new appointment, web order, low stock) and **crash reports**: built, OFF until Firebase
  is set up.

## 3. Data the app collects and sends (Data safety form - CHANGES)
Everything from 1.1.2 section 4 still applies. New in 1.2.0:

| Data | Why | Where it goes | When |
|---|---|---|---|
| Offline bills and offline new customers (the same data as an online sale) | sell without internet | kept on the phone (app storage, not backed up) until sent to the backend | only while offline |
| Push token (Firebase Cloud Messaging) | send alerts to this phone | backend + Google Firebase | only after the user allows notifications, and only when Firebase is set up |
| Crash reports: stack trace, app version, Android version, phone model, a **hashed** business id | fix crashes | Google Firebase Crashlytics | release builds, only when Firebase is set up |

- Crash reports never contain names, phone numbers, e-mails, bill contents or log lines.
- Printer: the app talks only to the printer the user picks; no Bluetooth data leaves the phone; no location.
- In the Play **Data safety** form add: "Crash logs" and "Diagnostics" (collected, not shared, for app
  functionality / analytics), and "Device or other IDs" (the push token). Update the privacy policy the same way.

## 4. Android permissions (NEW in 1.2.0)
| Permission | Why | When the user is asked |
|---|---|---|
| `POST_NOTIFICATIONS` | push alerts (Android 13+) | once after login, after a short explanation; "Not now" is respected |
| `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` (`neverForLocation`) | connect to the paired receipt printer (Android 12+, "Nearby devices") | when the user opens Settings > Printer or prints |
| `BLUETOOTH`, `BLUETOOTH_ADMIN` (only Android 11 and older, `maxSdkVersion 30`) | same, on old phones | not asked (install time) |

Still no location, camera, contacts, storage or phone permissions.

## 5. How to test the new parts
**Offline day** (test salon only):
1. Log in as the test salon owner, open POS once with internet (the app keeps a copy of services / products).
2. Turn on airplane mode. Make a few sales (cash), add one new customer and sell to them. Each sale shows a receipt
   with an `OFF-...` number and the header shows the number of waiting bills.
3. Turn the internet back on. Within a minute the badge goes to 0 (or tap the badge > Sync now). Check in the web app
   that every bill is there **once**, with the right items and totals, and the new customer exists once.
4. If a bill shows "Check needed": look for it in the web app (the card shows amount and time). Only if you find it,
   tap "It is on the server"; otherwise tap "Send again".

**Printer** (needs a real Bluetooth ESC/POS printer, 58 or 80 mm):
1. Pair the printer in Android Settings > Bluetooth (PIN usually 0000 or 1234).
2. App: Settings > Printer > pick it, choose the paper width, tap **Test print**.
3. Switch the app to Sinhala and print again (picture mode); check the letters. If English letters look wrong on
   some printer, turn on "Always print as a picture".
4. Make a sale with "Print after every sale" on; the receipt prints by itself. Turn the printer off and print: the
   app says it could not reach the printer and offers Retry; the sale is never blocked.
5. No printer at hand: Settings > Printer > **Preview** shows exactly what picture mode sends.

**Push + crash reports** (after section 6): allow notifications after login, create an appointment from the web
app, the phone shows it; tap it to open Appointments. Crash test: a release build with dev tools, hidden button
"DEV: test crash report", then check Firebase Console > Crashlytics.

## 6. Waiting on the owner / backend
- **Firebase**: the owner creates the Firebase project and puts `google-services.json` in `android/app/`
  (step by step in Sinhala: `docs/FIREBASE_SETUP.md`), and the `GOOGLE_SERVICES_JSON` GitHub secret for CI. Then
  rebuild. Needs the Play app signing SHA-1 / SHA-256 (Play Console > Setup > App signing).
- **Backend** (`docs/BACKEND_QUESTIONS.md` Part 12): A1 idempotency for offline bills (until then a bill whose
  send timed out needs a manual check), B refunds rules (then refunds are switched on), C push events and token type.
- Part 11: account deletion endpoint; void the test sale INV-2026-0013 in the Sribees salon.

## 7. Test report and screenshots
- Test report: `docs/TEST_REPORT_2026-12-10_1.2.0.md`.
- Screenshots (QA test salon), `docs/handover/screenshots/1.2.0/`: `01_offline_receipt_en.png`,
  `02_offline_pos_11_waiting_en.png`, `03_offline_bills_check_needed_en.png`, `04_printer_settings_en.png`,
  `05_print_preview_si.png` (Sinhala test receipt as the printer gets it, from the release build).
