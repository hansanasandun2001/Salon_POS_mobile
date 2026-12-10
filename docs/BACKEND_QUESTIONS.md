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

## TO SEND - final list for backend team
(Not sent yet. Copy each box and send. Part 1 = older questions. Part 2 = new, found on 2026-11-30 while building every screen, grouped by screen. Updated 2026-11-30.)

### Part 1 - earlier questions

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

### Part 2 - new, by screen (2026-11-30)
Note: the mobile developer had NO test login this session, so the answers could not be checked on the live server. We read the live `/openapi.json` (public) instead. In many places the spec says the response is just `{}` (no fields), so we need real examples.

```
Hi team. We built all the mobile screens from /openapi.json. Please answer, grouped by screen:

0. GENERAL
 a) Many responses have NO schema in /openapi.json (response is "{}"): GET/POST/PATCH /salon/appointments (list item + detail),
    POST /salon/appointments/{id}/checkout, POST /salon/invoices/checkout, GET /salon/invoices/{id}, GET/POST .../appointments/{id}/invoice,
    GET /salon/customers (+ /stats, /{id}/history), POST /salon/notifications/*/read, POST /salon/packages/request-upgrade.
    What we need: one real JSON example for each (hide tokens). We guessed the fields from the web code (snake_case: appointment_number,
    customer_name, appointment_date, start_time, total_amount, invoice_id ...). Please confirm or correct.
 b) The spec lists duplicate old paths without "v1" (/api/salon/..., /api/public/salons/...). Which set is the real one? We use /api/v1/salon/*.
 c) List endpoints: we send page + page_size (+ search, status ...). Confirm the response is {items,total,page,page_size} everywhere
    and that page_size=100 is allowed. Appointments in the spec use date_from/date_to, the web uses from_date/to_date: which one is real?

1. APPOINTMENTS (/salon/appointments)
 - We send GET ?page&page_size&search&status&date_from&date_to. Status values we send: Open, Approved, In Progress, Done, Cancelled. Correct?
 - Create: POST body (from the web): customer_name, customer_phone, assigned_staff_id, appointment_date, start_time "HH:MM:SS", notes,
   booking_source "walk_in", services[{service_id,name,unit_price,duration_minutes,quantity}]. Does the server find/create the customer by phone? Is there a customer_id option?
 - Does the server block two bookings for the same staff at the same time (409?). The web only checks on the phone.
 - Cancel: POST /appointments/{id}/cancel needs body StatusUpdate {status, reason}. We send {"status":"Cancelled","reason":"..."}. Is "status" really required there?
 - After POST /appointments/{id}/checkout is paid, does the SERVER set the appointment to "Done", or must the app call PATCH .../status Done?
   (Web rule: Done is allowed only after an invoice exists.)
 - Which permission keys does the server check for create / edit / cancel? (web has createAppointments, editCancelAppointments, checkoutAppointments but never uses them).

2. CUSTOMERS (/salon/customers)
 - Not typed in the spec. We send GET ?page&page_size&search, POST/PUT {name, phone, email, gender}, DELETE. Please confirm fields, the gender values
   (female, male, other, prefer_not_to_say) and that DELETE works for a customer who has visits (409?).
 - GET /customers/stats: confirm fields totalCustomers, totalVisits, totalRevenue, avgSpendPerCustomer.
 - GET /customers/{id}/history: confirm item fields (appointment_number, invoice_number, date, service_name, staff_name, price, status).
 - Is "manageCustomers" checked by the server? (web never checks it)

3. SERVICES (/salon/services)
 - Spec is typed (good). It needs permission manageServices to even LIST. A cashier/receptionist needs the service list to book and to sell.
   Please allow a read-only list for anyone who has viewAppointments or accessPosCheckout (or tell us a different endpoint, e.g. /services/list).
 - We send PUT with the full body and PATCH /{id}/toggle-status (no body). OK?

4. STAFF (/salon/staff)
 - Same problem: listing staff needs manageStaff, but the appointment form and POS need a staff list for receptionists. Please add a read-only staff list for them.
 - Create: password is optional. If we send a password, does the server create a login user for that staff? What email is used? Minimum password length (we check 8)?
 - Roles: GET /staff/roles returns {label,value,permissions}. Is "value" what we must send as `role`?
 - Status values we send: active, inactive (toggle). The web also has on_leave, break. Confirm.

5. PRODUCTS (/salon/products)
 - Query "stock_status": what exact values? We send in_stock, low_stock, out_of_stock (guess from the web).
 - POST /products/{id}/adjustment {type: damaged|lost|correction, quantity, reason}: is quantity positive (we send positive) or signed? For "correction" can stock go up?
 - Stock-in sends {quantity, note}. Are costPrice/supplier kept when we omit them?
 - Does checkout reduce stock on the server? We assume yes (the web has no call).
 - Which permission does the server need for create/edit/stock (manageInventory)? Staff with only viewProducts can look; we hide the buttons.

6. POS TERMINAL / CHECKOUT (/salon/invoices/checkout, /salon/appointments/{id}/checkout)
 - We send: {appointment_id?, customer_name, customer_phone, include_appointment_services, additional_services:[{service_id,quantity}],
   products:[{product_id,quantity}], discount, tax:0, payments:[{method,amount}], notes}. The web also sends name/price per line; the spec only has ids + quantity.
   Does the server use its own prices (we assume yes)? Is customer_name required for a walk-in?
 - What do we get back? We read: id, invoice_number, subtotal, discount, total, paid, outstanding, payment_status, customer{name,phone}, items[{description,quantity,unit_price,line_total}].
   Please confirm.
 - Payment methods: cash, card, bank, digital. Are all four accepted? (ledger only knows cash/card/bank)
 - Receipt for sharing: is GET /invoices/{id}/receipt-pdf public or does it need a token? We want a shareable link/PDF for WhatsApp.
   Please return a signed public receipt URL in the checkout response.
 - Refund: POST /invoices/{id}/refund exists. Which permission (processRefunds)? We have not built a refund screen yet; tell us the rules (full/partial, stock back?).
 - Offline billing questions are in Part 1 (item 7).

7. LEDGER (/salon/ledger/*)
 - Typed in the spec (good). We use /income/summary, /expenses/summary, /transactions/summary with start_date/end_date.
   Do the summaries honor the dates? (the spec shows no params on expenses/transactions summary)
 - Payment methods: expenses accept bank_transfer, income only cash/card/bank. We show both as "Bank transfer". OK?
 - Income and transactions are read-only in the web. Should the app stay read-only?

8. PACKAGES (/salon/packages)
 - POST /packages/request-upgrade has no response schema. What do we get on success? We show the real error on failure (the web fakes success; we do not).
 - Is there any payment? Right now it is only a "contact me" request. Who contacts the owner?

9. NOTIFICATIONS (/salon/notifications)
 - There is no delete / clear endpoint (the web deletes locally only). Add one? The app can only mark as read.
 - What does "link" contain (a web path?). Please send mobile-friendly deep links (type + id) or tell us the format.
 - Push notifications for the phone (FCM): is there a device-token endpoint? Without it the app only shows notifications when opened.

10. SETTINGS / PROFILE
 - PUT /settings/general works for us with salon_name, phone, email, address, tax_rate, opening_time, closing_time. Is business_hours required when sent partly? Does `language` change anything?
 - Logo upload (POST /settings/logo multipart) and shared-web are not in the app yet. Tell us the max file size / allowed types.
 - There is NO endpoint to edit my own profile (name, phone) or to change my password after login. Please add (e.g. PATCH /auth/me, POST /auth/change-password).
 - Staff policies, invoice layout and notification settings are only in the browser (Part 1, item 12).
 - POST /auth/switch-salon: please confirm it returns a NEW refresh_token and that the old business token stops working.

Thanks!
```


