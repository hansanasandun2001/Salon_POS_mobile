# Test report - release 1.1.0+4 (2026-12-03)

**Build:** `release/1.1.0-final`, version 1.1.0 (4), signed `CN=Salora POS, O=Salora, C=LK`
(SHA-256 `89903f3c…a90b1f`), obfuscated + R8. Universal APK 66.0 MB, arm64-v8a APK 24.7 MB, AAB 64.3 MB.
**Devices:** Pixel 6a **API 37** emulator (20:9, 1080×2400) and Pixel 6a **API 34** emulator (20:9), live backend,
Sribees test login (owner / Superuser). API 34 was also run at **360 dp width (density 480) + font 1.3**.
**Automated:** `flutter analyze` clean · `dart format` clean · **177 unit / widget tests pass** ·
integration perf test passes on API 34 · `build/untranslated_messages.json` = `{}` (0 untranslated si / ta).

Result: ✅ pass · ❌ fail · ⚠ pass with a note / partly · ⏳ waiting (owner or backend)

## Results
| Area | Test | en / si / ta | Result | Note |
|---|---|---|---|---|
| Release | Signed release APK installs on API 34 and 37; versionCode 4 (also on the arm64 APK) | – | ✅ | arm64 APK first got versionCode 2004 (Flutter split rule) → fixed in the build script |
| Letterbox (2a) | Never letterboxed: start, language en→si, dark mode, landscape, lock/unlock, background/foreground | en, si, ta | ✅ | `areBoundsLetterboxed=false` every time, same process (no restart) on language / theme / rotation |
| Letterbox (2a) | Android 16:9 compat override forced on (`OVERRIDE_MIN_ASPECT_RATIO_LARGE`) | – | ✅ | still full screen; phone-side settings documented in PHONE_CHECKLIST |
| Nav (2b) | 5 labels separate at 360 dp + font 1.3 | en, si, ta | ✅ | widget test (rects never touch) + API 34 screenshot `docs/screenshots/dashboard_ta_360dp_font1.3.png` |
| Lists (2c) | Last card above "+ Add" on Customers | ta | ✅ | all FAB lists use `fabClearance` |
| Lists (2c) | Customer card text at 360 dp + font 1.3 | ta (dark) | ✅ | after fix `9c02fd8`: one fact per line; before, the e-mail broke mid-word |
| Dropdowns (2c) | Full width (`isExpanded`) on every form; filters shrink to fit | ta | ✅ | code + earlier Tamil pass |
| Login (2c) | E-mail keyboard, Next → password, Done signs in, spaces trimmed | en, ta | ✅ | widget test + emulator (adb Enter / Enter) |
| Login | Wrong password shows the error; eye icon | en | ✅ | |
| Forgot password (1.3) | QA Test Salon Dec2: real inbox code → new password; new logs in (API 200), old refused (401); success SnackBar on Login | ta | ✅ | `qa_register.txt` updated (backup next to it) |
| Search (1.2) | "ORD-001" → only the web order, no appointment | en | ✅ | unit tests + emulator |
| Search | "APT-02" → APT-020, APT-021 (online store bookings) | en | ✅ | |
| Chart card (1.4) | Title ≤ 2 lines, chip beside when it fits, else under; never overlapping | en, si, ta, scale 1.0 / 1.3 | ✅ | widget tests + emulator |
| Dashboard | 4 cards with % pill, "vs yesterday", charts, chips | en, ta | ✅ | |
| Appointments | Double booking of a staff member blocked | – | ⚠ | unit tests; not tried live (would create bookings on the real salon) |
| Appointments | List, calendar, create, edit, status, cancel, checkout, future lock | – | ⚠ | unchanged since 1.1.0+3 (tested then); scrolled in the perf test, not clicked through again |
| POS | Offline: banner + "needs internet" + Retry, Complete disabled | si | ✅ | `docs/screenshots/pos_offline_si.png` |
| POS | Walk-in / appointment / web-order sale, payment, receipt, Share PDF, WhatsApp | – | ⚠ | unchanged code; no new live sale made today |
| Web Orders (1.1) | Order 1: Mark Ready → Checkout → Print; Order 2: Cancel → checkout refused | – | ⏳ | the two store entries were bookings (APT-020/021), not product orders; needs 2 real ORD numbers |
| Customers / Services / Staff / Products / Ledger | Lists load, scroll, search | en, ta | ⚠ | Customers checked in detail; the others scrolled / opened only |
| Settings / Packages / Notifications | Open and load | en | ⚠ | unchanged code, not clicked through again |
| Security | Lock screen blocks screenshots (FLAG_SECURE); after unlock screenshots work | si | ✅ | screenshot of the lock screen is black |
| Security | Biometric on in Profile, app restart → lock → fingerprint unlock | si | ✅ | |
| Security | Merged manifest: permissions, exported components | – | ✅ | see SECURITY.md #10 |
| Profile | Language switch en / si / ta in place | en, si | ✅ | |
| Session | Idle auto-logout (15 min) → Login | en | ✅ | seen during the run |
| Smoke test | `integration_test/app_smoke_test.dart` (start → Login → dev sign-in → shell) | en | ✅ | API 34; it found a real bug (biometric offer used `ref` after logout) → fixed `978c827` |

