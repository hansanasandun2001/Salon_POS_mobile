# Message for the backend team (mobile app 1.1.2 + 1.2.0)

Copy everything between the lines and send it as one message.

---

Hi team,

Here are the open items from the Salora POS mobile app (releases 1.1.2 and 1.2.0). Items 1-6 block the safe
offline sync, so they come first. Everything refers to the live `openapi.json`, which has none of these today.

**A. Offline sales (the POS works with no internet and sends the bills later)**

1. **Idempotency.** Please accept the header `Idempotency-Key: <uuid>` on `POST /api/v1/salon/invoices/checkout`,
   `POST /api/v1/salon/appointments/{id}/checkout` and `POST /api/v1/salon/customers`. The same key sent again must
   return the SAME result (same invoice / customer, HTTP 200) and never create a second one. Is the header name OK?
2. **Real bill time.** Please accept `client_created_at` (ISO 8601 with time zone) in the checkout body, so reports
   and the ledger show when the sale happened, not when the phone came back online.
3. **Stock.** If a sale would take a product below zero, please ACCEPT the sale and return a warning, for example
   `"warnings": [{"code": "stock_negative", "product_id": "...", "stock": -1}]`. A sale the customer already paid
   for must never be rejected.
4. **Price changed while offline.** Please accept the price the app sends (what the customer paid). If the server
   always uses its own price, please tell us.
5. **Duplicate customer.** When `POST /customers` gets a phone number that already exists in the salon, please
   return the EXISTING customer (200 + its id) instead of an error, or tell us the exact error code.
6. **Invoice number.** Does the checkout response always contain `invoice_number` (like `INV-2026-0013`)? The app
   shows it after sync in place of its own offline number.

**B. Refunds (switched OFF in the app until you answer)**

7. `POST /invoices/{id}/refund` takes `{amount, reason, payment_id?}`. We need item-level refunds. Please add
   `items: [{type: "product" | "service", id, quantity}]`, or tell us how to do it.
8. Do refunded products go back into stock automatically? (We want yes.)
9. Is there a time limit (we plan 7 days), and does the server check that total refunds are not more than the
   amount paid?
10. Does the server check the permission key `processRefunds` for staff?
11. Where do refunds appear in the ledger and in dashboard revenue (net revenue or a separate line)? Does
    `GET /invoices/{id}` list earlier refunds?

**C. Push notifications (FCM)**

12. `POST/DELETE /notifications/device-token` exist, thank you. Is a token stored per user AND per salon (a user
    with 2 salons)? The app unregisters on logout and will do the same on salon switch.
13. Which events send a push, and from where: new appointment (also online booking), new web order, low stock?
14. Please send `data: {type: "appointment" | "web_order" | "low_stock", id: "...", business_id: "..."}` (a data
    message, plus a notification title/body in the user's language if possible).
15. The app sends the classic FCM registration token to `POST /api/v1/salon/notifications/device-token`
    `{token, platform: "android"}` after the user allows notifications, again when the token changes, and calls
    `DELETE {token}` just before logout. firebase_messaging 17 marks this token API as deprecated in favour of
    "Firebase Installation ID (FID) direct send". Does your sender (firebase-admin) send to classic tokens? If
    yes we keep them; if you prefer FID, tell us and we switch.
16. Who sends the push (the backend, with a Firebase service account)? We will share the Firebase project with you
    through a safe channel when it is ready, never by chat or e-mail.

**D. Account deletion (required by Google Play)**

17. `openapi.json` has no endpoint for this (only `DELETE /super-admin/salons/{salon_id}`). Please add
    `DELETE /api/v1/auth/me` (Bearer), body `{"password": "<current password>"}`:
    - 204 (or 200) when deleted; the user can never log in again and old tokens stop working.
    - **403 (NOT 401)** with `{"detail": "..."}` when the password is wrong. A 401 makes the app think the session
      expired.
18. What happens to the salon and its data when the OWNER deletes the account (other staff, invoices, customers)?
    Delete the salon, keep it for N days, or refuse while other staff exist? Please tell us the rule and the
    message to show.
19. For a staff user: only the login and the membership are deleted and the salon data stays. Correct?
20. Does the backend keep any data after deletion (for example invoices for tax law)? The company needs this for
    the Google Play "Data safety" form.
    Until the endpoint exists the app shows "not available on the server yet" (404/405).

**E. Please clean up / confirm**

21. **Test sale made by mistake in a real salon.** On 2026-12-09 our automated test logged in with an account of
    **Sribees Salon & Spa** (we believed it was a test salon) and made ONE sale:
    `INV-2026-0013 - Walk-in Customer - Conditioner (CO-001) x1 - Rs. 2,200.00 - cash - 2026-12-09`.
    Please delete or void it (and its ledger income row) and put the 1 Conditioner back in stock. Nothing else was
    created or changed in that salon.
22. **Test salon.** The account "QA Test Salon Dec2" no longer logs in ("Invalid email or password"). Did you
    delete it? We need ONE test salon for mobile QA (owner login; we will add a staff user). Please keep it, or
    tell us which test salon to use. Please also make sure the offline-test bills `INV-2026-0002` to
    `INV-2026-0010` in it stay as they are until we have checked them.

Thank you!

---
