# Questions for the backend team

Write the answer under each question, then update `docs/API.md` and tell Claude.

## Q1. `/api/v1/auth/refresh` — ANSWERED 2026-11-29 from openapi.json (see API.md); only the token lifetime default is documented (3600 s)
- Does it expect the refresh token in the JSON body (`{"refresh_token": "..."}`) or in a header?
- What does it return? We assumed `access_token` and `refresh_token` (a new refresh token each time?).
- How long does the access token live?
- **Assumed in code:** body `{"refresh_token": ...}`, response `access_token` (+ optional `refresh_token`).
  Change in `lib/core/network/api_client.dart` → `_refresh()` if different.

## Q2. Error response shape — PARTLY ANSWERED: auth errors are `{"detail": "text"}`. Error `code` field for other endpoints still open
- When a request fails (400/401/422/500), what does the JSON look like?
  We accept `{"detail": "text"}`, `{"message": "text"}` and `{"detail": [{"loc": [...], "msg": "text"}]}`.
- Is there an error `code` field we should use (e.g. `OUT_OF_STOCK`)?

## Q3. Login / register-complete / `/auth/me` response — login, me, refresh DONE (API.md). Still open: real owner vs staff examples, exact role values, full permission key list, register-complete example
- Please paste one real JSON example of each (hide the tokens).
- **Assumed in code** (`lib/core/auth/session.dart` → `Session.fromLoginResponse`):
  `access_token`, `refresh_token`, `user {id, name, email, role}`, `salon {id, name, pos_type}`, `permissions {key: bool}`.
- What are the exact `role` values (`owner` / `staff` / others)?
- What is the POS type field called (`pos_type`? `industry`?) — also Q1 in ARCHITECTURE.md §10.
- What are all permission keys (e.g. `checkout.create`, `dashboard.view`)? We need the full list for the staff gating task.

## Q4. Offline bills / checkout sync (asked 2026-11-28 — needed before Phase 3 sync task)
- Can `POST /api/v1/salon/invoices/checkout` accept an `Idempotency-Key: <uuid>` header and return the SAME invoice
  (not a new one) when the same key is sent again?
- Can it accept `client_created_at` (ISO time) so reports show the real bill time, not the sync time?
- If a product's stock would go below zero, or a price changed while the phone was offline: reject (4xx with a clear
  message) or accept? Which error codes/messages?
- Is there (or could there be) a bulk endpoint to send many bills at once?
- Please share the request body for checkout (JSON example).

## Q5. POS type list (asked 2026-11-28)
- What are the 8–9 POS type keys (we have `salon`, and placeholders `retail`, `restaurant`)? Exact key strings please.

## Q6. Login returns 500 (found 2026-11-28) — ✅ FIXED (checked 2026-11-29: wrong password now gives 401 + JSON)
- `POST /api/v1/auth/login` with `{"email":"test@example.com","password":"wrongpass"}` returns **500 Internal Server Error**
  (plain text, not JSON). We expect **401** + JSON `{"detail": "..."}` for wrong credentials.
- Field names `email` + `password` are accepted (422 lists them as required).
- Please fix, and send one real success response for an owner and one for a staff user (hide the tokens).

## TO SEND - message for backend team
(Not sent yet. Copy everything inside the box and send it in one go. Updated 2026-11-29: login 500 is fixed, thanks.)

```
Hi team, thanks for fixing login. Mobile app (Flutter) still needs these answers:

1. Role values: login returns "role" as a string. What are ALL possible values (owner? admin? salon_manager? cashier?)
   Please send one real login JSON for an owner and one for a staff user (hide the tokens).

2. Full list of permission keys in the "permissions" map (we know: accessPosCheckout, manageServices, manageStaff,
   viewAppointments, viewCustomers, viewFinancialLedger, viewProducts). Which are true for owner? (empty map?)

3. POS type: login/me have no pos_type. Which field says the business is a salon / retail / restaurant?
   Please also list the exact POS type keys.

4. Refresh: is the refresh token rotated (new one each time) or reused? How long does the refresh token live?
   Login says refresh_token can be null - when?

5. Logout: there is no logout endpoint. Should the app call something to revoke the refresh token?

6. Error "code" field: do errors other than {"detail": "text"} exist (e.g. OUT_OF_STOCK)?

7. Offline billing: POST /api/v1/salon/invoices/checkout
   - Can it accept an "Idempotency-Key: <uuid>" header and return the SAME invoice when repeated?
   - Can it accept "client_created_at" (ISO time) so reports show the real bill time?
   - If stock goes below zero or a price changed while the phone was offline: reject or accept? Which errors?
   - Is there a bulk endpoint to send many bills at once?
   - Please share a checkout request body example.

8. Registration (postponed, SMTP): please send a real example of POST /auth/register/complete when ready.

9. Dashboard (/api/v1/salon/dashboard/*): the spec has no example values.
   - Which permission key must staff have to call the dashboard? Does it return 403 without it?
   - Is "revenue" (summary) different from "payments"? (we show revenue as the big number)
   - Do the chart "date" values come as YYYY-MM-DD? Are days with no orders included (as 0)?
   - Are payment-types "type" values fixed keys (cash, card, ...) or free text? We need the list to translate them.
   - The web dashboard cards show a % ring (Revenue 30%, Customers 45%, Sold products 10%) and "Total Count". The summary API only gives `appointment_rate`. Where do the other % and "Total Count" come from? Can the summary return them (e.g. `revenue_percent`, `total_count`)? Until then the app shows no ring except on Appointments.
   - The web has "Orders Based on Products" (charts/product-orders) with a 7-day range and Top lists with a 30-day range: do `period` values `last_7_days` / `last_30_days` exist? (spec lists only today, this_week, this_month)
   - The app sends `from`/`to` (YYYY-MM-DD) for This year / Last 7 days / Last 30 days (same as the web). Please confirm all dashboard endpoints accept `from`/`to`, and that `to` is inclusive.
   - % rings (changed 2026-11-30): the app now shows NO ring for Revenues / Customers / Sold Products, because the percent cannot be calculated exactly. What does the web's % mean (30% / 45% / 10%)? Please add real fields to /summary (e.g. `revenue_percent`, `customers_percent`, `sold_products_percent`, or the previous-period values) and define the formula. Only Appointments has a ring now (`appointment_rate`). Also confirm `from`/`to` works on /summary and that "this_week" starts on Monday.
   - "Total Count" on the Revenues card: the web shows `payments`, but the API sample has `payments` = money (24800.0). Is `payments` a COUNT of payments or an amount? If it is an amount, which field is the payment count?
   - We need an "upcoming appointments" list for the home screen: use GET /salon/appointments with a date filter? Please document its query params and response.

10. Owner role (from the web analysis): the web treats `admin, owner, salon_admin, salon_manager, superuser` as full access, but the exact role value for the salon OWNER is not visible. What does login return for the owner (`owner`? `admin`?). Is `is_superuser` also sent?

11. Tax: the web always sends `tax: 0` and ignores the "tax rate" setting (default 2.5). Does the backend apply tax on checkout? Should the app send tax or leave it 0?

12. Settings stored only in the browser (web localStorage): staff policies, invoice layout / receipt header-footer, notification settings. Will these get backend endpoints? Until then the mobile app cannot read them and will not show them.

13. Server-side filtering / pagination: the web loads whole lists and filters in the browser (customers are capped at 100). For mobile please confirm query params for appointments, customers, services, products, staff, ledger (`search`, `status`, `from_date`/`to_date`, `page`, and `page_size` vs `pageSize`) and the response shape (`{items,total}` or array).

Thanks!
```
