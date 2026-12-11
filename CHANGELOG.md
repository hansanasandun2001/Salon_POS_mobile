# Changelog

## 1.2.0+7 (2026-12-10)

- Offline POS: sales (walk-in or a saved appointment, cash or card) and new customers work with no internet. They get an offline number (OFF-<phone>-<date>-<n>), a receipt, and are sent by themselves when the internet is back (Idempotency-Key + client time, oldest first, back-off). Header badge + "Offline bills" screen: Sync now, Send again, Delete (never-accepted bills only, owner), notes for negative stock / changed price.
- Offline safety: a bill whose send timed out is "Check needed" and is never re-sent by itself. "It is on the server" now asks first and shows the bill number, amount and time (offline day: a wrong tap had lost one bill). Logout / session expiry no longer delete unsent bills.
- Offline lists: Customers, Staff, Products, Services, Appointments and Ledger show the last copy when offline (read-only; create / edit buttons say "needs internet").
- Bluetooth printer: Settings > Printer (paired printer, 58 / 80 mm, print after every sale, 1-3 copies, test print, preview). English prints as text; Sinhala / Tamil print as a picture. Print buttons on the receipt and the refund receipt; any printer problem is a message with Retry and never blocks the sale.
- Refunds (full / partial by items, reason, 7 days, refund receipt): built and tested against a fake; OFF in this release until the backend confirms item refunds (BACKEND_QUESTIONS Part 12 B).
- Push notifications + crash reports (Firebase): code ready (token register / unregister, 3 channels, tap opens the screen if allowed, asked once after login with an explainer; crash reports release-only with a hashed business id). OFF until the owner adds google-services.json (docs/FIREBASE_SETUP.md).
- Android: new permissions POST_NOTIFICATIONS, BLUETOOTH_CONNECT, BLUETOOTH_SCAN (never for location); BLUETOOTH / BLUETOOTH_ADMIN only on Android 11 and older.
- Libraries: print_bluetooth_thermal 1.2.5, firebase_core 5.2.0, firebase_messaging 17.1.0, firebase_crashlytics 6.1.0, flutter_local_notifications 23.0.4 (+ core library desugaring).

## 1.1.2+6 (2026-12-09)

- Dashboard: the 4 summary cards are simpler: no trend ring, no "Total Count" pill, no "Appointment rate" line. Value + "vs yesterday" change pill only; all cards the same height in en / si / ta.
- Navigation: bottom nav has 4 tabs (Dashboard, Appointments, POS, Products). "More" is gone; every page is in the ☰ side drawer, which now starts with your name + role (opens Profile).
- Drawer: the date / time row no longer overflows at 360 dp with big fonts in Sinhala / Tamil.
- Profile: "Delete my account" (password confirm). Waits for the backend endpoint; until then it says "not available on the server yet".
- Android: target API 36 pinned (Google Play rule since 2026-08-31).
- Drawer: the Android Back button closes the open drawer (before, it did nothing).
- Dashboard: a single summary card (e.g. a staff user who may see only Customers) uses the full width.
- Password reset: after "Resend code" the screen keeps showing the e-mail ("sent to ." before).
- Security: one-time warning on rooted phones; the refresh answer is never logged; signing values trimmed.
- POS: Back during a payment stays on the screen; haptics on the payment result.
- Look: content-shaped skeletons, loading fades, Android 12+ plum splash, themed icon, accessibility labels, 48 dp cart buttons, tabular digits.
- Faster start: saved language and theme are read in parallel (cold start 1.62 s -> 1.30 s on API 34).
- Libraries: go_router 18.2.0, local_auth_android 2.3.2.

## 1.1.1+5 (2026-12-03)

