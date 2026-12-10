# Progress - release 1.2.0 (updated 2026-12-10)

Branch `release/1.2.0` (pushed). Version `1.2.0+7`.

## Done
- Offline POS + offline customers + SyncEngine + Offline bills screen + logout guard.
- Offline read of Customers, Staff, Products, Services, Appointments, Ledger.
- Offline day test (9/10; see TEST_REPORT_2026-12-10_1.2.0.md) + "It is on the server" confirm dialog (amount, time).
- Bluetooth printer (58 / 80 mm, Sinhala / Tamil picture mode, auto print, preview).
- Refunds (behind `--dart-define=REFUNDS=true`, off in releases).
- FCM push + Crashlytics code (off until `android/app/google-services.json`).
- CHANGELOG, ROADMAP Phase 12, DECISIONS, BACKEND_QUESTIONS Part 12, HANDOVER_1.2.0.md, test report.

## Remaining
1. DONE: release build (hashes in HANDOVER_1.2.0.md section 1).
2. DONE: integration tests 2/2 on API 34.
3. Open the PR: https://github.com/hansanasandun2001/Salon_POS_mobile/compare/main...release/1.2.0?expand=1
4. Owner: Firebase setup (docs/FIREBASE_SETUP.md), real printer test, web check of INV-2026-0002..0010,
   send BACKEND_QUESTIONS Part 11 + 12.
