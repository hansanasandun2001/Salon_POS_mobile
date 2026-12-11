# Test report - Salora POS 1.2.0 (2026-12-10)

Branch `release/1.2.0`, version `1.2.0+7`. Test data: **QA Test Salon Dec2** only (no real salon was touched).

## 1. Automated
| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `dart format --set-exit-if-changed lib test` (CI rule) | Clean |
| `flutter test` | 286 tests, all pass |
| Integration tests (`integration_test/`, emulator) | 2 of 2 pass on the Android 14 emulator: app smoke test, and login -> POS sale -> receipt -> logout on QA Test Salon Dec2 (one real test sale there). First run: the sale test timed out at login because the backend was slow ("The server is slow to answer") and the smoke file hit a test-tool VM-service error; both passed on the re-run with the backend warm. |
| Release build (`tool/build_apk.ps1`: universal APK, arm64 APK, AAB; obfuscated, R8) | Pass, no errors: APK 68.0 MB, arm64 APK 26.0 MB, AAB 66.8 MB (hashes in HANDOVER_1.2.0.md). The release APK starts on the Android 14 emulator with Firebase off; Settings > Printer asks for Nearby devices and the Sinhala print preview draws correctly (screenshots 04, 05). |

New automated tests in 1.2.0 cover: outbox schema v2 + migration, SyncEngine (success, no internet back-off,
Sync now skips the wait, timeout = "Check needed" and no auto re-send, idempotent repeat = one invoice, 4xx / 5xx,
negative-stock note, offline customer then its bill with the real id, only the active business / user, session
expired), the sync runner triggers, offline checkout + receipt, offline customers, offline GET copy, online-only
buttons, the Offline bills card and page ("It is on the server" confirm with amount + time, Cancel keeps the bill),
refund rules + refund screen, printer (text rows for 32 / 48 columns, ESC/POS bytes, ASCII check, 1-bit raster,
settings, every printer error, Sinhala receipt picture at 384 / 576 dots), push routing (permission and business
checks, channels) and the crash-report id hash.

## 2. Offline day (2026-12-09, Android 14 emulator, owner, English)
Airplane mode on; 1 new customer + 10 bills (OFF-1541-20261209-0002 ... 0011) made offline; internet back on.

| Expected | Result |
|---|---|
| Every bill reaches the server once | 9 of 10 bills became INV-2026-0002 ... 0010, each once (checked with the API). |
| Offline customer created once, bills linked to it | Yes, once; its bill used the real customer id. |
| No duplicates after retries / Sync now | None. |
| A timed-out bill is never re-sent by itself | Correct: OFF-...-0004 timed out right after reconnecting (slow server) and became "Check needed". |
| Tester checks the web before "It is on the server" | **Failed by the tester**: "It is on the server" was tapped without checking, so OFF-...-0004 was never sent. |

Fix (commit `de633ff`): the card shows the amount and time, and "It is on the server" opens a confirm dialog that
repeats the bill number, amount and time (widget test added). The lasting fix is backend idempotency
(BACKEND_QUESTIONS Part 12 A1): then a timed-out bill can be re-sent safely.
Bugs found and fixed during the day: Sync now waited for the back-off time (`f1b0916`, `bed0b13`).
Server check (2026-12-11, backend API, QA Test Salon Dec2 owner): INV-2026-0002 ... 0010 each appear **exactly once** in Ledger > Income and once in Ledger > Transactions, each Rs. 1,451.00 cash, payment "successful" (1,451 = the price of the salon's only service). No missing or duplicated bill. The API does not give the invoice id from the ledger, so the item lines were not read one by one.

## 3. Printer
No Bluetooth printer was available, and the emulator has no Bluetooth. Checked: the bytes sent (tests), the
Sinhala bill picture at 58 and 80 mm (tests), the Sinhala 58 mm test receipt in the release build (Preview page), every error message, and that
a failed print never blocks the sale. **Real printer test is open** (HANDOVER_1.2.0 section 5).

## 4. Push + crash reports
No `google-services.json` yet: checked that the app starts and works with Firebase off (no prompt, no errors).
**Live test is open** until Firebase is set up.

## 4b. Emulator notes
- 2026-12-10: the Android 17 preview emulator (API 37) installed the APK over an old one but could not start it ("Activity class does not exist"). 2026-12-11: after a clean uninstall + install the same APK starts there (language screen, no errors). Android 14 emulator: install, start (1.7 s), login as the QA owner, Dashboard / POS / Appointments / Products, no crash or app error in logcat.
- Firebase off, debug log: `Failed to load FirebaseOptions from resource` once at start (expected, handled).

## 5. Open (needs the owner / a real device)
- Optional: look at INV-2026-0002 ... 0010 in the web app (the API check above already found each once with the right amount).
- Real Bluetooth printer 58 mm + 80 mm, Sinhala receipt.
- Push + Crashlytics after Firebase setup.
- A real Android 16 phone (the Android 17 preview emulator is unstable).
