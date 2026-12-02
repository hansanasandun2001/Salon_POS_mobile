# Backend API (used by the mobile app)

Base URL: set with `--dart-define=API_BASE_URL`. Docs: `<base>/docs` (Swagger). Auth: `Authorization: Bearer <access_token>`.

Copied from the web app's `src/config/api.config.ts` on 2026-11-27. Extra endpoints seen in Swagger: `/api/v1/auth/refresh`, `/api/v1/auth/me`, `/api/v1/auth/switch-salon`.

**Check 2026-11-27:** the live Swagger did NOT list paths for customers, settings, referrals and packages
(the web app calls them), and staff list is `/api/v1/salon/staff/list` there. Confirm with the backend team before building those screens.

Update this file when the backend changes. Claude must not read the web repo for endpoints.

**Verified 2026-11-29** against the live `/openapi.json` (auth section below) and with real calls
(wrong password → `401 {"detail":"Invalid email or password"}`).


## AUTH
- `LOGIN` → `/api/v1/auth/login`
- `REGISTER_INITIATE` → `/api/v1/auth/register/initiate`
- `REGISTER_VERIFY_OTP` → `/api/v1/auth/register/verify-otp`
- `REGISTER_RESEND_OTP` → `/api/v1/auth/register/resend-otp`
- `REGISTER_CHECK_SLUG` → `/api/v1/auth/register/check-slug`
- `REGISTER_VALIDATE_REFERRAL` → `/api/v1/auth/referral/validate`
- `REGISTER_COMPLETE` → `/api/v1/auth/register/complete`
- `PASSWORD_RESET_INITIATE` → `/api/v1/auth/password-reset/initiate`
- `PASSWORD_RESET_VERIFY_OTP` → `/api/v1/auth/password-reset/verify-otp`
- `PASSWORD_RESET_RESEND_OTP` → `/api/v1/auth/password-reset/resend-otp`
- `PASSWORD_RESET_CONFIRM` → `/api/v1/auth/password-reset/confirm`

### Auth details (real shapes)
**POST `/api/v1/auth/login`** (no token). Body: `{"email": "a@b.com", "password": "..." , "salon_id": "optional"}`.
Response 200 (flat JSON, same shape for `/auth/refresh` and `/auth/switch-salon`):
```json
{
  "access_token": "...", "refresh_token": "... or null", "token_type": "bearer", "expires_in": 3600,
  "user_id": "...", "salon_id": "...", "salon_name": "... or null", "role": "<string>",
  "is_superuser": false,
  "salons": [{"id": "...", "name": "...", "slug": "...", "role": "...", "is_active": true}],
  "permissions": {"viewProducts": true, "manageStaff": false}
}
```
- Has NO user name/email and NO `pos_type`. The app reads name/email from `/auth/me` and uses `salon` as POS type for now.
- Permission keys are camelCase (the web uses `accessPosCheckout`, `manageServices`, `manageStaff`, `viewAppointments`,
  `viewCustomers`, `viewFinancialLedger`, `viewProducts`). Full list: still asked (BACKEND_QUESTIONS).
- Role is a free string. Web rule (we copy it): role containing `admin`, `owner`, `salon_manager` or `is_superuser` = full access; anything else = staff.

**POST `/api/v1/auth/refresh`** (no token). Body `{"refresh_token": "..."}`. Response 200 = same as login.
`refresh_token` may be `null` → keep the old one. Bad token → `401 {"detail":"Invalid authentication token"}`.
Access token lives `expires_in` seconds (default 3600).

**GET `/api/v1/auth/me`** (Bearer). Response 200:
```json
{
  "id": "...", "email": "...", "full_name": "... or null", "phone": "... or null",
  "is_active": true, "is_superuser": false,
  "current_salon_id": "...", "current_role": "<string>",
  "memberships": [{"id": "...", "salon_id": "...", "salon_name": "...", "salon_slug": "...", "role_name": "...", "is_active": true}],
  "permissions": {"viewProducts": true}
}
```
No token → `401 {"detail":"Authentication required"}`.