### Part 3 - real issues found on the LIVE server (2026-11-30)
```
Hi team. We tested the live API with a real login. Everything we need works. These are the real problems:

1. Dashboard numbers do not match the ledger. GET /salon/dashboard/summary says revenue 15095 but GET /salon/ledger/income/summary says totalIncome 154
   (and transactions total received 154). Which one is correct? What does "revenue" in the dashboard include?
2. Inconsistent field names: /salon/appointments uses snake_case (page_size, appointment_number) but /customers, /services, /staff, /products, /ledger use camelCase (pageSize, totalVisits).
   Please keep one style, or tell us it will not change (the app now accepts both).
3. GET /salon/appointments items have NO total amount. Please add total_amount (the app only sums the services now). Service lines have no service_id (only id) and unit_price is a string "85.00" - please send a number.
4. GET /salon/customers/{id}/history returns camelCase while the appointment list is snake_case (see 2). Customer list returns serviceHistory: [] always - is it unused?
5. Staff "role" in GET /salon/staff is free text ("senior hair stylist") but GET /salon/staff/roles has values like "admin". Which value must POST/PUT staff send as role?
6. Unknown query values: dashboard charts return 422 for period=week / last_7_days; we use from/to and it works. Please list the allowed period values.
0. (FIXED 2026-12-01: refresh now returns 200) URGENT BUG: POST /api/v1/auth/refresh with a VALID refresh_token returns 500 Internal Server Error (a bad token gives 401, an empty body 422). Access tokens last 1 hour, so after 1 hour the app cannot renew and the user is kicked to login. Please fix.
0b. URGENT BUG: POST /api/v1/salon/appointments returns 500 Internal Server Error for a valid body (customer_name, customer_phone, appointment_date, start_time "10:00:00", services[{service_id,name,unit_price,duration_minutes,quantity}], with or without assigned_staff_id). The app cannot create bookings until this is fixed.
0c. Dashboard "today" looks like UTC: an invoice made at 22:03 UTC on 29 Nov (03:33 on 30 Nov in Sri Lanka) is not in "today" payment-types for 30 Nov. Please use the salon time_zone (Asia/Colombo) for today/week/month.
0d. Dashboard top-services counts appointments, not invoiced services (our walk-in sale of "Aromatherapy Full Body Massage" does not show). Is that intended?
0e. Notifications: only one item exists (payment, read:true). We could not test unread/mark-read because booking notifications could not be created (see 0b). Please confirm POST /notifications/{id}/read is saved per user.
0f. GET /salon/ledger/expenses/summary returns expenseCategoriesCount 0 but there are 4 expenses (the web shows 1 category). Please compute it correctly.
7. POST /salon/invoices/checkout works (INV-2026-0001). Please confirm the app should send customer_name + customer_phone for walk-ins, and that stock is reduced for products.
```

