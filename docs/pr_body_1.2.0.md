## Salora POS 1.2.0 (version 1.2.0+7)

Release branch `release/1.2.0` -> `main`.

### What is new
- **Offline POS**: sales (walk-in or saved appointment, cash or card) and new customers work with no internet. Each
  bill gets an offline number `OFF-<phone>-<date>-<n>` and a receipt, and is sent by itself when the internet is
  back (`Idempotency-Key`, oldest first, back-off). Header badge + "Offline bills" screen (Sync now, Send again).
- **Offline safety**: a bill whose send timed out is "Check needed" and is never re-sent by itself; "It is on the
  server" asks first (amount, time). Logout never deletes unsent bills.
- **Offline lists**: Customers, Staff, Products, Services, Appointments, Ledger (read-only copy).
- **Bluetooth receipt printer** (58 / 80 mm). English as text, Sinhala / Tamil as a picture. Auto print, 1-3 copies,
  test print, preview. A printer problem never blocks a sale.
- **Refunds**: built and tested, switched OFF in releases (`--dart-define=REFUNDS=true`) until the backend answers
  `docs/BACKEND_QUESTIONS.md` Part 12 B.
- **Push notifications (FCM) + Crashlytics**: built, OFF until `android/app/google-services.json` exists.
- Android permissions: `POST_NOTIFICATIONS`, `BLUETOOTH_CONNECT`, `BLUETOOTH_SCAN` (never for location);
  `BLUETOOTH` / `BLUETOOTH_ADMIN` only on Android 11 and older.

### Tests
- `flutter analyze`: no issues.
- `flutter test`: all unit and widget tests pass.
- Integration tests on an Android emulator: app smoke test, and login -> POS sale -> receipt -> logout.
- Offline day (test salon): 9 of 10 bills reached the server once as INV-2026-0002 ... 0010
  (`docs/TEST_REPORT_2026-12-10_1.2.0.md`).

### Still open (not blocking the merge)
- Backend answers for idempotency, refunds and push: `docs/BACKEND_MESSAGE.md`.
- Owner: Firebase setup (`docs/FIREBASE_SETUP.md`), a real printer test print, Play Data safety form
  (`docs/PLAY_DATA_SAFETY.md`), Play Store upload of `app-release.aab`.

Handover for the Play team: `docs/HANDOVER_1.2.0.md`.