**POST `/api/v1/auth/switch-salon`** (Bearer). Body `{"salon_id": "..."}`. Response = login response.

**Logout:** there is NO logout endpoint. Logout is on the phone only: delete tokens + session from secure storage.

**Error shape:** `{"detail": "text"}` (422 uses `{"detail": [{"loc": [...], "msg": "...", "type": "..."}]}`).

## DASHBOARD
**Verified 2026-11-29** against the live `/openapi.json`. All are `GET`, Bearer token, same query params:
`period` = `today` | `this_week` | `this_month` (documented values), or `from` / `to` as `YYYY-MM-DD`.
The mobile app sends `period` for Today / This week / This month, and `from`/`to` for This year (Jan 1 → today),
Last 7 days (today−6 → today) and Last 30 days (today−29 → today), like the web (WEB_REFERENCE.md §1.2). `from`/`to` not yet tested on the live API. Top lists also accept `limit` (default 5).
The OpenAPI file has NO real example values and does not say which permission the dashboard needs
(asked in BACKEND_QUESTIONS → TO SEND).

`GET /api/v1/salon/dashboard/summary` →
```json
{"revenue": 24800.0, "appointments": 3, "cancelled_appointments": 1, "appointment_rate": 67,
 "customers": 5, "payments": 24800.0, "sold_products": 2}
```
`GET .../charts/service-orders` and `.../charts/product-orders` → `{"data": [{"date": "2026-11-29", "orders": 3}]}`
`GET .../charts/top-services` → `{"data": [{"name": "Haircut", "orders": 12}]}`
`GET .../charts/top-products` → `{"data": [{"name": "Shampoo", "quantity": 8}]}`
`GET .../charts/payment-types` → `{"data": [{"type": "cash", "amount": 15000.0}]}`
(Example values are made up; field names/types are from the spec.)

**% change vs previous period — LIVE check 2026-12-02 (web `c7fe7d7`):** `summary` now ALSO returns
`revenue_change_pct, appointments_change_pct, customers_change_pct, sold_products_change_pct` (whole numbers, can be
negative or > 100). Returned for **every** call we tried: `period=today|this_week|this_month` AND `from`/`to`
(1 day, 7 days, 30 days, Jan 1 → today). Real sample (`period=this_week`, 2 Dec):
```json
{"revenue":9180.5,"appointments":5,"cancelled_appointments":0,"appointment_rate":100,"customers":7,"payments":9180.5,
 "sold_products":7,"revenue_change_pct":-39,"appointments_change_pct":-55,"customers_change_pct":-36,"sold_products_change_pct":250}
```
What we measured: the server compares with the **FULL previous period** (this week 30 Nov–2 Dec 9180.5 vs the whole
last week 15000 → −39; this month 1–2 Dec 8974.5 vs all of November 15206 → −41; today vs yesterday 6709.5 vs 2265 → 196).
When the previous window is empty it sends **100** (not "new"); both empty → 0. `period=this_year` and `period=yesterday` → 422
(the app keeps `from`/`to`). Each summary call took 3–6 s. The app uses these fields when present and only computes on
the phone (extra `from`/`to` call, same number of days) when a field is missing.

Mobile gating (our own rule, until the backend says otherwise): money cards + payment types need
`viewFinancialLedger`; booking cards + chart + top services need `viewAppointments`; customers card
`viewCustomers`; sold products + top products `viewProducts`. Owner sees all.

- `SUMMARY` → `/api/v1/salon/dashboard/summary`
- `SERVICE_ORDERS` → `/api/v1/salon/dashboard/charts/service-orders`
- `PRODUCT_ORDERS` → `/api/v1/salon/dashboard/charts/product-orders`
- `TOP_PRODUCTS` → `/api/v1/salon/dashboard/charts/top-products`
- `TOP_SERVICES` → `/api/v1/salon/dashboard/charts/top-services`
- `PAYMENT_TYPES` → `/api/v1/salon/dashboard/charts/payment-types`