### Part 4 - new (2026-11-30, biometric + parity pass)
```
Hi team. A few more things for the mobile app:

1. Refresh token: the app now offers fingerprint / face unlock. It keeps the refresh token in the phone's secure storage and uses it after unlock. Please confirm how long a refresh token lives and that it is rotated safely. (And fix the 500 on POST /auth/refresh - see Part 3, item 0.)
2. Plan features: please list the exact strings in packages `features[]` (the web matches keywords like "appointment", "pos", "inventory", "shared web"). We want to lock pages the plan does not include.
3. Customers list: which `sort_by` values and which `gender` filter values does GET /salon/customers accept? Same for GET /salon/staff (`role`, `status`, `sort_by`).
4. GET /salon/invoices/{id}/pdf: does it need `template` and `download`? Is a thermal (80mm) template available? We now call ?download=true&template=modern and show the real error if it fails.
5. Push notifications: is there a device-token endpoint (FCM)? The app polls every 45 s for now.
6. Refund rules (Part 2, item 6) are still open: full/partial, stock back, permission key.
7. Logo upload: max file size and allowed types.
```


### Part 5 - new (2026-12-01, web parity Dec 2026)
```
Hi team. The web now uses these endpoints; the mobile app calls them too. Please confirm each exists on the LIVE server (the web swallows errors, so we could not tell):

1. Notifications: DELETE /salon/notifications/{id}, DELETE /salon/notifications/clear, GET/PUT /salon/notifications/preferences, POST /salon/notifications/preferences/reset.
2. Receipt layout: GET/PUT /salon/settings/layout. Does GET /salon/invoices/{id}/pdf?template=modern|thermal|luxury also use the saved layout (header, footer, logo, compact, show stylist, show duration)? Please also return the stylist name and line duration in the invoice JSON so the app can show them.
3. Staff roles: PUT /salon/staff/roles/{id} with {permissions:{...}}. For default roles (id starts "default-") is {id} the right URL key? Can default roles be edited?
4. Push notifications (FCM): POST/DELETE /salon/notifications/device-token {token, platform:"android"}. Is it live? (The app does NOT register a token yet.)
5. Platform config: GET /api/v1/super-admin/public/platform-config - confirm it is public and live.
6. Logo: POST /salon/settings/logo returns {logo_url}: is it relative (/uploads/...)? The app prefixes the API host.
7. Plan features: please send the exact strings in packages features[] (the app matches web keywords: appointment, pos/terminal/checkout, service, product/inventory, customer/client, staff & stylist, role-based security / permissions matrix / staff role, ledger/income/expense, shared web).
8. Still open from before: POST /auth/refresh returns 500; POST /salon/appointments returned 500 (re-test).
```
Re-tested 2026-12-01 (live): items 1, 2 (layout GET/PUT), 3 (roles PUT), 5 (platform-config), 6 (logo_url is relative `/uploads/...`) all work. Item 8: **both FIXED** (refresh 200, appointment create 201 and now returns `total_amount`).

