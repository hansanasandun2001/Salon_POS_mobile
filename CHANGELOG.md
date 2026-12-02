# Changelog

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
