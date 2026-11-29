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
