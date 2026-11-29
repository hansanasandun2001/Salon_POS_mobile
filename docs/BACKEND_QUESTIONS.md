# Questions for the backend team

Write the answer under each question, then update `docs/API.md` and tell Claude.

## Q1. `/api/v1/auth/refresh` (asked 2026-11-28, blocks nothing — we assumed an answer)
- Does it expect the refresh token in the JSON body (`{"refresh_token": "..."}`) or in a header?
- What does it return? We assumed `access_token` and `refresh_token` (a new refresh token each time?).
- How long does the access token live?
- **Assumed in code:** body `{"refresh_token": ...}`, response `access_token` (+ optional `refresh_token`).
  Change in `lib/core/network/api_client.dart` → `_refresh()` if different.

## Q2. Error response shape
- When a request fails (400/401/422/500), what does the JSON look like?
  We accept `{"detail": "text"}`, `{"message": "text"}` and `{"detail": [{"loc": [...], "msg": "text"}]}`.
- Is there an error `code` field we should use (e.g. `OUT_OF_STOCK`)?

## Q3. Login / register-complete / `/auth/me` response (asked 2026-11-28)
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

## Q6. Login returns 500 (found 2026-11-28)
- `POST /api/v1/auth/login` with `{"email":"test@example.com","password":"wrongpass"}` returns **500 Internal Server Error**
  (plain text, not JSON). We expect **401** + JSON `{"detail": "..."}` for wrong credentials.
- Field names `email` + `password` are accepted (422 lists them as required).
- Please fix, and send one real success response for an owner and one for a staff user (hide the tokens).

## TO SEND - message for backend team
(Not sent yet. Copy everything inside the box and send it in one go.)

```
Hi team, this is for the new Salora POS mobile app (Flutter). Please answer all of these in one go.

1. BUG: POST /api/v1/auth/login returns 500 Internal Server Error (plain text, not JSON)
   - even for a normal valid-looking request: {"email":"<a test user email>","password":"<its password>"}
   - Expected: 200 with tokens, or 401 + JSON for wrong credentials.
   - Field names "email" + "password" are accepted (422 confirms).

2. Please send real JSON examples (hide the tokens) for:
   - POST /api/v1/auth/login (an owner user AND a staff user)
   - POST /api/v1/auth/register/complete
   - GET  /api/v1/auth/me
   Also: exact "role" values (owner/staff/others?), the field that holds the business POS type (pos_type?),
   and the full list of staff permission keys (e.g. checkout.create, dashboard.view).

3. POST /api/v1/auth/refresh: is the refresh token sent in the JSON body {"refresh_token": "..."}?
   What does it return (access_token + new refresh_token?) and how long does the access token live?

4. Error format: what do 400/401/422/500 JSON errors look like? Is there an error "code" field?

5. Offline billing: POST /api/v1/salon/invoices/checkout
   - Can it accept an "Idempotency-Key: <uuid>" header and return the SAME invoice when repeated?
   - Can it accept "client_created_at" (ISO time) so reports show the real bill time?
   - If stock goes below zero or a price changed while the phone was offline: reject or accept? Which errors?
   - Is there a bulk endpoint to send many bills at once?
   - Please share a checkout request body example.

6. POS types: what are the exact keys of all POS types (we have "salon"; others like retail, restaurant)?

Thanks!
```
