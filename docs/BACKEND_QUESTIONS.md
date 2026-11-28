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