### Part 6 - live test 2026-12-01 (master fix task)
```
Hi team. We tested every Settings option of the mobile app against the live server. Most things work. Real problems:

1. BUG: DELETE /api/v1/salon/staff/roles/{id} returns 500 (empty body) for a custom role with 0 staff
   (id 09ee7ac9-e736-4bf2-b57c-945289453017, "QA Test Role", created by our test). Please fix and delete that role
   (we set it to inactive). POST and PUT on roles work.
2. BUG: uploaded logos disappear. settings/general had logo_url /uploads/salon_logos/logo_..._6504dffc18.png but
   GET {host}/uploads/... returned 404. A fresh upload is served right away, so files are probably stored on the
   App Service's local disk and lost on restart/redeploy. Please store uploads in Azure Blob Storage (or similar).
   (Our test uploaded and then removed a logo, so logo_url is now null; please upload the real logo again.)
3. Logo types: the server allows .gif .jpeg .jpg .png .webp. The web says SVG is allowed too. Which is right?
   The app follows the server (no SVG).
4. Currency / time zone are stored as codes ("LKR", "Asia/Colombo") but the web saves the labels
   ("LKR (Rs.)", "Asia/Colombo (GMT+5:30)"). Please accept / return one format. The app sends the codes.
5. Plan limit: POST /salon/staff returns 403 "Plan limit reached: ... allows up to 10 staff members" for this salon,
   so we could not create a test staff login. Please give us a staff test account with few permissions
   (e.g. only viewAppointments + accessPosCheckout) for QA.
6. Dashboard summary "payments" is money (2200.0, same as revenue) but the web shows it as "Total Count".
   Is there a payment COUNT field? (asked before, Part 1 item 9)
7. Password reset: POST /auth/password-reset/initiate works (same answer for unknown e-mails - good). Please confirm
   the OTP e-mail is really sent on production (we did not test with a real inbox).
```