## SERVICES
- `BASE` → `/api/v1/salon/services`
- `LIST` → `/api/v1/salon/services`
- `STATS` → `/api/v1/salon/services/stats`
- `SUMMARY` → `/api/v1/salon/services/summary`
- `CATEGORIES` → `/api/v1/salon/services/categories`
- `CATEGORY_BY_ID` → `/api/v1/salon/services/categories/{id}`
- `BY_ID` → `/api/v1/salon/services/{id}`
- `TOGGLE_STATUS` → `/api/v1/salon/services/{id}/toggle-status`

## PRODUCTS
- `BASE` → `/api/v1/salon/products`
- `STATS` → `/api/v1/salon/products/stats`
- `SUMMARY` → `/api/v1/salon/products/summary`
- `CATEGORIES` → `/api/v1/salon/products/categories`
- `CATEGORY_BY_ID` → `/api/v1/salon/products/categories/{id}`
- `BRANDS` → `/api/v1/salon/products/brands`
- `BY_ID` → `/api/v1/salon/products/{id}`
- `TOGGLE_STATUS` → `/api/v1/salon/products/{id}/toggle-status`
- `STOCK_IN` → `/api/v1/salon/products/{id}/stock-in`
- `ADJUSTMENT` → `/api/v1/salon/products/{id}/adjustment`
- `RECORD_SALE` → `/api/v1/salon/products/{id}/record-sale`
- `MOVEMENTS` → `/api/v1/salon/products/{id}/movements`

## APPOINTMENTS
- `BASE` → `/api/v1/salon/appointments`
- `SUMMARY` → `/api/v1/salon/appointments/summary`
- `BY_ID` → `/api/v1/salon/appointments/{id}`
- `STATUS` → `/api/v1/salon/appointments/{id}/status`
- `CANCEL` → `/api/v1/salon/appointments/{id}/cancel`
- `HISTORY` → `/api/v1/salon/appointments/{id}/history`
- `INVOICE` → `/api/v1/salon/appointments/{id}/invoice`
- `CHECKOUT` → `/api/v1/salon/appointments/{id}/checkout`
- `PAYMENTS` → `/api/v1/salon/appointments/invoices/{invoiceId}/payments`

## INVOICES
- `CHECKOUT` → `/api/v1/salon/invoices/checkout`
- `BY_ID` → `/api/v1/salon/invoices/{id}`
- `WHATSAPP` → `/api/v1/salon/invoices/{id}/whatsapp`
- `WHATSAPP_HISTORY` → `/api/v1/salon/invoices/{id}/whatsapp/history`

## STAFF
- `BASE` → `/api/v1/salon/staff`
- `LIST` → `/api/v1/salon/staff`
- `STATS` → `/api/v1/salon/staff/stats`
- `SUMMARY` → `/api/v1/salon/staff/summary`
- `ROLES` → `/api/v1/salon/staff/roles`
- `ROLE_BY_ID` → `/api/v1/salon/staff/roles/{id}`
- `BY_ID` → `/api/v1/salon/staff/{id}`
- `TOGGLE_STATUS` → `/api/v1/salon/staff/{id}/toggle-status`

## CUSTOMERS
- `BASE` → `/api/v1/salon/customers`
- `STATS` → `/api/v1/salon/customers/stats`
- `SUMMARY` → `/api/v1/salon/customers/summary`
- `BY_ID` → `/api/v1/salon/customers/{id}`
- `HISTORY` → `/api/v1/salon/customers/{id}/history`

## LEDGER
- `SUMMARY` → `/api/v1/salon/ledger/summary`

## LEDGER / INCOME
- `BASE` → `/api/v1/salon/ledger/income`
- `STATS` → `/api/v1/salon/ledger/income/stats`
- `SUMMARY` → `/api/v1/salon/ledger/income/summary`

## INCOME / EXPENSES
- `BASE` → `/api/v1/salon/ledger/expenses`
- `STATS` → `/api/v1/salon/ledger/expenses/stats`
- `SUMMARY` → `/api/v1/salon/ledger/expenses/summary`
- `CATEGORIES` → `/api/v1/salon/ledger/expenses/categories`
- `CATEGORY_BY_ID` → `/api/v1/salon/ledger/expenses/categories/{id}`
- `BY_ID` → `/api/v1/salon/ledger/expenses/{id}`

