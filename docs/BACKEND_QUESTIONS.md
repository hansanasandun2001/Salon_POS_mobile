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
