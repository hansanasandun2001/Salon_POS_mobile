# Salora POS Web — Reference for the Flutter app

Generated on **2026-12-01** from the web repo `anjuparanagama/Salon_POS`, branch `main`, commit `d424053` (2026-12-01 16:58 +0530). This replaces the previous version.
Read-only analysis. Paths are relative to the web repo root. `file:line` = where the fact lives (line numbers can drift by a few lines). **(inferred)** = a guess, not proven by the code.

## What changed in the web since the last WEB_REFERENCE.md (read this first)

| # | Change | Where | What the app should do |
|---|---|---|---|
| C1 | **New notification endpoints**: `DELETE salon/notifications/{id}`, `DELETE salon/notifications/clear`, `POST/DELETE salon/notifications/device-token` (FCM), `GET/PUT salon/notifications/preferences`, `POST salon/notifications/preferences/reset` | src/config/api.config.ts:154-163; src/services/notification.service.ts | Use the real delete / clear-all calls. Register the FCM token (`platform:"android"`). Build the Notification Settings screen on the preferences API (§3.10, §3.8.4). Check each endpoint on the live server first; the web swallows errors, so some may not exist yet |
| C2 | **Layout (receipt) settings now saved on the backend**: `GET/PUT salon/settings/layout` | src/services/settings.service.ts:137-186 | Add a Layout Settings screen; use these values when rendering/sharing receipts (§3.8.3) |
| C3 | **Notification settings now saved on the backend** (preferences API, 9 fields incl. 3 new in-app toggles) | notification-settings/index.tsx; notification.service.ts:10-61 | Add a Notification Settings screen (§3.8.4) |
| C4 | **Plan (package) gating changed**: Staff page needs `staff & stylist` / `staff management` / `stylist management`; new key `staff-settings` needs `role-based security` / `permissions matrix` / `staff role`; Shared Web needs `shared web`. Sidebar hides pages the plan does not allow; locked pages show `PackageLockedView` | src/context/subscription-provider.tsx:76-118; src/App.tsx:93-95; src/pages/settings/index.tsx:112-116 | Copy the exact keyword rules (§2.5) |
| C5 | **Packages**: plans now have `max_products` (default 25), shown as a third limit box | src/services/packages.service.ts; pages/packages/index.tsx | Show staff / services / products limits |
| C6 | **Platform config / announcements**: `GET /api/v1/super-admin/public/platform-config` (no auth) → maintenance banner, dismissible announcements, seasonal theme | src/hooks/use-platform-config.ts; src/layout/main.tsx:39-110 | Show a maintenance/announcement banner at the top of the shell (§3.12) |
| C7 | **Notification dropdown** in the header with mark read, mark all read, remove one, clear all; badge = unread count | src/components/notification-dropdown; src/components/topheader/index.tsx | Same actions in the app (§3.10) |
| C8 | **Toasts** for success/error on login, appointments, customers, checkout | src/components/toast; hooks/*/use-*.ts | Show a SnackBar after every create/update/delete/status change |
| C9 | **Mobile card layouts** for appointments, customers, staff, products, income, expenses, transactions lists (cards < md, table ≥ md). Appointment card: number, date/time, status dropdown (Approve button when pending), client, price, service, specialist, Checkout / Print / View / Edit buttons | pages/*/components/*-list or *-table | Match the card content and buttons (§3.1) |
| C10 | **Share links**: services `SHARE_WEB_URL/services/<slug>`, products `SHARE_WEB_URL/products/<slug>`, public site `SHARE_WEB_URL/salon/<slug>`; all locked without the `shared web` feature | share-services-modal, share-products-modal, shared-web-settings | Add Share buttons on Services and Products |
| C11 | **Logo URL**: relative logo paths (`/uploads/...`) are now prefixed with the API base URL; the invoice template shows the logo image | src/helpers/salon-profile.helper.ts:3-16; components/invoice-template | Resolve relative `logo_url` the same way |
| C12 | WhatsApp receipt text no longer contains the PDF link | hooks/checkout/use-checkout-whatsapp.ts | Text only (or share the PDF file, as the app already does) |
| C13 | Referral settings: the "invite link" box is commented out; only the code, WhatsApp invite and history remain | pages/settings/components/referral-settings | Show code + copy + WhatsApp invite + stats + history |
| C14 | Login/register no longer read `dev_otp` | auth.types.ts, auth.service.ts | Do not depend on `dev_otp` |
| C15 | Bottom nav (web mobile view): tabs **Dashboard, Appt, Services, Products, More**. More drawer: Customers, Staff, Income, Expenses, Settings, Packages, install app, Logout. Header has a **POS** button that opens a fresh checkout | src/components/bottom-nav/index.tsx:100-180; App.tsx:240 | See §6 |

Unchanged since the last version: all salon service files for dashboard, appointments, checkout, customers, services, staff, products and ledger (same request/response shapes), the permission keys and the route guards (except the plan gating above).

## 0. Global facts

| Fact | Value | Source |
|---|---|---|
| Base URL | `VITE_API_BASE_URL` or `VITE_API_URL`, trailing `/` stripped. In dev it is `""` (Vite proxies `/api` and `/uploads`) unless `VITE_DIRECT_API=true` | src/config/api.config.ts:1-10 |
| Other URLs | `SHARE_WEB_URL` = `VITE_SHARE_WEB_URL` / `VITE_PUBLIC_WEB_URL` / default `https://salorashare.netlify.app` (public catalog + online booking). `SALORA_WEB_URL` default `https://salora.lk` | api.config.ts:12-25 |
| Auth header | `Authorization: Bearer <token>` | src/lib/axios.ts:12-20 |
| Token storage | key `salon_pos_token` (localStorage if "Remember Me", else sessionStorage); user in `salon_pos_user` | src/context/auth-provider.tsx |
| Timeout | 15 s | src/lib/axios.ts:9 |
| 401 handling | clears storage and redirects to `/` (unless already on `/`, `/login`, `/register`). **The web has no refresh-token flow** | src/lib/axios.ts:36-54 |
| Content type | JSON. A FormData body is sent as multipart | src/lib/axios.ts:22-29 |
| Error text | `err.response.data.detail` (string). Login hides details containing "traceback" / "internal server" | src/pages/login/index.tsx |
| Login error messages | network: "Unable to connect to Salora. Please check your internet connection and try again."; 401: backend `detail` or "Incorrect email or password. Please try again."; 403: "Your account does not have permission to access the portal…"; 422: "Please enter a valid email address and password."; 429: "Too many login attempts…"; 5xx: "Our service is temporarily unavailable…" | src/pages/login/index.tsx |
| After login | navigate to **`/dashboard`**; toast "Welcome back, <name>!" | src/pages/login/index.tsx |
| List response | `{ items: [...], total }` or a bare array; the web accepts both | src/services/appointments.service.ts:226-232 |
| Languages | `en`, `si`, `ta`; stored in `salon_pos_lng`; fallback `en`. General Settings also saves `language` on the backend | src/lib/i18n.ts; general-settings/index.tsx:170-200 |
| Currency format | `Rs.` + `en-US` grouping, 2 decimals (`Rs.1,113.00`). Negative amounts get a leading `-` | src/helpers/price.helper.ts |
| Dates | API dates `YYYY-MM-DD`; API times `HH:MM:SS` (24h); the UI shows `hh:mm AM/PM` | src/services/appointments.service.ts:58-79,139-146 |
| Phone for WhatsApp | strip non-digits; leading `0` becomes `94`; add `94` if missing (Sri Lanka) | src/hooks/checkout/use-checkout-whatsapp.ts |
| Logout | local only (no API call): clears token, user, `salora_active_subscription` cache and browser caches | auth-provider.tsx:49-63 |

### Endpoints (all under `/api/v1`, `src/config/api.config.ts:27-165`)
`auth/*`, `salon/dashboard/*`, `salon/services*`, `salon/products*`, `salon/appointments*`, `salon/invoices*`, `salon/staff*`, `salon/customers*`, `salon/ledger/*`, `salon/referrals*`, `salon/settings/*` (general, **layout**, logo, shared-web), `salon/packages*`, `salon/notifications*` (incl. **preferences, delete, clear, device-token**), and the public `super-admin/public/platform-config`. Each is detailed below.
New "summary" paths are listed in the config but not called by any page: `salon/services/summary`, `salon/products/summary`, `salon/staff/summary`, `salon/customers/summary`, `salon/ledger/{income,expenses,transactions}/summary`, `salon/ledger/transactions/{id}`.

### Auth endpoints (src/services/auth.service.ts)
| Call | Request | Response |
|---|---|---|
| `POST auth/login` | `{email, password, salon_id?}`. The web never sends `salon_id` | `{access_token, refresh_token?, token_type, expires_in?, user_id, salon_id, role, salon_name?, permissions?: {key: bool}}` |
| `POST auth/register/initiate` | `{full_name, email, phone, password, referral_code?}` | `{success, session_id, masked_email, masked_phone, expires_in, cooldown_seconds, message}` |
| `POST auth/register/verify-otp` | `{session_id, email, otp}` | `{success, verified, verification_token, message}` |
| `POST auth/register/resend-otp` | `{session_id, email}` | `{success, session_id, expires_in, cooldown_seconds, message}` |
| `GET auth/register/check-slug?slug=` | | `{available, slug, message}` |
| `GET auth/referral/validate?code=` (upper-cased) | | `{valid, referral_code, referrer_name?, reward_hint?, message}` |
| `POST auth/register/complete` | `{verification_token, full_name, email, phone, password, referral_code?, salon_name, slug?, salon_phone?, salon_email?, address?, city?, district?, salon_type?, currency?, timezone?}` | `{success, access_token, refresh_token?, token_type, expires_in, user{id,email,full_name?,role}, salon{id,name,slug,phone?,email?,address?,referral_code?,currency,timezone}, message}` |
| `POST auth/password-reset/initiate`, `/verify-otp`, `/resend-otp`, `/confirm` | initiate `{email}`; verify `{session_id,email,otp}`; resend `{session_id,email}`; confirm `{verification_token,email,new_password}` | auth.types.ts |

- `refresh_token` is ignored by the web. The mobile app uses `POST auth/refresh`, which the web never calls (and which currently returns 500, see BACKEND_QUESTIONS.md).
- No profile-edit or change-password endpoint exists in the web (`auth/me`, `auth/change-password` are not in the config).
- Registration defaults: `currency: "LKR"`, `timezone: "Asia/Colombo"`.
- The login user's display name is derived from the email local part (`formatDisplayName`). The backend returns no name at login.
- Login form: email, password, "Remember Me", "Forgot password" (OTP reset modal), link to Register.

---

## 1. Dashboard (`/dashboard`, src/pages/dashboard/index.tsx)

The dashboard has no permission guard. Any logged-in user reaches it (src/routes/index.tsx:54-61).

### 1.1 Filters

| Where | Options (label → value) | Source |
|---|---|---|
| Summary cards | Today `today`, This Week `this_week`, This Month `this_month`, This Year `this_year`. Default `today` | src/pages/dashboard/data/dashboard.mock.ts:18-23, summary-section/index.tsx:10 |
| Every chart/list (each has its own selector) | Last 7 Days `7d`, Last 30 Days `30d`, "This Year" `1y`. Defaults: both trend charts `7d`; top products, top services and payment types `30d` | dashboard.mock.ts:25-29, orders-trend-section/index.tsx:56-57, breakdown-charts-section/index.tsx:59-61 |

- There is no custom date range, no "yesterday" and no shared filter. Each widget has its own.
- All of `dashboard.mock.ts` except the two option lists is unused sample data.

### 1.2 Filter → query params (src/services/dashboard.service.ts:28-65)
All dates are built from the device's local date as `YYYY-MM-DD` (`formatDateIso`, :17-22).

| Filter | Params sent |
|---|---|
| `today` / `this_week` / `this_month` | `period=today` / `this_week` / `this_month` |
| `this_year` (summary) | `from=<Jan 1 of the current year>&to=<today>` |
| `7d` | `from=<today−6>&to=<today>` |
| `30d` | `from=<today−29>&to=<today>` |
| `1y` (labelled "This Year" in the charts) | `from=<today−364>&to=<today>`, i.e. a rolling 365 days. This differs from the summary's `this_year` (Jan 1 to today). Match one or the other deliberately |
| `limit` | only sent for top-products and top-services (web passes 5). Omitted when undefined |

### 1.3 Widgets

| Widget | Call | Response fields used | Source |
|---|---|---|---|
| 4 summary cards (Revenues, Appointments, Customers, Sold Products) | `GET salon/dashboard/summary` + period params | `revenue, payments, appointments, cancelled_appointments?, appointment_rate?, customers, sold_products` | hooks/dashboard/use-dashboard.ts:144-147; types dashboard.types.ts:84-92 |
| Orders Based on Services (bar chart) | `GET salon/dashboard/charts/service-orders` | `data[]: {date:"YYYY-MM-DD", orders}` | use-dashboard.ts:167-171, dashboard.types.ts:94-101 |
| Orders Based on Products (bar chart) | `GET salon/dashboard/charts/product-orders` | same shape | use-dashboard.ts:198-202 |
| Top Products (list) | `GET salon/dashboard/charts/top-products?limit=5` | `data[]: {name, quantity}` | use-dashboard.ts:229-233 |
| Top Services (list) | `GET salon/dashboard/charts/top-services?limit=5` | `data[]: {name, orders}` | use-dashboard.ts:261-265 |
| Payment Types (donut) | `GET salon/dashboard/charts/payment-types` | `data[]: {type, amount}` | use-dashboard.ts:293-297 |

### 1.4 What the backend supplies vs what the web calculates

| Value | Origin | Formula / note | Source |
|---|---|---|---|
| Revenue value | backend | `formatPrice(revenue, {space:true})` gives `Rs. 1,234.00` | use-dashboard.ts:93 |
| "Total Count" on the Revenues card | backend | `payments` (count of payments) | :98 |
| Revenues gauge % | **web** | `revenue>0 ? min(100, round(revenue/50000*100)) : 0`. The 50000 target is hardcoded | :99 |
| Customers gauge % | **web** | `min(100, round(customers/20*100))`. 20 is hardcoded | :123 |
| Sold Products gauge % | **web** | `min(100, round(sold_products/20*100))`. 20 is hardcoded | :135 |
| Appointments gauge % | backend if `appointment_rate` is present, else **web** | `total>0 ? round((total − cancelled_appointments)/total*100) : 0` | :79-87 |
| Appointments `isPositive` | web | `percentage >= 50` | :107 |
| `change` text ("+100%" / "0%") | **fake (web)** | `+100%` when the value is >0, else `0%` (revenue :94, customers :118, sold products :130). Appointments `change` is just the gauge % (:106). Not rendered by the summary UI (summary-section/index.tsx:38-79 shows only title, value, "Total Count", gauge) | use-dashboard.ts |
| "vs yesterday / last week…" subtitle | web label only | no previous-period comparison exists; the backend returns none | :71-77 |
| Chart x labels | web | `"Mon DD"` via `toLocaleDateString("en-US",{month:"short",day:"numeric"})` | :48-62 |
| Trend totals ("N bookings" / "N sales") | web | sum of `orders` over the points | :183, :214 |
| Top Products % | **web** | `round(quantity / sum(quantity of the returned items) * 100)`, a share of the top N only | :237-242 |
| Top Products "revenue" (tooltip) | **fake (web)** | `quantity * 2500` | :241 |
| Top Services % | **web** | `round(orders / sum(orders) * 100)` | :269-274 |
| Top Services "revenue" (tooltip) | **fake (web)** | `orders * 3500` | :273 |
| Bar width in top lists | web | `max(round(pct / maxPct * 44), 7)` px | breakdown-charts-section/index.tsx:117-120 |
| Payment Types % | **web** | `round(amount / sum(amount) * 100)` | use-dashboard.ts:301-306 |
| Payment Types "count/transactions" | **fake (web)** | hardcoded `1` | :304 |
| Payment Types "Total Revenue" | web | sum of `amount` | :313 |
| Donut colors | web | `#2563eb #0ea5e9 #10b981 #f59e0b #8b5cf6 #ec4899` cycled | :28-35 |
| Trend chart tooltip revenue | unused | `revenue` is never populated by the API | orders-trend-section/index.tsx:41-48 |

Flutter implication: the backend has no previous-period delta, no per-item revenue and no payment counts. Show only what the API returns, or ask for backend support.

---

## 2. Roles and permissions

### 2.1 What exists
- **No fixed owner/staff enum is in the web code.** `role` is the raw string from `POST auth/login`. The web upper-cases only its first letter for display (login/index.tsx:84-86) and stores it in `user.role`. Staff roles are dynamic, loaded from `GET salon/staff/roles` (staff.service.ts:86-89).
- **Full access** is granted when `user.role`, lower-cased and trimmed, is one of: `admin, owner, salon_admin, "salon admin", salon_manager, "salon manager", superuser` (auth-provider.tsx:64-81).
- Any other role uses `user.permissions[perm]` from the login response. A missing map means no access (:79-80).
- The exact backend value for the owner is **not visible** in the repo. It is probably `owner` (inferred, because `owner` is in the admin set).
- Role values the web knows for staff (`StaffRole`, staff.types.ts:1-10; DEFAULT_ROLES_META, staff-settings.constants.ts:103-140): `salon_manager, receptionist, cashier, senior_stylist, stylist, colorist, esthetician, nail_technician, barber`. Salons can add custom roles via `POST salon/staff/roles` (staff.service.ts:91-100).

### 2.2 Permission keys (src/pages/settings/types.ts:37-57)
`viewAppointments, createAppointments, editCancelAppointments, checkoutAppointments, accessPosCheckout, applyDiscounts, processRefunds, reprintReceipts, viewProducts, manageInventory, manageServices, viewCustomers, manageCustomers, viewFinancialLedger, manageStaff`

### 2.3 Where the web actually enforces them
Only route-level and sidebar-level checks exist. The finer keys (`createAppointments`, `editCancelAppointments`, `applyDiscounts`, `processRefunds`, `manageInventory`, `manageCustomers`) are **not checked anywhere in the UI** (grep of `hasPermission`: only src/routes/index.tsx and src/components/sidebar/index.tsx:115-182). Whether the backend enforces them is **unknown**.

| Screen | Permission needed | Source |
|---|---|---|
| Dashboard | none | routes/index.tsx:54-61 |
| Appointments | `viewAppointments` | :62-69 |
| Services | `manageServices` | :70-77 |
| Customers | `viewCustomers` | :78-85 |
| Staff | `manageStaff` | :86-93 |
| Products | `viewProducts` | :94-101 |
| Ledger (income, expenses, transactions) | `viewFinancialLedger` | :102-129 |
| Settings (all sections) | `manageStaff` | :130-137, sidebar:182 |
| Packages | none (logged in) | :138-145 |
| Checkout (`/checkout`, `/checkout/:appointmentId`) | `accessPosCheckout` | :146-161 |

Failing the permission check redirects to `/dashboard` silently (:37-39).

### 2.4 Default permission matrix (editor defaults, src/constants/staff-settings.constants.ts:3-89)
✔ = true.

| Key | salon_manager | receptionist | senior_stylist | stylist | cashier |
|---|---|---|---|---|---|
| viewAppointments | ✔ | ✔ | ✔ | ✔ | ✔ |
| createAppointments | ✔ | ✔ | ✔ | ✔ | – |
| editCancelAppointments | ✔ | ✔ | – | – | – |
| checkoutAppointments | ✔ | ✔ | ✔ | – | ✔ |
| accessPosCheckout | ✔ | ✔ | ✔ | – | ✔ |
| applyDiscounts | ✔ | ✔ | – | – | ✔ |
| processRefunds | ✔ | – | – | – | – |
| reprintReceipts | ✔ | ✔ | ✔ | – | ✔ |
| viewProducts | ✔ | ✔ | ✔ | ✔ | ✔ |
| manageInventory | ✔ | – | – | – | – |
| manageServices | ✔ | – | – | – | – |
| viewCustomers | ✔ | ✔ | ✔ | ✔ | ✔ |
| manageCustomers | ✔ | ✔ | – | – | – |
| viewFinancialLedger | ✔ | – | – | – | – |
| manageStaff | ✔ | – | – | – | – |

These are only editor defaults. The effective permissions are whatever the backend returns in `login.permissions` (inferred to come from the role's saved permissions).

Role admin endpoints:
- `GET salon/staff/roles` returns an array of `{id?, label, value, description?, permissions?, active?, staffCount?}`.
- `POST salon/staff/roles` takes `{label, value?, description?, permissions?, active?}`.
- `PUT salon/staff/roles/{id}` takes the same fields.
- `DELETE salon/staff/roles/{id}`.
- Roles whose id starts with `default-` are built-in; the others are custom (use-staff-roles.ts:75).
- Saving the matrix also writes localStorage `sribees_staff_permissions_settings`, which is web-only (staff-settings/index.tsx:141-164).

### 2.5 Other access controls
- **Staff POS login**: `StaffMember.canAccessPos` (sent as both `canAccessPos` and `can_access_pos`) plus a `password`. When enabled, the staff member can log in via `auth/login` with their email and password (staff.service.ts:125-143). The password is optional on edit; blank means unchanged.
- **Subscription (plan) gating** (src/context/subscription-provider.tsx:76-118). Plans come from `GET salon/packages`. The active plan = the plan whose `id == current_subscription.plan_id` or `code == plan_code` (case-insensitive); if there is no current subscription, the **first plan**. `hasFeature(k)` = some string in `activePlan.features[]` contains `k` (case-insensitive). No active plan → every feature is false (only Dashboard and unknown pages stay open).

| Page / key | Allowed when the plan feature list contains |
|---|---|
| Dashboard | always |
| Appointments | `appointment` |
| Checkout / POS | `pos`, `terminal` or `checkout` |
| Services | `service` |
| Products | `product` or `inventory` |
| Customers | `customer` or `client` |
| **Staff settings** (`staff-settings`, roles + permission matrix) | `role-based security`, `permissions matrix` or `staff role` |
| **Staff** page | `staff & stylist`, `staff management` or `stylist management` |
| Ledger (income) | `ledger`, `income` or `expense` |
| Expenses menu item | `expense` (App.tsx:69-79) |
| Shared Web settings, Share services/products | `shared web` |
| Anything else (Settings, Packages) | always |

  - Route guard order: not logged in → login; missing permission → silent redirect to `/dashboard`; plan does not allow the page → `PackageLockedView` ("Upgrade Package" button to `/packages`) (routes/index.tsx:22-43). While the subscription is loading the page is allowed.
  - Sidebar items are filtered by plan (App.tsx:97) and by permission (sidebar/index.tsx:132-140). The Settings card "Staff Settings" is hidden when `staff-settings` is not allowed.
  - The current subscription is cached in localStorage `salora_active_subscription`.
- **Limits** from the plan: `max_staff` (default 1), `max_services` (default 5), `max_products` (default 25), also `max_branches`. Exposed by the provider; enforcement is on the backend (inferred).
- Subscription statuses: `active | trialing | past_due | canceled`. Billing cycles: `monthly | yearly`.

---

## 3. Modules

General pattern: the lists mostly fetch **all** records and then **filter, sort, search and paginate in the browser**. Server query params exist but are rarely used. A mobile client should paginate server-side where the API supports it, which needs verifying against the backend.

### 3.1 Appointments (`/appointments`)
Purpose: book, approve, change status, check out and print for appointments.

| Action | Call | Notes / fields | Source |
|---|---|---|---|
| List | `GET salon/appointments` (the page sends **no params**, index.tsx:31-38) | items normalized: `id, appointment_number, customer_name, customer_phone, assigned_staff_id, staff_name, appointment_date, start_time, status, notes, total_amount, services[{service_id, name, unit_price, duration_minutes, quantity}], invoice_id/has_invoice/invoice_number` | appointments.service.ts:106-232 |
| Supported query params | `search, status, staff_id, from_date, to_date, page, pageSize` (sent raw as `pageSize`, unlike customers' `page_size`) | the page never uses them. Server default page size unknown | :11-19 |
| Create | `POST salon/appointments` | `{customer_name, customer_phone, assigned_staff_id|null, appointment_date, start_time:"HH:MM:SS", notes|null, booking_source:"walk_in", services:[{service_id,name,unit_price,duration_minutes(min 5),quantity:1}]}`. The backend finds the customer by phone or creates it | :299-338 |
| Edit | `PATCH salon/appointments/{id}` | any of `appointment_date, start_time, assigned_staff_id, services[], notes`. The edit button is hidden when status is completed or invoiced | :340-377, appointment-list:277,505 |
| Change status | `PATCH salon/appointments/{id}/status` | `{status: "Open"|"Approved"|"In Progress"|"Done"|"Cancelled", reason?}` | :32-40,379-386 |
| Cancel | `POST salon/appointments/{id}/cancel` `{reason?}` | defined in `use-appointments.ts:155` but I found no UI caller. The UI cancels through the status select | appointments.service.ts:388 |
| Summary | `GET salon/appointments/summary` | `{today,total|total_appointments,cancelled,upcoming|(open+approved),confirmed|approved,inProgress|in_progress,completed|done}`. Fetched, but **the page ignores it** and recomputes the counts from the loaded list | :240-292; index.tsx:204-214 |
| By id | `GET salon/appointments/{id}` | used by checkout deep link | :294 |
| Invoice | `POST salon/appointments/{id}/invoice` (fallback), `POST salon/appointments/invoices/{invoiceId}/payments {amount,method,reference?}` | only for the 404 fallback and `addPayment` | :392-400 |
| History | `GET salon/appointments/{id}/history` is in the endpoint list | no caller found | api.config.ts:67 |

Stat cards, computed in the browser from the list (index.tsx:204-214):
- Today: `date == today`.
- Total: list length.
- Upcoming: `date > today and status != cancelled`.
- Cancelled.
- (confirmed / in_progress / completed are also computed but not displayed.)
- `todayStr` uses `toISOString()`, which is UTC (inferred off-by-one risk near midnight in Sri Lanka).

Filters:
- Search field: Order ID (default), Client Name, Phone, Service, Specialist, All.
- Status: all, confirmed, in_progress, completed, pending, cancelled.
- Staff by name.
- A single date.
- Page size selector, column toggles, CSV export (client side) (appointment-filters/index.tsx:41-87; index.tsx:217-311).

Status mapping (appointments.service.ts:21-40):

| UI value | Backend value | Accepted aliases when reading |
|---|---|---|
| `pending` | `Open` | open, pending |
| `confirmed` | `Approved` | approved, confirmed |
| `in_progress` | `In Progress` | in_progress, inprogress |
| `completed` | `Done` | done, completed |
| `cancelled` | `Cancelled` | cancelled, canceled |

Unknown values map to `pending`.

UI transitions (appointment-list/index.tsx):
- `pending` shows an **Approve** button, which sets `confirmed`. There is no dropdown while pending (:157-160, :235-244, :401-402).
- `confirmed` and `in_progress` show a dropdown (pending, confirmed, in_progress, completed, cancelled) and a **Checkout** button when there is no invoice (:246-255, :466-478).
- `completed` is selectable **only if `hasInvoice`** (payment first) (:175-177, :428-431). A completed appointment is read-only.
- Completed or invoiced appointments show a print / share-bill button.
- Cancelled appointments can only be viewed.

Booking rules in the form (appointment-modal/index.tsx):
- Client name and phone are required (:232-234).
- At least one service is required: "Please select at least one service." (:235-238).
- Total duration is the sum of the services and total price the sum of the services. Both are read-only (:111-131).
- **Conflict check**, client side: same staff and same date, a non-cancelled appointment, and an overlapping window `newStart < aptEnd && newEnd > aptStart`. The existing duration defaults to at least 5 (45 when 0) (:176-228). Submit is blocked on conflict.
- Defaults: date today, time `12:00 AM`, first staff selected (:526-533).
- Only `isActive !== false` services are offered (:380-384).
- Duration is sent as `max(5, value)`, with 15 when missing (appointments.service.ts:311).

Display ids (format-id.helper.ts:9-71): `#APT-001` style. It takes the number from `appointment_number` (digits, zero-padded to 3), or falls back to hashing the UUID. Staff ids display as `#STF-001`. For a UUID id the display is **derived**, not stored (inferred cosmetic).

### 3.2 Checkout / POS (`/checkout`, `/checkout/:appointmentId`, header "POS" button)
Entry points:
- From an appointment, via `?appointmentId=` or `?id=` plus router state (use-checkout.ts:26,166).
- As a fresh walk-in sale from the header POS button (App.tsx:225).
- Bind rule: an appointment with `status == completed` or `hasInvoice` cannot be checked out: "This appointment has already been checked out and paid…" (use-checkout.ts:120-124).

Data loaded: `GET salon/services?page_size=100` (active only), `GET salon/products?pageSize=200` (active only), `GET salon/appointments?pageSize=50`, filtered to `status != completed && !hasInvoice` (use-checkout.ts:140-150).

Cart math (use-checkout-cart.ts:75-105):
- `subtotal` = (appointment services × qty, if "include appointment services") + additional services (price × qty) + products (sellingPrice × qty).
- `grandTotal = max(0, subtotal − discount)`.
- `totalPaid = Σ payments.amount`.
- `balanceDue = max(0, grandTotal − totalPaid)`.
- `changeDue = totalPaid > grandTotal ? totalPaid − grandTotal : 0`.
- Adding a product with `stock <= 0` is refused: `Product "X" is out of stock.` The quantity is capped by stock: `Only N units available for X.` (:46-60).
- Adding the same service or product again increments its quantity.

Discount (checkout-billing-card.tsx:30-76):
- **Absolute amount (LKR)**, not a percentage. Input `min 0`, `max subtotal`.
- Quick buttons 5% / 10% / 15% just fill `round(subtotal × pct)`.
- The discount is invoice-level only (the payload has no per-line discount).

Tax: always `tax: 0` in the payload (use-checkout.ts:233, use-appointment-checkout.ts:283). The "Tax rate" in General Settings is **never applied** by the web checkout.

Payments (checkout-payments-card.tsx:59-73):
- The UI exposes **one payment line**: method `cash | card | bank | digital` (labels Cash, Credit/Debit Card, Bank Transfer, Digital/QR), plus an amount.
- The type also allows `other`, and `reference?`.
- "Cash Full" / "Card Full" fill `grandTotal`.
- **Full payment is mandatory**: Complete is disabled when `balanceDue > 0 || subtotal <= 0`. Error: `Full payment is required before completing checkout. Outstanding balance: Rs.X.` (use-checkout.ts:202-210).
- Overpayment is allowed, shown as "Change to Return". `payments` sent are those with `amount > 0`.

Submit (use-checkout.ts:214-243):
- With an appointment: `POST salon/appointments/{id}/checkout`.
- Without: `POST salon/invoices/checkout`.
- Body (`UnifiedCheckoutPayload`, checkout.service.ts:26-38): `{appointment_id?, customer_id?, customer_name?, customer_phone?, include_appointment_services, additional_services:[{service_id,quantity,name,price}], products:[{product_id,quantity,name,price,sku}], discount, tax:0, payments:[{method,amount,reference?}], notes?}`.
- Response `InvoiceDetailResponse` (:40-92): `id, invoice_number, appointment_id?, customer_id?, subtotal, discount, tax, total, paid, outstanding, payment_status:"Paid"|"Partial"|"Unpaid", pdf_url?, created_at, customer{id,name,phone,email?}, salon{id?,name,phone,email,address,logo_url}, appointment{id, appointment_number, appointment_date, assigned_staff_id, staff_name}, items[{id, item_type:"service"|"product", item_id, description, quantity, unit_price, discount, line_total}], payments[{id,amount,method,reference,created_at}]`.
- **Web-only fallbacks** (the Flutter app should **not** copy them): on 404 from the appointment checkout the web falls back to `POST …/invoice` plus a payments call per payment (checkout.service.ts:118-183). On 404 or 500 from the direct checkout it fakes an invoice locally (`INV-<year>-<rand 1000-9999>`), deducts stock via `POST salon/products/{id}/record-sale {quantity, sale_price, notes}`, and stores it in `localStorage invoice_<id>` (:191-300).
- Customer fields are free text (`clientName`, `clientPhone`); the web sends no `customer_id`.

Receipt / invoice:
- `GET salon/invoices/{id}` (falls back to the localStorage copy).
- `GET salon/invoices/{id}/pdf?download=true&template=<modern|thermal|luxury>` (blob).
- `GET {base}/api/v1/salon/invoices/{id}/receipt-pdf?template=` is a public PDF link. **Changed (Dec 1):** the web no longer puts this link in the WhatsApp text (use-checkout-whatsapp.ts). The WhatsApp message is text only.
- `POST salon/invoices/{id}/whatsapp {recipient_phone, customer_consent, template}` returns `{message_id, provider_message_id?, status, recipient, simulated, note?}`.
- `GET salon/invoices/{id}/whatsapp/history`.
- The WhatsApp API call is wired in `use-appointment-checkout.ts:402`, and the success view mostly uses `wa.me` or WhatsApp Web deep links with a text message (use-checkout-whatsapp.ts:14-62).
- The WhatsApp receipt text format is in use-checkout-whatsapp.ts:23-47.
- Invoice template ids: `modern | thermal | luxury`, default `modern` (layout-settings.helper.ts:3-49). The choice is stored locally in `sribees_layout_settings`.

### 3.3 Customers (`/customers`, permission `viewCustomers`)
| Action | Call | Fields | Source |
|---|---|---|---|
| List | `GET salon/customers?page_size=100` (+ optional `search, gender, sort_by, page`) | `id, name, phone, email, gender, totalVisits|total_visits, totalSpent|total_spent, lastVisit|last_visit, serviceHistory?, createdAt|created_at` | customers.service.ts:56-84; page index.tsx:52-54 |
| Stats | `GET salon/customers/stats` | `totalCustomers, totalVisits, totalRevenue, avgSpendPerCustomer` (snake_case also accepted). The page **shows** these four cards | :86-97; customer-stats/index.tsx |
| History | `GET salon/customers/{id}/history` | array of `{id, appointment_id, invoice_id, appointment_number, invoice_number, date, service_name, staff_name, price, duration_minutes, status}` | :104-110 |
| Create | `POST salon/customers` `{name, phone, email|null, gender}` | gender default `prefer_not_to_say` | :112-121 |
| Update | `PUT salon/customers/{id}` | same fields | :123-135 |
| Delete | `DELETE salon/customers/{id}` | confirm: "Are you sure you want to delete this customer record?…" | :137; index.tsx:92-108 |

- Gender values: `female | male | other | prefer_not_to_say` (customer.types.ts:1).
- Search fields: name (default), phone, email, all. Gender filter. Sort: recent (default, by `lastVisit`), visits, spent, name. All are client side over the 100 fetched (index.tsx:128-165). **Only the first 100 customers are visible.**

### 3.4 Services (`/services`, permission `manageServices`)
| Action | Call | Notes | Source |
|---|---|---|---|
| List | `GET salon/services` (the page sends no params). The booking/POS dropdown uses `?page_size=100` | item `{id, name, category, durationMinutes, price, description, isActive, popular?, images?}`; the dropdown accepts `isActive/is_active/active` and `durationMinutes/duration_minutes/duration`, with a default of 45 | services.service.ts:20-45 |
| Stats | `GET salon/services/stats` is fetched but the page computes its own from the list | total, categories (distinct), active, inactive | services/index.tsx:103-115 |
| Create | `POST salon/services` | `{name, category, durationMinutes, price, description, isActive, images?}` | :84 |
| Update | `PUT salon/services/{id}` | partial | :89 |
| Delete | `DELETE salon/services/{id}` | **no delete button in the page I read** (no `deleteService` call from the page) | :94 |
| Toggle | `PATCH salon/services/{id}/toggle-status` | returns `{id, isActive}` | :98 |
| Categories | `GET/POST salon/services/categories`, `PUT/DELETE salon/services/categories/{id}` | `{id,label,value,description?,active?,itemCount?}` | :52-77 |

- Filters: search by name (default), category or description. Category. Status all, active, inactive. Sort: name (default), price-asc, price-desc, duration (all client side) (index.tsx:118-159).
- "Share" opens a public catalog link `SHARE_WEB_URL/services/<slug>` (default host `https://salorashare.netlify.app`). The slug comes from `GET salon/settings/shared-web` (cached). **Changed (Dec 1):** the share modal shows "Feature Locked / Upgrade Package" when the plan has no `shared web` feature (share-services-modal/index.tsx).

### 3.5 Staff (`/staff`, permission `manageStaff`)
| Action | Call | Notes | Source |
|---|---|---|---|
| List | `GET salon/staff` (+ optional `search, role, status, sort_by, page, pageSize`). Dropdowns use `?page_size=100` | normalized `{id, name, role, email, phone, avatar?, specialties[], commissionRate|commission_rate, rating (default 5.0), reviewsCount, completedAppointments, revenueGenerated, status (default active), joinedDate, bio?, canAccessPos|can_access_pos}` | staff.service.ts:20-78 |
| Stats | `GET salon/staff/stats` → `{totalStaff, activeStaff, onLeaveCount, totalAppointments, avgRating}` | fetched by the hook, **not displayed** | :81; use-staff.ts:33-36 |
| Create | `POST salon/staff` | `StaffFormData` + `canAccessPos` + `can_access_pos` + optional `password` | :125-133 |
| Update | `PUT salon/staff/{id}` | partial | :135-143 |
| Delete | `DELETE salon/staff/{id}` | confirm: "Their POS access and appointment schedules will be permanently revoked." | :145; index.tsx:90-101 |
| Toggle | `PATCH salon/staff/{id}/toggle-status` | `{id, status}`; the UI flips active ↔ inactive | :149; use-staff.ts:118-152 |

- Status values: `active | inactive | on_leave | break` (staff.types.ts:22).
- Commission is a percentage. **No endpoint calculates or pays out commission**; it is a stored number.
- Filters: search by name, role, phone, email or all (specialties also match under "all"). Role. Status. Sort by name, rating, appointments or revenue (client side) (index.tsx:116-163).

### 3.6 Products (`/products`, permission `viewProducts`)
| Action | Call | Notes | Source |
|---|---|---|---|
| List | `GET salon/products` (the POS uses `?pageSize=200`) | `{id, name, sku, category, brand?, description?, imageUrl?, costPrice, sellingPrice, stock, lowStockLevel, status:"active"|"inactive", totalSold, supplier?, stockMovements[], createdAt, updatedAt?}` | products.service.ts:26-35; product.types.ts:38-56 |
| Stats | `GET salon/products/stats` is fetched, but the page computes its own | total; active; low = `stock>0 && stock<=lowStockLevel`; out = `stock<=0` | products/index.tsx:229-243 |
| Create/Update/Delete | `POST salon/products`, `PUT/DELETE salon/products/{id}` | name and SKU required (product-panel:270) | :71-83 |
| Toggle | `PATCH salon/products/{id}/toggle-status` | `{id,status}` | :85 |
| Stock in | `POST salon/products/{id}/stock-in` `{quantity (min 1), costPrice?, supplier?, note?, reference?}` | returns the product | :90; product.types.ts:91-97 |
| Adjustment | `POST salon/products/{id}/adjustment` `{type:"damaged"|"lost"|"correction", quantity, reason, note?}` | the reason defaults to `"<type> inventory adjustment"` (stock-modal:78). Is the quantity signed? Per the type comment "adjustment delta (positive or negative) or quantity affected" it is ambiguous, so check the backend | :95; product.types.ts:99-104 |
| Record sale | `POST salon/products/{id}/record-sale` `{quantity, customer?, note?, reference?}` | decreases stock | :100 |
| Movements | `GET salon/products/{id}/movements` | `{id, productId, type:"stock_in"|"stock_out_sale"|"damaged"|"lost"|"correction", quantity (signed), previousStock, newStock, reason?, reference?, date, performedBy?}`. No caller found in the UI; the movements array comes inside the product | :105; product.types.ts:18-36 |
| Brands | `GET salon/products/brands` → `string[]` | | :61 |
| Categories | `GET/POST salon/products/categories`, `PUT/DELETE …/{id}` | fallback list when the API is empty: shampoo, hair_care, skin_care, styling, color, treatment, equipment (products/index.tsx:29-38) | :42-59 |

- Stock status filter (client side): in_stock = `stock>0 && stock>lowStockLevel`; low_stock = `stock>0 && stock<=lowStockLevel`; out_of_stock = `stock<=0` (index.tsx:296-313).
- Other filters: search by name, sku, brand, category or all; category; brand; active status. Sort: name, price asc/desc, stock asc/desc.
- Checkout deducts stock server-side (inferred; the web has no explicit call on the normal path).

### 3.7 Ledger / "Reports" (`/ledger/income`, `/ledger/expenses`, `/ledger/transactions`; permission `viewFinancialLedger`)
There is **no separate "Reports" module** in the web. The ledger is the only finance/reporting area. `/ledger` redirects to income (ledger/index.tsx:5). The sidebar lists Income and Expenses only; Transactions is routed but not in the menu (sidebar.routes.ts:63-79; App.tsx:67-87).

| Screen | List call (+ params supported) | Record fields | Stats shown | Source |
|---|---|---|---|---|
| Income | `GET salon/ledger/income` (`search, start_date, end_date, income_type, payment_method, page, pageSize`; the page sends none) | `{id, saleId, customerName, incomeType:"service"|"product", amount, paymentMethod:"cash"|"card"|"bank", date, description?}` | **client sums**: Total, Service, Product | ledger.service.ts:53-72; income/index.tsx:53-67 |
| Expenses | `GET salon/ledger/expenses` (`search, start_date, end_date, category, payment_method, page, pageSize`) | `{id, title, category, amount, paymentMethod, date, description?, receiptImage?}` | **client**: Total; This Month (`date.startsWith(YYYY-MM)`, UTC `toISOString` month); distinct category count | :75-122; expenses/index.tsx:100-116 |
| Transactions | `GET salon/ledger/transactions` (`search, start_date, end_date, type, payment_method, status, page, pageSize`) | `{id, transactionId, customerName, type:"payment"|"refund", paymentMethod, amount, date, status:"successful"|"failed", notes?}` | **client**: count; Received = Σ successful payments; Refunded = Σ successful refunds | :125-143; transactions/index.tsx:32-48 |

- Other calls exist: `GET salon/ledger/summary` (`{totalIncome,totalExpenses,netProfit,totalTransactions}`), `…/income/stats`, `…/expenses/stats`, `…/transactions/stats`, `POST salon/ledger/income`, `POST salon/ledger/transactions`. The `useLedgerSummary` hook is **never used** by any page. The stats endpoints are fetched by hooks but ignored by the pages.
- Expenses CRUD: `POST/PUT/DELETE salon/ledger/expenses[/{id}]`. Expense categories: `GET/POST salon/ledger/expenses/categories`, `PUT/DELETE …/{id}`.
- Default expense categories (ledger.helper.ts:20-33): rent, electricity, water, utilities, salaries, inventory, product_purchases, equipment_maintenance, internet_telephone, refreshments, marketing, other.
- Filters: search, date range (`startDate/endDate`, inclusive string compare on `YYYY-MM-DD`), type, payment method, category. All client side.
- Income and transactions are read-only in the UI. Only expenses have add/edit/delete.
- Refunds: there is no refund action in the UI. Refunds only appear as `type:"refund"` rows.

### 3.8 Settings (`/settings?section=…&tab=…`, permission `manageStaff`)
The Settings home is a grid of cards. Order and text (src/pages/settings/index.tsx:28-113):

| # | Card (`section`) | Description shown | Tabs (`tab`) |
|---|---|---|---|
| 1 | General Settings (`general`) | Salon profile, operating hours, currency, tax rates, and regional format. | Salon Profile (`profile`), Financial & Regional (`financial`), Daily Operations (`operations`) |
| 2 | Staff Settings (`staff`) — hidden unless plan allows `staff-settings` | Staff role permissions, POS checkout access, login policies, and shift rules. | Staff Roles (`roles`), Permission Matrix (`permissions`), Login & Shift Policies (`policies`) |
| 3 | Layout Settings (`layout`) | POS receipt templates, invoice branding, compact views, and print layouts. | – |
| 4 | Notification Settings (`notifications`) | SMS reminders, automated booking confirmations, customer alerts, and email notifications. | – |
| 5 | Category Settings (`categories`) | Manage product categories and salon service categories, classifications, and active states. | Product (`product`), Service (`service`), Expense (`expense`) |
| 6 | Referrals & Rewards (`referrals`) | Share your referral code, invite fellow salons, and earn free monthly subscriptions. | – |
| 7 | Shared Web (`shared-web`) | Public salon booking website, custom slug, brand theme, booking rules, and social SEO. | – (locked view without `shared web` feature) |

"Appointments Settings" exists in code but is commented out (not shown). Each detail view has "Back to all settings".

#### 3.8.1 General (`GET/PUT salon/settings/general`, `POST …/general/reset`)
- **Salon Profile**: logo (upload `POST salon/settings/logo`, multipart field `file`, types PNG/JPG/WEBP/SVG/GIF, max 5 MB → `{logo_url, message}`; remove `DELETE salon/settings/logo` with a confirm), Salon Business Name, Official Phone Number, Contact Email, Physical Address / Branch, Language (en/si/ta; also switches the UI language).
- **Financial & Regional**: Currency (`LKR (Rs.)`, `USD ($)`, `EUR (€)`, `GBP (£)` — stored as these label strings), Default Service Tax (%), Time zone (`Asia/Colombo (GMT+5:30)`, `Asia/Dubai (GMT+4:00)`, `Asia/Singapore (GMT+8:00)`, `UTC (GMT+0:00)`), language picker again.
- **Daily Operations**: Standard Opening Time, Standard Closing Time, and per-day `business_hours[]` rows `{day_of_week, day_name, opening_time, closing_time, is_closed}` with a "Closed" checkbox.
- Buttons: Save (shows "Settings Saved!" 2.5 s), Reset (confirm → `POST …/general/reset`, also resets language to `en`).
- API fields: `salon_name, phone, email, address, logo_url, currency, tax_rate, time_zone, language, opening_time, closing_time, business_hours[], updated_at` (interface/settings.types.ts). PUT sends only changed fields; `business_hours` items without `day_name`.
- Relative `logo_url` → prefix with API base URL (salon-profile.helper.ts:3-16).
- Note: the web always displays `Rs.`; currency and tax rate do not change checkout (tax is always 0).

#### 3.8.2 Staff Settings
- **Staff Roles** tab: table of roles from `GET salon/staff/roles` (search by name/slug/id, sort, page size, column toggle, CSV export), Add Role / Edit Role / Delete Role modals (`POST`, `PUT salon/staff/roles/{id}`, `DELETE salon/staff/roles/{id}`), quick active toggle. Role fields `{id?, label, value, description?, permissions?, active?, staffCount?}`. Ids starting `default-` are built-in.
- **Permission Matrix** tab: pick a role, toggle the 15 keys of §2.2 (grouped: Appointments, POS & Checkout, Inventory & Services, Customers & Financials), Select all / Deselect all, Save → `PUT salon/staff/roles/{id or value}` with `{permissions:{…}}`. Reset Defaults is local.
- **Login & Shift Policies** tab — **localStorage only** (`sribees_staff_permissions_settings`), not enforced anywhere: Require Staff PIN for Checkout Transactions, Auto-logout after idle minutes (default 30), Restrict login to working hours, Staff can only view own bookings, Auto-assign walk-ins, Enforce break schedule, Mandatory Break Duration (default 30). Button "Save Staff Policies".

#### 3.8.3 Layout Settings — **now backend** (`GET/PUT salon/settings/layout`, settings.service.ts:137-186)
| UI | API field | Default |
|---|---|---|
| Invoice template (Modern / Thermal / Luxury cards + Live Preview + "Apply Layout", "Test Print") | `selected_invoice_template` (`modern`/`thermal`/`luxury`) | `modern` |
| Compact Table Rows | `compact_density` | false |
| Print Salon Logo on Top of Invoice | `show_logo_on_receipt` | true |
| Show Assigned Stylist Name on Customer Receipt | `show_specialist_on_receipt` | true |
| Display Duration on Receipt Line Items | `show_appointment_duration` | true |
| Receipt Top Header Note | `receipt_header` | "" |
| Receipt Footer Disclaimer / Social Handles | `receipt_footer` | "" |

Buttons "Save Layout Settings", "Reset Defaults". The web saves to localStorage `sribees_layout_settings` first and then PUTs (errors are only logged). On GET failure it uses the local copy.

#### 3.8.4 Notification Settings — **now backend** (`GET/PUT salon/notifications/preferences`, `POST …/preferences/reset`)
| UI | API field (snake_case) | Default |
|---|---|---|
| In-app: appointments | `in_app_appointments` | true |
| In-app: low stock | `in_app_low_stock` | true |
| In-app: payments | `in_app_payments` | true |
| Send Booking Confirmation SMS | `enable_booking_confirmation_sms` | true |
| Send Appointment Reminder SMS | `enable_sms_reminders` | true |
| Reminder Timing ("1 Hour before", "2 Hours before (Recommended)", …) | `sms_advance_hours` (number) | 2 |
| Customer WhatsApp Notifications / Enable WhatsApp Direct Share Links | `enable_whatsapp_notifications` | true |
| Low Stock Product Alert Emails | `enable_low_stock_email` | true |
| Manager Notification Email | `manager_notification_email` | "" |

Buttons "Save Notification Settings", "Reset Defaults". GET failure → cached `sribees_notification_settings` → defaults.

#### 3.8.5 Category Settings
Tabs Product / Service / Expense. Table with generated code `CAT-01…`, name, slug/value, description, item count, status. Search (name/slug/id/all), sort, page size 10, column toggle, CSV export, Add / Edit (name, code, description, active) / Delete with confirm. Endpoints: `salon/products/categories`, `salon/services/categories`, `salon/ledger/expenses/categories` (+ `/{id}` for PUT/DELETE).

#### 3.8.6 Referrals & Rewards
`GET salon/referrals/summary` → `{referral_code, referral_link, total_referrals, successful_referrals, free_months_earned, reward_balance, referred_by_salon_name?, recent_referrals[{id, referee_salon_name, referee_email?, joined_date, status, reward_type, reward_status, reward_description}]}`. UI: "Share Your Code" (Copy Code), "Invite via WhatsApp", stat cards Total Referrals / Successful Activations / Rewards Earned, "How the Referral Program Works" (Share Your Code → They Register → Both Get Rewarded), "Referred Salons History" table (Salon Name, Email, Joined Date, Status, Reward), empty state "No Referrals Yet". The invite-link box is commented out.

#### 3.8.7 Shared Web (public booking site)
`GET/PUT salon/settings/shared-web`; `POST …/publish`; `POST …/unpublish`. Fields: `id, name, slug, phone, email, address, logo_url, cover_image_url, description, timezone, currency, theme, primary_color, secondary_color, show_services, show_products, show_prices, allow_online_booking, booking_requires_approval, whatsapp_number, facebook_url, instagram_url, seo_title, seo_description, business_hours[{day_of_week, day_name, opening_time, closing_time, is_closed}], holidays[{holiday_date, reason?}], is_open_now, today_hours, stats?{total_services,total_staff,rating,reviews_count}, is_published, published_at?, public_url`. Public link shown = `SHARE_WEB_URL/salon/<slug>`. Theme presets set primary/secondary colours (e.g. `#380721`/`#EA7860`). Locked view without the `shared web` feature.

### 3.9 Packages (`/packages`, any logged-in user)
`GET salon/packages` → `{plans[{id, name, code, description?, price_monthly, price_yearly, currency, max_branches, max_staff, max_services, max_products?, features[], is_active, is_popular}], current_subscription?{id, plan_id, plan_name, plan_code, billing_cycle, status, current_period_start?, current_period_end?, auto_renew}, salon_name?}`. Each plan card shows three limit boxes: Staff Limit, Services, Products (`max_products || 25`). `POST salon/packages/request-upgrade {plan_id, billing_cycle, notes?}` → `{success, message}`. **Web quirk**: if this call fails the web still shows success. Don't copy that. No payment integration (a contact request, inferred). Yearly shows a hardcoded "Save ~18%".

### 3.10 Notifications (header bell + dropdown)
- `GET salon/notifications` → `{items:[{id, type:"booking"|"stock"|"payment"|"system", title, message, timestamp(ISO), read, link?, priority?:"low"|"medium"|"high"}], unread_count}`.
- `POST salon/notifications/{id}/read`; `POST salon/notifications/read-all`.
- **New**: `DELETE salon/notifications/{id}` (remove one), `DELETE salon/notifications/clear` (clear all), `POST salon/notifications/device-token {token, platform:"android"|"ios"|"web", device_name?}`, `DELETE salon/notifications/device-token {token}` (body). The web registers no token itself (no FCM in the web); the endpoint is for the mobile app.
- Polls every 45 s while logged in (notification-provider.tsx:46-48). Badge = unread count; dot only when unread > 0.
- Dropdown: tabs All / Unread, "Mark all as read", each item: icon by type, title, message, relative time, "View" (if `link`), remove (×); footer "Clear all" and "Notification Settings" (opens `/settings?section=notifications`). Tapping an item marks it read and opens `link`.
- Web quirks: keeps a local read-ids set and cache, hides demo items (ids containing `demo`/`welcome`, sample names), and ignores API errors on read/delete/clear.

### 3.11 POS Terminal (checkout) screen layout
The header POS button (and the bottom nav) open `/checkout` with `state {fresh:true}` = a new empty walk-in sale. Checkout page layout (pages/checkout/index.tsx): appointment mode card (pick an open appointment or walk-in), catalog explorer (tabs Services / Retail Products, category chips, search, empty texts "No services found matching …" / "No retail products available in this category."), cart table, customer card (name, phone), billing card (subtotal, discount with 5/10/15% quick buttons, total), payments card (method + amount, Cash Full / Card Full), Complete button; then a success view (invoice number, print/PDF, WhatsApp share, new sale). A skeleton is shown while loading and an error banner on failure — **never a blank page**.

### 3.12 Platform config, announcements, maintenance
`GET {base}/api/v1/super-admin/public/platform-config` (plain fetch, no auth, cached for the session) → `{seasonal_theme:"xmas"|"none", maintenance_mode, maintenance_message, announcements[{id, title, message, severity:"info"|"promo"|"warning"|"maintenance", is_active, created_at}]}`. Defaults on error: `{seasonal_theme:"xmas", maintenance_mode:false, maintenance_message:"", announcements:[]}`. The layout shows a maintenance bar ("Scheduled maintenance is in progress." if no message) and one dismissible bar per active announcement (amber for warning/maintenance, pink for promo, blue for info). `xmas` adds a snowfall effect (cosmetic).

---

## 4. Business rules

| Rule | Value | Source |
|---|---|---|
| Tax | the web always sends `tax: 0`. The settings tax rate is saved to the backend but not used by the web. Whether the backend applies tax: unknown | use-checkout.ts:233; settings.service.ts:33 |
| Discount | absolute amount, `0 ≤ discount ≤ subtotal` (UI `max`; not clamped in code except `max(0, …)`). Grand total floors at 0 | checkout-billing-card.tsx:34-37; use-checkout-cart.ts:91-93 |
| Payment methods | `cash, card, bank, digital, other` (the UI exposes the first four). The ledger stores only `cash, card, bank` | checkout.service.ts:6; ledger.types.ts:8 |
| Payments | one line in the UI; the full amount is required to complete; overpayment shows change; payments with `amount=0` are not sent | §3.2 |
| Invoice payment status | `Paid`, `Partial`, `Unpaid` (the server decides; `paid >= total` → Paid) | checkout.service.ts:51,158 |
| Appointment statuses | see §3.1 (UI `pending, confirmed, in_progress, completed, cancelled`; API `Open, Approved, In Progress, Done, Cancelled`) | |
| Completion rule | the web allows `completed` only after an invoice exists (payment first) | appointment-list:175-177 |
| Booking source | `walk_in` hardcoded for web-created bookings | appointments.service.ts:332 |
| Numbering | `appointment_number` (e.g. `APT-001`) and `invoice_number` come from the backend. The display `#APT-###` is a UI transform. Walk-in fallback invoices (web-only) were `INV-YYYY-####` | format-id.helper.ts; checkout.service.ts:259-260 |
| Phone | Sri Lankan assumed: `0…` → `94…` for WhatsApp, default `+94` | use-checkout.ts:129 |
| Currency | `Rs.` fixed in the UI; the `currency` field is just a setting label; registration default `LKR` | price.helper.ts; register/index.tsx:54 |
| Timezone | registration default `Asia/Colombo`; the web uses the **device** local time for "today" and for dashboard ranges (the appointments page and expenses month use UTC `toISOString`) | register/index.tsx:55; dashboard.service.ts:17-22; appointments/index.tsx:137 |
| Date format | API `YYYY-MM-DD`; UI shows the raw `YYYY-MM-DD` plus `hh:mm AM/PM`; chart labels `Mon DD`; WhatsApp date uses `toLocaleDateString()` | |
| Service duration | minimum 5 minutes when sent; default 15 (45 in some lists) | appointments.service.ts:311 |
| Low stock | `stock > 0 && stock <= lowStockLevel` | products/index.tsx:232-233 |
| Inactive items | inactive services and products are hidden from booking and POS | use-checkout.ts:148-149 |

---


---

## 5. Things the web does that the backend API does NOT support directly

1. **Dashboard deltas**: "+100%" and "vs yesterday" are fake. The backend returns no previous-period data.
2. **Dashboard gauges**: targets of Rs. 50,000 revenue and 20 customers / 20 products are hardcoded.
3. **Top products / services revenue** are invented (`×2500`, `×3500`). Payment "transactions" is a constant `1`.
4. **"This Year" chart option** is really a rolling 365 days.
5. **No custom date range** on the dashboard, though the API accepts `from`/`to`.
6. **All list filtering, search, sorting and pagination is client side**. Customers fetch `page_size=100` and cap at 100. Some lists send `pageSize` (camelCase), others `page_size`.
7. **Stats cards are computed in the browser** for appointments, services, products and the ledger screens. Customer stats come from the backend. Staff stats are fetched and unused.
8. **Staff time-conflict detection** is client side only.
9. **Checkout fallbacks and fake invoices** when the endpoints return 404 or 500. The mobile app should show the error instead.
10. **Staff policies and appointment settings** are localStorage only. (Layout and notification settings are **now on the backend**, §3.8.3–3.8.4.)
11. **Fine-grained permissions** (create/edit/cancel appointments, discounts, refunds, inventory, customer management) are editable but not enforced by the web UI. The app enforces them (keep that).
12. **Notification read state / delete / clear** are applied locally first; API errors are ignored. The real endpoints now exist (§3.10).
13. **Package upgrade** reports success even on failure.
14. **Currency setting** does not change the display; tax rate is ignored at checkout.
15. **Receipt rendering** (modern / thermal / luxury) is done in the browser, plus a backend PDF endpoint. The WhatsApp text receipt is built client side (no PDF link any more).
16. **CSV exports** are generated client side.
17. **Display names**: derived from the email; the login response has no name.
18. **Defined but unused endpoints**: `appointments/{id}/history`, `appointments/{id}/cancel`, `products/{id}/movements`, `invoices/{id}/whatsapp/history`, `ledger/summary`, `ledger/*/stats`, all new `*/summary` paths, `referrals` (list), single-item GETs, `notifications/device-token` (for mobile).
19. **Token refresh**: none in the web. **Logout** is local only.
20. **No own-profile edit / change password** in the web.

## 6. Navigation map (web mobile view → Flutter)
- After login and on app start when already logged in: **Dashboard** (`/dashboard`). Unknown routes → Dashboard (logged in) or Login.
- Bottom nav (src/components/bottom-nav/index.tsx): **Dashboard, Appt, Services, Products, More**. Active tab = pink icon.
- **More** drawer: user card (name, role, online dot), Customers, Staff, Income, Expenses, Settings, Packages, "Install app" (PWA), **Logout**.
- Header: page title/breadcrumb, **POS** button (opens a fresh checkout, needs `accessPosCheckout` + plan `pos`), notification bell + dropdown, user profile menu (name, role, logout).
- Desktop sidebar order: Dashboard, Appointments, Services, Customers, Staff, Products, Ledger (Income, Expenses); bottom: Settings, Packages, Logout. Filtered by plan and permission. Transactions is routed (`/ledger/transactions`) but not in any menu.
- Settings (all sections) require `manageStaff`. Dashboard and Packages need no permission.