## EXPENSES / TRANSACTIONS
- `BASE` → `/api/v1/salon/ledger/transactions`
- `STATS` → `/api/v1/salon/ledger/transactions/stats`
- `SUMMARY` → `/api/v1/salon/ledger/transactions/summary`
- `BY_ID` → `/api/v1/salon/ledger/transactions/{id}`

## REFERRALS
- `BASE` → `/api/v1/salon/referrals`
- `SUMMARY` → `/api/v1/salon/referrals/summary`

## SETTINGS
- `GENERAL` → `/api/v1/salon/settings/general`
- `RESET_GENERAL` → `/api/v1/salon/settings/general/reset`
- `LOGO` → `/api/v1/salon/settings/logo`
- `SHARED_WEB` → `/api/v1/salon/settings/shared-web`
- `SHARED_WEB_PUBLISH` → `/api/v1/salon/settings/shared-web/publish`
- `SHARED_WEB_UNPUBLISH` → `/api/v1/salon/settings/shared-web/unpublish`

## PACKAGES
- `BASE` → `/api/v1/salon/packages`
- `REQUEST_UPGRADE` → `/api/v1/salon/packages/request-upgrade`


---
## Screen endpoints used by the app (added 2026-11-30)
**How this was checked:** from the live public `GET /openapi.json` (request bodies, query params and TYPED responses). It was NOT checked with a logged-in call (no test login was available), so every item below marked **(untyped)** has no response schema in the spec and the app reads it with tolerant parsing (`lib/core/data/json_read.dart`) from the web analysis. Open questions: BACKEND_QUESTIONS.md → TO SEND → Part 2.
Lists: query `page`, `page_size`, `search` + filters. Response `{items:[...], page, pageSize, total}` (typed) or a bare array; the app accepts both (`parsePage`).

| Screen | Calls (all `/api/v1/salon/...`) | Typed? |
|---|---|---|
| Customers | `GET customers?page&page_size&search`, `GET customers/stats`, `GET customers/{id}/history`, `POST customers`, `PUT customers/{id}`, `DELETE customers/{id}` body `{name, phone, email, gender}` | **untyped** |
| Services | `GET services?page&page_size&search&category&is_active` → `{items:[{id,name,category,durationMinutes,price,description,isActive}]}`; `POST/PUT services[/{id}]` `{name,category,durationMinutes,price,description,isActive}`; `PATCH services/{id}/toggle-status`; `DELETE`; `GET services/categories` → `[{id,label,value}]` | typed |
| Staff | `GET staff?page&page_size&search&status` → `{items:[{id,name,role,email,phone,commissionRate,status,canAccessPos,bio...}]}`; `POST/PUT staff[/{id}]` `{name,role,email,phone,commissionRate,status,canAccessPos,bio,password?}`; `PATCH staff/{id}/toggle-status`; `DELETE`; `GET staff/roles` → `[{label,value,permissions}]` | typed |
| Products | `GET products?page&page_size&search&category&brand&stock_status&status` → `{items:[{id,name,sku,category,brand,costPrice,sellingPrice,stock,lowStockLevel,status,...}]}`; `POST/PUT products[/{id}]`; `PATCH products/{id}/toggle-status`; `POST products/{id}/stock-in {quantity,note}`; `POST products/{id}/adjustment {type:damaged|lost|correction,quantity,reason}`; `GET products/{id}/movements`; `GET products/categories` | typed |
| Appointments | `GET appointments?page&page_size&search&status&date_from&date_to&staff_id`; `POST appointments` `{customer_name,customer_phone,assigned_staff_id,appointment_date,start_time,notes,booking_source,services[{service_id,name,unit_price,duration_minutes,quantity}]}`; `PATCH appointments/{id}`; `PATCH appointments/{id}/status {status,reason?}`; `POST appointments/{id}/cancel {status,reason?}`; status values `Open, Approved, In Progress, Done, Cancelled` | request typed, **response untyped** |
| Checkout | `POST invoices/checkout` (walk-in) and `POST appointments/{id}/checkout` body `{appointment_id?,customer_name,customer_phone,include_appointment_services,additional_services[{service_id,quantity}],products[{product_id,quantity}],discount,tax,payments[{method,amount,reference?}],notes}`; `GET invoices/{id}`; `GET invoices/{id}/pdf`, `.../receipt-pdf`; `POST invoices/{id}/refund {amount,reason}` (no UI yet) | request typed, **response untyped** |
| Ledger | `GET ledger/income`, `ledger/expenses`, `ledger/transactions` (`page,page_size,search,start_date,end_date`) → typed items; `GET ledger/{income,expenses,transactions}/summary` → `{totalIncome,serviceIncome,productIncome}` / `{totalExpenses,thisMonth,expenseCategoriesCount}` / `{totalTransactions,totalReceived,totalRefunded}`; `POST/PUT/DELETE ledger/expenses[/{id}]` `{title,category,amount,paymentMethod,date,description}`; `GET/POST/PUT/DELETE ledger/expenses/categories` | typed |
| Notifications | `GET notifications` → `{items:[{id,type,title,message,timestamp,read,link,priority}], unread_count}`; `POST notifications/{id}/read`; `POST notifications/read-all` | list typed |
| Packages | `GET packages` → `{plans:[{id,name,price_monthly,price_yearly,max_staff,max_services,features,is_popular}], current_subscription:{plan_id,plan_name,billing_cycle}}`; `POST packages/request-upgrade {plan_id,billing_cycle,notes}` | typed (request: untyped response) |
| Settings | `GET/PUT settings/general` `{salon_name,phone,email,address,tax_rate,opening_time,closing_time,...}`; `GET referrals/summary` | typed |
| Profile | `GET /api/v1/auth/me` (memberships), `POST /api/v1/auth/switch-salon {salon_id}` | typed |