### Part 7 - live test 2026-12-02 (final parity task, app v1.1.0)
```
Hi team. Mobile app v1.1.0 was tested against the live server. Results:

1. Registration works end to end (initiate -> OTP e-mail -> verify -> complete). TEST DATA TO DELETE:
   salon "QA Test Salon Dec2" (slug qa-test-salon-dec2), owner e-mail hansanasandun2001@gmail.com,
   owner "QA Test Owner", phone 0771234567. Please delete it when you are done.
   Please also send one real register/complete JSON (does it always include refresh_token?).
2. Slow OTP calls: POST auth/password-reset/initiate took 16 s (once > 30 s) and register/initiate ~40 s.
   The app now waits 90 s. Can the e-mail be sent in the background so the call answers fast?
3. Password reset: for an unknown e-mail, initiate answers success (good) but verify / resend then say
   "Password reset session not found". Fine for privacy; just confirm. A full reset with a real inbox was
   not tested (Part 6 item 7 still open).
4. Web Orders: GET salon/orders and GET salon/invoices/{id} work. PATCH salon/orders/{id}/status was NOT
   tested (no Pending order on our test salon). Please confirm the PATCH answer {success, status, message}
   and that checkout with order_id marks the order Completed and links invoice_id.
5. POST salon/invoices/checkout now gets `notes` (treatment / allergy notes) and, for web orders,
   `order_id` + `customer_id`. Please confirm notes are saved and returned in GET customers/{id}/history
   (we read `notes`).
6. GET salon/customers accepts gender and sort_by, but sort_by=visits returns names Z-A, not visits.
   Please list the real sort_by values. The app sorts on the phone for now.
7. Still open from Part 6: DELETE staff/roles/{id} -> 500; uploaded logos lost on restart; currency /
   time zone codes vs labels; staff test account; dashboard "payments" is money; "today" in UTC.
8. Dashboard *_change_pct (new, thanks!): the app now shows them. Please confirm the definition: we measured
   that this_week / this_month compare with the FULL previous week / month (1-2 Dec vs all of November),
   not the same number of elapsed days. Is that intended? And please confirm it uses the salon time zone
   (Asia/Colombo), not UTC.
   When the previous period is 0 you return 100 (e.g. from=to=2026-11-29 -> revenue_change_pct 100 while
   28 Nov had no revenue). The app cannot tell "+100%" from "new". Please send null (or a flag) in that case.
   period=this_year and period=yesterday return 422; the app uses from/to for those.
9. Speed: on 2 Dec, OTP calls took 16-40 s and the header search (5 list calls) ~25 s. On 3 Dec (warm server)
   the same list calls took 0.2 s each, login 2-11 s, dashboard summary 3-6 s. So it looks like a cold start
   (Azure App Service sleeping?). Can "Always On" be enabled, and can the OTP e-mail be sent in the background?
   The app now shows "Server is slow, please wait..." after 8 s and loads each search group on its own.
```

### Part 8 - release 1.1.0 final (2026-12-03)
```
Hi team. Mobile app 1.1.0 (final) is ready. New findings and what is still open:

1. Speed: responses are NOT compressed. GET /openapi.json returns 459 KB plain JSON even with
   "Accept-Encoding: gzip" (no Content-Encoding header). The app already asks for gzip. Please enable
   gzip on the API (FastAPI GZipMiddleware, minimum_size ~1 KB). Lists of 100 items would shrink ~5-10x.
2. Online bookings from the public store (APT-020, APT-021 on Sribees, booking_source "online_website")
   arrive as Open appointments - works. Please confirm a staff member is assigned later by the salon
   (assigned_staff_id is empty).
3. Web orders: Mark Ready / Cancel / checkout with order_id were still not tested live (no Pending
   order existed on our test salon when the app was finished). Part 7 item 4 is still open.
4. Password reset: the full flow now works with a real inbox (initiate -> OTP e-mail -> verify ->
   confirm; new password logs in, old one is refused). Part 6 item 7 is closed.
5. Still open: Part 7 items 1 (delete QA Test Salon Dec2), 2 (slow OTP e-mail), 6 (sort_by),
   7 (roles DELETE 500, logos lost on restart, currency / time-zone format, staff test account,
   "payments" is money, "today" in UTC), 8 (*_change_pct definition, null instead of 100 when the
   previous period is 0), 9 (Always On / cold start). Part 1 item 4 (refresh-token lifetime / rotation).
6. Staff permissions: the app now re-reads GET /auth/me after every start, so when an owner changes
   a role the staff app follows. Please confirm /auth/me always returns the CURRENT permissions of the
   role (not the ones at login time).
```

