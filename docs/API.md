# Backend API (used by the mobile app)

Base URL: set with `--dart-define=API_BASE_URL`. Docs: `<base>/docs` (Swagger). Auth: `Authorization: Bearer <access_token>`.

Copied from the web app's `src/config/api.config.ts` on 2026-11-27. Extra endpoints seen in Swagger: `/api/v1/auth/refresh`, `/api/v1/auth/me`, `/api/v1/auth/switch-salon`.

**Check 2026-11-27:** the live Swagger did NOT list paths for customers, settings, referrals and packages
(the web app calls them), and staff list is `/api/v1/salon/staff/list` there. Confirm with the backend team before building those screens.

Update this file when the backend changes. Claude must not read the web repo for endpoints.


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

## DASHBOARD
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