- Login lock: a 429 with no time now waits 5 minutes (was 1 minute for a plain 429); tests updated.
- CI: Android NDK pinned (28.2.13676358), Gradle + NDK cached, the release build retries once. The first PR #5 build had failed while downloading the NDK.
- Dependencies: go_router 18.1.5, local_auth_android 2.3.1 (the other upgrades were tried and reverted, see docs/DECISIONS.md).
- Web Orders live test skipped (web store bug), see docs/TEST_REPORT_2026-12-03.md.
- Login (from PR #5): after "too many attempts" (HTTP 429, or the server's lock error after 5 wrong passwords) the app shows "Too many attempts. Try again in 4:09 minutes" (en / si / ta) with a live countdown, and the Sign in button and the keyboard Done key stay disabled until it ends. The wait comes from the server's `Retry-After` header or the text of the error; if neither is there: 5 minutes (the backend confirmed: lock and rate limit both answer 429 with no `Retry-After`).

## 1.1.0+4 (2026-12-03) - release 1.1.0 final

Fixes from the owner's phone
- Never letterboxed on tall (20:9) phones: resizeable activity, max aspect 2.4, drawing into the camera cutout; language / theme changes only redraw (no restart). Phone-side "full screen apps" settings are in `docs/PHONE_CHECKLIST.md`.
- Bottom nav: short labels per language (Tamil முகப்பு · முன்பதிவு · POS · பொருட்கள் · மேலும்) that never touch, tested at 360 dp and font 1.3.
- Lists with an "+ Add" button: the last card scrolls fully above the button.
- Dropdowns use the full field width (no "அனை…").
- Login: e-mail keyboard with autofill, Next jumps to the password, spaces trimmed.
- Dashboard chart cards: title and chip share a row only when the title fits (max 2 lines), else the chip goes under it - same in every language.
- Global search: order / invoice numbers ("ORD-001") no longer match a phone number; phone search starts at 6 digits.

New
- Appointments: a staff member cannot be double-booked (same day, overlapping time), like the web.
- Role / permission changes apply after the next app start (no new login needed).
- Lock screen blocks screenshots and the Recents preview.

Faster
- Logo file 389 KB → 169 KB and decoded at display size; charts on their own layer.
- Service / staff / product picker lists kept for 2 minutes (refreshed at once after any change or sale).
- Notifications and platform notices load 3 s after start, so the Dashboard loads first.
- Release: arm64 APK for WhatsApp sharing and an AAB for Google Play next to the universal APK.

Safer
- HTTPS-only network security config (system CAs only); no cloud backup or device transfer of app data.
- R8 keep rules for every plugin; obfuscated build with symbols zipped outside git; every text field has a length limit.
- Whole git history scanned: no secrets ever committed.

Project
- README, CONTRIBUTING, LICENSE (proprietary), `.editorconfig`, docs index, PR / issue templates, CODEOWNERS, Dependabot.
- CI: format check, coverage artifact, obfuscated release build. Integration smoke test and frame-time test.
- 48 unused translation keys removed; 0 untranslated si / ta messages.

## 1.1.0+3 (2026-12-03)

- Dashboard % change vs previous period on every summary card (+18% / -5%, "vs yesterday / last week / last month ..."), from the server or computed on the phone.
- Edge-to-edge fix: the app no longer shrinks with black borders on a back swipe; back on a tab goes to the Dashboard, and on the Dashboard "press back again to exit".
- Pages whose first load fails now show the error + Retry instead of loading forever (e.g. Settings > Shared Web); Shared Web shows the public store link with Copy link.
- "Server is slow, please wait..." after 8 s on OTP calls and search; global search shows each group as soon as it arrives.
- Tamil / large font: no more cut-off titles, tab labels or list names on small phones.
- Android 14 and older: the bottom bar now reaches the bottom of the screen (no light strip).
- CI pinned to Flutter 3.47.5.

## 1.1.0 (2026-12-02)

Web parity with the web app of 2026-12-02 (`1612806`).

- Auth: show / hide eye on every password field; 6-character minimum (like the web); forgot password goes back step by step, accepts a pasted code and returns to Login with the e-mail filled in.
- In-app "Create a salon account": 4 steps (owner, OTP, salon, done) with live referral and public-link checks; the new owner lands on the Dashboard.
- Web Orders: list, stats, filters, details, Mark Ready, Cancel, Print / Share bill, and pickup checkout in the POS Terminal.
- POS Terminal: Treatment / Allergy Notes with quick chips (saved on the invoice and shown in the customer's history); Sri Lankan phone check.
- Appointments: List / Calendar view, future bookings cannot be checked out yet, staff filter, "search by" field, Print / Share bill, 10:00 AM default time, alternating day colours.
- Customers: duplicates with the same phone merged into one row, gender filter and sort. Staff: sort.
- Global search in the header; low-stock alert on the Dashboard.
- Sri Lankan phone rules on every phone field.
- Switching business / logging in never shows the previous salon's data; the phone's language wins over the server setting.
- Not in this release: offline checkout, Bluetooth printer, push notifications, refunds.

## 1.0.0 (2026-12-02)

First release of Salora POS Mobile (Android, salon module).

- Login, forgot password, biometric lock (only with a valid saved login).
- Salon POS: dashboard, checkout (works offline, syncs later), customers, services, products, settings.
- Release builds use the live backend URL by default.
- Release signing via `android/key.properties` (falls back to the debug key when missing).