### Part 9 - login rate limit (2026-12-03) - ANSWERED: 429 for both the 5-wrong-password lock and the 20 / min limit, no `Retry-After` header (items 1-2). App waits 5 min. Items 3-4 still open
```
Hi team. The app now handles the login limits (5 wrong passwords = 5 min lock per e-mail + IP,
20 login requests / min per IP) with a countdown. Please confirm the exact answer so the countdown is exact:

1. Status code and JSON of the 5-minute lock (429? 423? 403? 401 with a text?). We treat 429 and any
   401 / 403 / 423 whose text contains "too many", "locked", "lockout" or "rate limit" as a lock.
2. Please send a `Retry-After: <seconds>` header (or "try again in N minutes" in `detail`) with every
   429 / lock. Without it the app guesses: 5 min for a lock text, 1 min for a plain 429.
3. A fake e-mail (not registered) gets 401 forever (7 tries, no lock). Intended? (Good for privacy.)
4. Does a correct login reset the wrong-password counter? Does the lock also count staff logins?
```

### Part 10 - release 1.1.1 (2026-12-03)
```
Hi team. Short list from mobile app 1.1.1:

1. Login lock: thanks for the answer (429 for the lock and the rate limit, no Retry-After). The app now waits 5 minutes
   on every login 429. If you can, please add `Retry-After: <seconds>` (or "try again in N minutes" in `detail`) so the
   countdown is exact (the rate limit is 1 minute, the lock 5 minutes).
2. Admin account e-mail: please change the e-mail of the admin account (admin@gmail.com) to a real, owned address.
   The mobile developer does not use or change that account; QA uses its own account.
3. Web Orders (web store): the public store's "Add to in-store bag" button does nothing, so no ORD order can be
   created from the store (reported to the web developer). Until then Mark Ready / Cancel / checkout with order_id
   (Part 7 item 4) stay untested on the live server.
```

### Part 11 - release 1.1.2 (2026-12-09)
```
Hi team. From mobile app 1.1.2:

1. Account deletion (needed for Google Play: apps with accounts must let the user delete the account in the app).
   openapi.json has no endpoint for this (only DELETE /super-admin/salons/{salon_id}). Please add:
     DELETE /api/v1/auth/me   (Bearer)   body {"password": "<current password>"}
     -> 204 (or 200) when deleted; the user can never log in again and old tokens stop working.
     -> 403 (NOT 401) with {"detail": "..."} when the password is wrong. A 401 makes the app think the session expired.
   Questions:
   a) What happens to the salon and its data when the OWNER deletes the account (other staff, invoices, customers)?
      Delete the salon too, keep it for N days, or refuse while other staff exist? Please tell us the rule and the
      message to show.
   b) Staff user: delete only the login and the membership, keep the salon data?
   c) Does the backend keep any data after deletion (invoices for tax law)? The company needs this for the Play
      "Data safety" form.
   The app already has the button (Profile -> "Delete my account", password confirm). Until the endpoint exists it
   shows "not available on the server yet" (404/405).

2. Test sale made by mistake in a real salon (please remove it): on 2026-12-09 the mobile app's automated test
   logged in with an account of **Sribees Salon & Spa** (we thought it was a test salon) and made ONE sale:
     INV-2026-0013 - Walk-in Customer - Conditioner (CO-001) x1 - Rs. 2,200.00 - cash - 2026-12-09.
   Please delete or void this invoice (and its ledger income row), and put the 1 Conditioner back in stock.
   The app has no way to delete an invoice. Nothing else was created or changed in that salon.
3. Test account: "QA Test Salon Dec2" no longer logs in ("Invalid email or password"). Did you delete it (Part 7
   item 1)? We need ONE test salon for mobile QA (owner login + we will add a staff user there). Please keep it, or
   tell us which test salon to use.
```

