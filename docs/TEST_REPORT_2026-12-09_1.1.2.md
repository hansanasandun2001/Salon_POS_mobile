# Test report - release 1.1.2+6 (2026-12-09)

**Build:** `release/1.1.2` at `e48a288`, version 1.1.2 (6), targetSdk 36, minSdk 24, signed `CN=Salora POS, O=Salora, C=LK`
(SHA-256 `89903f3c…a90b1f`), obfuscated + R8. Universal APK 66.1 MB, arm64-v8a APK 24.8 MB, AAB 64.4 MB.
16 KB: `zipalign -c -P 16` OK, every `.so` LOAD alignment ≥ 0x4000.
**Devices:** Pixel 6a **API 34** emulator (20:9, 1080×2400) for the full pass; Pixel 6a **API 37** emulator (Android 17
preview, 16 KB pages) for install, cold start and monkey (see "API 37" below). Live backend.
**Accounts:** owner of **QA Test Salon Dec2** (password reset today through the app's "Forgot password?"; kept only in
`C:\Users\New\keys\`) and a new low-permission staff user **QA Staff Customers** (role `qa_customers_only`, only
`viewCustomers`). No other salon was used after the INV-2026-0013 incident (see "Incidents").
**Automated:** `flutter analyze` clean · `dart format` clean on changed files · **222 unit / widget tests pass** (205 at
1.1.1 → 222; 0 skipped) · `integration_test/pos_sale_flow_test.dart` passes on API 34 against the test salon ·
`integration_test/perf_test.dart` passes (profile) · `build/untranslated_messages.json` = `{}`.

Result: ✅ pass · ❌ fail (fixed: see note) · ⚠ pass with a note · ⏳ waiting (owner / backend)

## Results
| Area | Test | en / si / ta | Result | Note |
|---|---|---|---|---|
| Release | Signed release APK installs (API 34, API 37); versionCode 6, targetSdk 36 | – | ✅ | API 34 package DB glitch once (reboot fixed it) - emulator, not app |
| Dashboard cards (1a/1b) | No trend ring, no "Total Count", no "Appointment rate"; value + change pill + "vs yesterday" | en, ta | ✅ | `01_dashboard_en_light.png`, `06_dashboard_ta_dark_360dp_font1.3.png` |
| Dashboard cards | 4 cards same height at 360 dp + font 1.3, Tamil, dark; long titles shrink, never cut | ta | ✅ | also widget test with `Rs. 1,250,000.00` and long si / ta text |
| Dashboard cards | Staff with 1 card: card was half width with an empty hole | si | ❌ → ✅ | fixed `e48a288`: a lonely / only card spans the full width (skeleton too); re-tested on the emulator |
| Bottom nav (1c) | 4 items (Dashboard, Appt, POS, Products), no "More"; fits at 360 dp + 1.3 | en, ta | ✅ | widget tests en / si / ta + emulator |
| Drawer (1c) | Owner: profile header + Dashboard, Appointments, Services, Customers, Staff, Products, Web Orders, Ledger (Income, Expenses), Settings, Packages, Logout - every former More item, none twice | en, ta | ✅ | `02_drawer_owner_en.png`, `07_drawer_ta_dark_360dp_font1.3.png`; widget test |
| Drawer | Staff (only `viewCustomers`): profile header, Dashboard, Customers, Settings, Packages, Logout - nothing else | si | ✅ | `11_staff_drawer_si.png`; widget test |
| Drawer | Clock row at 360 dp + font 1.3 in si / ta | si, ta | ❌ → ✅ | overflow found by the new widget test, fixed `0e4d33c` |
| Drawer | Android Back with the drawer open | ta | ❌ → ✅ | did nothing (shell PopScope swallowed it); fixed `988267f`, widget test + emulator: Back 1 closes the drawer, Back 2 (POS tab) -> Dashboard |
| Navigation | ☰ on every top-level screen (Dashboard, Appointments, POS, Products, Customers, Profile); Back from a drawer page -> Dashboard; Back on Dashboard -> "press again to exit" | en | ✅ | |
| POS | Walk-in sale (service), Cash Full, Complete, receipt, New sale | en | ✅ | e2e test on the test salon (`POST invoices/checkout` once) |
| POS | Double tap on Complete -> one bill | en | ✅ | widget test + e2e (only one checkout request) |
| POS | Back during payment stays on the screen, "Payment in progress" | en | ✅ | widget test (was a double-bill risk, fixed `e3fa316`) |
| POS | Internet off: offline banner, "Checkout needs internet", Complete disabled | ta | ✅ | `08_pos_offline_ta.png` |
| Customers | Staff opens Customers (list + stats); no "+ Add" without `manageCustomers` | si | ✅ | |
| Profile | Language en -> ta -> si in place; "Delete my account" visible | ta, si | ✅ | |
| Delete account | Dialog: empty password, wrong password / network error, success, double tap, server without endpoint | en | ✅ | widget tests. Live run not done: the endpoint does not exist yet and deleting the test owner was (rightly) blocked as destructive ⏳ backend Part 11 #1 |
| Forgot password | Real reset on the test salon (code by e-mail, slow server, expired code -> Resend -> new code -> new password -> login) | en | ✅ | "Resend" showed "sent to ." -> fixed `b1edeff` + widget test |
| Login / logout | Owner and staff login with keyboard "Done"; logout confirm -> Login | si | ✅ | |
| Root warning | One-time dialog on a rooted phone, never on emulators, app keeps working | – | ✅ | unit tests; no rooted real phone available ⚠ |
| Splash / icon | Brand splash, no white flash (light and dark) | si | ✅ | `12_splash_si.png` |
| Slow network | Emulator EDGE speed + delay: skeleton, Dashboard data after ~9 s, no error | si | ✅ | |
| Dark mode | Cards, drawer, POS, offline banner readable | ta | ✅ | change pill uses theme success / error colours |
| Monkey | Logged out, 5000 events | – | ✅ API 34 | API 37: see below |
| Monkey | Logged in as staff, 5000 events, seed 2026 | – | ✅ | run 1 (seed 1209) hit a whole-emulator freeze at event 2154: SystemUI (nav bar, status bar, volume, gesture monitor), the keyboard and the app all "not responding" at the same moment; app process kept running. Run 2 clean |
| logcat | During the manual pass, the 5-minute loop and both monkey runs | – | ✅ | 0 `E/flutter`, 0 `E/` lines from the app's process, 0 FATAL |
| Rotate / background | Background -> foreground, relaunch keeps the session | si | ✅ | rotation unchanged since 1.1.0 (tested then) ⚠ |
| Session expiry / idle lock | – | – | ⚠ | code unchanged since 1.1.0 (tested then); not waited for today |
| Appointments / Services / Staff / Products / Ledger / Settings / Packages | Screens open from the drawer / tabs and load | en | ⚠ | opened and loaded; create / edit flows unchanged since 1.1.1 and not clicked through again |

## API 37 (Android 17 preview emulator)
Install, cold start (1.07 s) and a logged-out monkey run worked at first. The monkey run then hit "Application does not
have a focused window"; the **system Settings app gets the same ANR with the same command** (event 3). Later the
emulator's system process hung ("Process system isn't responding"), and after a cold boot it showed a black screen.
Conclusion: the preview system image is unstable today; nothing points to the app. Re-test on API 37 / a real Android
16+ phone before the Play release.

## Performance (details: `docs/PERFORMANCE.md`)
| | 1.1.0 | 1.1.2 |
|---|---|---|
| Cold start to first frame, API 34 median | – | 1.62 s -> **1.30 s** (parallel start-up reads) |
| Frame build p99 while scrolling (Dashboard / Appointments / POS / Customers) | 16.4 / 10.0 / 7.0 / 7.3 ms | **2.8 / 5.3 / 3.0 / 1.4 ms**, 0 build frames over budget |
| Memory after 5 min (TOTAL PSS) | 123.2 MB | 108.1 MB (staff user, smaller salon: not a like-for-like comparison) |
| App start -> Dashboard data (logged in, normal network) | – | Dashboard at ~3-4 s (includes the fixed 1.8 s brand splash), data ≤ 2 s after it |
| APK / AAB | 66.0 / 64.3 MB | 66.1 / 64.4 MB, arm64 24.8 MB |

## Security checklist (details: `docs/SECURITY.md` items 19-27)
| Item | Status |
|---|---|
| Obfuscation, R8, symbols zipped outside git (`salora-pos-1.1.2_6-debug-info.zip`) | ✅ |
| targetSdk 36, 16 KB alignment | ✅ |
| HTTPS only, no user CAs, no Dio logging, refresh body never logged | ✅ |
| Tokens wiped on logout (checked: logout -> Login, relaunch stays logged out) | ✅ |
| Root warning (warn, never block) | ✅ |
| Permissions: INTERNET, ACCESS_NETWORK_STATE, USE_BIOMETRIC, USE_FINGERPRINT, AndroidX internal receiver permission | ✅ |
| No secrets in git (all files ever added + all lines since v1.1.1) | ✅ |

## Incidents
1. **INV-2026-0013 in Sribees Salon & Spa** (Rs. 2,200, Conditioner CO-001): the first e2e run used the login in
   `qa_login.txt`, which turned out to be a real salon. Nothing else was done there. Backend asked to void it
   (BACKEND_QUESTIONS Part 11 #2). The e2e test now refuses to sell unless `QA_SALON` matches the logged-in salon.
2. The staff password appeared once in a tool output (the server echoed a malformed request); it was **replaced
   immediately** and the new one is only in `C:\Users\New\keys\qa_staff_login.txt`.

## Open items
- ⏳ Backend: account deletion endpoint (Part 11 #1), void INV-2026-0013 (#2), keep the test salon (#3).
- ⚠ Re-test on API 37 / a real Android 16+ phone (emulator image unstable today).
- Suggestion for the owner: the brand splash always waits 1.8 s; 1.0 s would show the Dashboard ~0.8 s sooner.