Not in the app yet: logo upload, refunds, staff roles/permission editor, invoice PDF download, `POST ledger/income|transactions`.


---
## LIVE check (2026-11-30, real test login, nothing written about the login)
Checked with a logged-in call: login, appointments (list), customers (list, stats, history), services, staff, products, ledger income/expenses/transactions + summaries, notifications, packages, settings/general, staff/roles, dashboard summary + charts, `POST invoices/checkout` (walk-in) and `GET invoices/{id}`.
- Lists: appointments return `{items,page,page_size,total}` (snake_case fields); customers/services/staff/products/ledger return `{items,page,pageSize,total}` (camelCase). `page_size=100` works. `date_from/date_to` filter works; `from_date/to_date` is ignored.
- Appointment item: `id, appointment_number, customer_id, customer_name, customer_phone, assigned_staff_id, staff_name, appointment_date, start_time, end_time, status, booking_source, notes, has_invoice, invoice_id, invoice_number, services[{id,name,quantity,unit_price:"85.00" (string),duration_minutes}]`. There is NO total_amount (app sums the services).
- Customer history item (camelCase): `id, appointmentId, invoiceId, appointmentNumber, invoiceNumber, date, serviceName, staffName, price, durationMinutes, status`. Stats: `totalCustomers,totalVisits,totalRevenue,avgSpendPerCustomer`.
- Checkout response matches the app (`id, invoice_number, subtotal, discount, tax, total, paid, outstanding, payment_status, pdf_url, salon{}, customer{}, items[{description,quantity,unit_price,line_total}], payments[]`).
- Dashboard charts accept `from`/`to` (period names like week/last_7_days are rejected with 422).