### Part 12 - release 1.2.0: offline POS, refunds, push, crash reports (2026-12-09)
Checked on the live `openapi.json` first. Ready to send:
```
Hi team. For mobile app 1.2.0 (offline sales, refunds, push notifications) we need these answers.

A. Offline sales (POS works without internet, bills are sent later) - BLOCKING the safe sync
1. Idempotency: please accept a header `Idempotency-Key: <uuid>` on
   POST /api/v1/salon/invoices/checkout, POST /api/v1/salon/appointments/{id}/checkout and
   POST /api/v1/salon/customers. Same key again = return the SAME result (no second invoice / customer), HTTP 200.
   (openapi.json today has no such header.) Is the header name OK?
2. Real bill time: please accept `client_created_at` (ISO 8601 with time zone) in the checkout body, so reports and
   the ledger show when the sale happened, not when the phone came back online.
3. Stock: if a product's stock would go below zero, please ACCEPT the sale (allow negative stock) and return a warning
   field, e.g. `"warnings": [{"code": "stock_negative", "product_id": "...", "stock": -1}]`. A sale already paid by
   the customer must never be rejected.
4. Price changed while offline: please accept the price we send (the price the customer paid). Is that possible, or
   does the server always use its own price?
5. Duplicate customer: when POST /customers gets a phone number that already exists in the salon, please return the
   EXISTING customer (200 + its id) instead of an error, or tell us the exact error code so we can link to it.
6. Invoice number: what does the response contain (`invoice_number` like INV-2026-0013)? We show it after sync
   instead of our offline number OFF-<device>-<date>-<seq>.

B. Refunds
7. POST /invoices/{id}/refund takes {amount, reason, payment_id?}. We need item-level refunds: which items and
   quantities. Please add `items: [{type: "product"|"service", id, quantity}]` (or tell us how to do it).
8. Do refunded PRODUCTS go back into stock automatically? (We want yes.)
9. Rules: is there a time limit (we plan 7 days), and does the server check that total refunds <= amount paid?
10. Permission key: `processRefunds` - is it checked by the server for staff?
11. Where do refunds show in the ledger / dashboard revenue (net revenue or a separate line)? GET /invoices/{id}:
    does it list earlier refunds?

C. Push notifications (FCM)
12. POST/DELETE /notifications/device-token exist - thanks. Is a token per user AND per salon (user with 2 salons)?
    Should we unregister on logout (we will) and on salon switch?
13. Which events send a push, and from where: new appointment (also online booking), new web order, low stock?
14. Push payload: please send `data: {type: "appointment"|"web_order"|"low_stock", id: "...", business_id: "..."}`
    (data message, plus a notification title/body in the user's language if possible).
14b. (2026-12-10) The app sends the classic FCM registration token to POST /api/v1/salon/notifications/device-token
    `{token, platform: "android"}` after the user allows notifications, again when the token changes, and calls
    DELETE `{token}` just before logout. firebase_messaging 17 marks this token API as deprecated in favour of a new
    "Firebase Installation ID (FID) direct send". Does your sender (firebase-admin) send to classic tokens? Then we
    keep them. If you prefer FID direct send, tell us and we switch (small app change).
15. Who sends it (backend with a Firebase service account)? We will share the Firebase project with you through a
    safe channel when it is ready - never by chat or e-mail.

D. Crash reports
16. Nothing needed from the backend. FYI: the app will send crash reports to Firebase Crashlytics (no names, phones
    or e-mails; only a hashed business id, app version, phone model).
```