## Performance (details: `docs/PERFORMANCE.md`)
| | Before | After |
|---|---|---|
| Dashboard scroll raster avg / p99 | 47.0 / 360.6 ms | 25.1 / 58.0 ms |
| POS scroll build p99 | 14.7 ms | 7.0 ms |
| Cold start to Login (API 37 emulator, median) | 2.0 s | 2.3 s (no real change) |
| APK | universal 65.3 MB | universal 66.0 MB, **arm64 24.7 MB**, AAB 64.3 MB |
| Memory after 5 min | 122.8 MB PSS | 123.2 MB PSS (native heap 46 → 38 MB) |

## Security checklist (details: `docs/SECURITY.md`)
| Item | Status |
|---|---|
| Obfuscation + split debug info, symbols zipped outside git | ✅ |
| R8 minify + shrink, plugin keep rules, release tested | ✅ |
| HTTPS-only network config, no user CAs; no pinning (Azure rotates certs) | ✅ |
| Tokens only in secure storage; wipe on logout and session expiry | ✅ |
| No cloud backup / device transfer (`dataExtractionRules`) | ✅ |
| Manifest: only launcher activity exported; minimal permissions | ✅ |
| FLAG_SECURE on the lock screen | ✅ |
| No sensitive logs in release | ✅ |
| Input limits, trimming, URL encoding | ✅ |
| Git history secrets scan | ✅ nothing found |
| Dependency upgrades | ⚠ tried, reverted to the tested set; next release |
| Owner: change the QA admin password (seen typed in the e-mail field) | ⚠ owner |

## Open backend items
See `docs/BACKEND_QUESTIONS.md` Part 7 and **Part 8** (no gzip; web-order PATCH untested; QA salon delete; slow OTP;
`*_change_pct` definition; roles DELETE 500; logos lost on restart; "today" in UTC; `/auth/me` permissions).

## What the owner must test on the real phone
Follow `docs/PHONE_CHECKLIST.md` (1.1.0+4): Tamil nav labels, last card above "+ Add", login keyboard, chart chips,
double-booking message, lock-screen screenshot block, language / theme switch full screen, back on Dashboard.
If black bars still appear: the phone's own "full screen apps" setting (brand list in the checklist).

## Release 1.1.1+5 (branch `release/1.1.1`, 2026-12-03)
- Web Orders live test (Mark Ready / Cancel on one order, POS checkout on another): **SKIPPED**. The public store's "Add to in-store bag" button does nothing (web bug, reported to the web developer), so no ORD order exists. Still open in BACKEND_QUESTIONS Part 10.
- Login 429: unit tests updated (plain 429 = 5 min, 429 with "2 minutes" in the text = 2 min, Retry-After header wins). 
- Dependencies: go_router 18.1.5 + local_auth_android 2.3.1 kept. Full upgrade reverted: the release build hung after `libsqlite3.so` (see DECISIONS).
- No live login was needed for this release (no live test was run, `admin@gmail.com` untouched).