---
## Added 2026-12-01 (web parity Dec 2026, from WEB_REFERENCE d424053; not yet live-checked)
- `GET/PUT /api/v1/salon/settings/layout` - receipt layout (`selected_invoice_template, compact_density, show_logo_on_receipt, show_specialist_on_receipt, show_appointment_duration, receipt_header, receipt_footer`).
- `GET/PUT /api/v1/salon/notifications/preferences`, `POST .../preferences/reset` - 9 fields (WEB_REFERENCE 3.8.4).
- `DELETE /api/v1/salon/notifications/{id}`, `DELETE .../notifications/clear`.
- `POST /api/v1/salon/settings/general/reset`, `POST/DELETE /api/v1/salon/settings/logo` (multipart field `file`).
- `POST/PUT/DELETE /api/v1/salon/staff/roles[/{id}]` (roles CRUD, permission matrix).
- `GET /api/v1/super-admin/public/platform-config` (no login).
- `GET /api/v1/salon/invoices/{id}/pdf?download=true&template=modern|thermal|luxury`.

---
## LIVE check 2026-12-01 (master fix task, owner test login)
- Work: settings/general GET/PUT (currency `LKR`, time_zone `Asia/Colombo` as codes), settings/layout GET/PUT, notifications/preferences GET/PUT, staff/roles POST/PUT, products|services|expenses categories POST/PUT/DELETE (`{label, description, active}`), referrals/summary, settings/shared-web GET/PUT/PATCH + publish/unpublish, packages, platform-config, notifications read / read-all / DELETE {id}, appointments POST (now 201 with `total_amount`) and PATCH status, invoices/checkout (INV-2026-0003), auth/refresh (now 200), auth/password-reset/initiate.
- Logo: `POST settings/logo` multipart `file`; allowed `.gif .jpeg .jpg .png .webp` (400 otherwise: "Unsupported file format"); answer `{logo_url:"/uploads/salon_logos/...", message}`; `DELETE settings/logo` → `{logo_url:null}`.
- Broken: `DELETE staff/roles/{id}` → 500; old uploaded logo file → 404 (storage lost). See BACKEND_QUESTIONS Part 6.
- `POST salon/staff` → 403 `{"detail":"Plan limit reached: ..."}` when the plan's `max_staff` is reached.
- `POST auth/password-reset/initiate {email}` → `{success, session_id, masked_email, masked_phone, expires_in, cooldown_seconds, message}`; `verify-otp {session_id,email,otp}` → `{verification_token}`; `resend-otp {session_id,email}`; `confirm {verification_token,email,new_password}`.

---
## Added 2026-12-02 (final parity, live-checked unless noted)
- Registration (no token): `POST auth/register/initiate {full_name,email,phone,password,referral_code?}` -> `{success,session_id,masked_email,masked_phone,expires_in,cooldown_seconds,message}`;
  `POST auth/register/verify-otp {session_id,email,otp}` -> `{verified,verification_token}`; `POST auth/register/resend-otp {session_id,email}` -> new `session_id`;
  `GET auth/register/check-slug?slug=` -> `{available,slug,message}`; `GET auth/referral/validate?code=` -> `{valid,referral_code,referrer_name?,reward_hint?,message}`;
  `POST auth/register/complete {verification_token, full_name, email, phone, password, referral_code?, salon_name, slug?, salon_phone?, salon_email?, address?, city?, district?, salon_type?, currency, timezone}`
  -> `{access_token, refresh_token?, user{id,email,full_name,role}, salon{id,name,slug,referral_code,currency,timezone}}`. Live: works; OTP calls are slow (16-40 s).
- Web orders: `GET salon/orders?status=&search=&page=&page_size=` -> `{items,total,page,page_size}` (item: `id, order_number, customer_id, customer_name, customer_phone, customer_email?, invoice_id, total_amount, status Pending|Ready|Completed|Cancelled, notes, items_count, items[{product_id,product_name,quantity,unit_price,line_total}], created_at "YYYY-MM-DD HH:MM"`);
  `GET salon/orders/{order_ref}`; `PATCH salon/orders/{order_id}/status {status}` (not live-tested).
- Checkout body also takes `order_id`, `customer_id`, `notes` (max 1000) (openapi `UnifiedCheckoutRequest`).
- `GET salon/invoices/{id}` is used for "Print / Share bill" on appointments and web orders.
- Customers list: `gender` filter works; `sort_by` accepted but its order is unclear (app sorts on the phone).
- Appointments list: `date_to` and `staff_id` are sent (calendar month, staff filter).
