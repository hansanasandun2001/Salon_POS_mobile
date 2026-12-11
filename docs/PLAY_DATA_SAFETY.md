# Play Console - Data safety answers for Salora POS 1.2.0

Source: `docs/HANDOVER_1.2.0.md` section 3 (new in 1.2.0) and `docs/HANDOVER_1.1.2.md` section 4 (still applies).
Where: Play Console > your app > **App content** > **Data safety**. Answer for the app as it ships with Firebase ON
(push + crash reports). Use the same facts in the privacy policy.

## Step 1 - Data collection and security
1. "Does your app collect or share any of the required user data types?" -> **Yes**.
2. "Is all of the user data collected by your app encrypted in transit?" -> **Yes** (HTTPS only).
3. "Do you provide a way for users to request that their data is deleted?" -> **Yes**. In the app: Profile >
   "Delete my account". Also give the web URL of the privacy / deletion page (the company provides it).
   (Needs the backend endpoint `DELETE /api/v1/auth/me`, see `docs/BACKEND_MESSAGE.md` item 17.)

## Step 2 - Data types: tick these, leave everything else unticked
For EVERY item below: **Collected = Yes, Shared = No** ("Shared" means sent to a third party. Sending to our own
backend and to Google as our service provider (Firebase) is not "sharing"), and answer "Is this data processed
ephemerally?" = **No**. Tick "Required" unless it says optional.

| Play category > type | Purpose(s) to tick | Required? | What it is in the app |
|---|---|---|---|
| Personal info > **Name** | App functionality, Account management | Required | Customer names, staff names |
| Personal info > **Email address** | App functionality, Account management | Required | Login e-mail |
| Personal info > **Phone number** | App functionality | Required | Customer phone numbers (appointments, bills, WhatsApp receipt links) |
| Personal info > **User IDs** | App functionality, Account management | Required | User id, salon id |
| Financial info > **Purchase history** | App functionality | Required | Invoices, payments, offline bills kept on the phone until sent |
| App activity > **Other user-generated content** | App functionality | Required | Services, products, stock, appointments, expenses, notes |
| App info and performance > **Crash logs** | App functionality (fix crashes), Analytics | Required (cannot be switched off in release) | Firebase Crashlytics stack traces |
| App info and performance > **Diagnostics** | Analytics | Required | App version, Android version, phone model, hashed business id |
| Device or other IDs > **Device or other IDs** | App functionality | Optional (only if the user allows notifications) | Firebase push token |

Do **not** tick: Location, Contacts, Photos / videos, Audio, Files, Calendar, Health, Web browsing, Messages,
Financial info > card numbers / payment info (the app never reads card numbers; card is only a payment label),
Advertising ID.

## Step 3 - Per-type questions in the form
- For each type above, the form asks "Collected, shared or both?" -> **Collected**.
- "Is this data required or can users choose?" -> as in the table.
- "Why is this data collected?" -> the purposes in the table. Never tick "Advertising or marketing",
  "Personalization" or "Fraud prevention".

## Step 4 - Facts to keep true (and to repeat in the privacy policy)
- All traffic is HTTPS to the company backend on Azure. No ads, no third-party analytics, no location, no contacts,
  no data sold.
- Crash reports never contain names, phone numbers, e-mails, bill contents or log lines.
- Offline bills and offline new customers stay in the app storage (not backed up) until they are sent.
- Bluetooth is used only to talk to the receipt printer the user picks; no Bluetooth data leaves the phone.
- Backup to Google Drive is disabled; logout and session expiry delete tokens and the local copy of business data.
  Only offline bills not yet sent stay on the phone, and are sent when that user logs in again.
- Permissions asked: notifications (Android 13+), Nearby devices / Bluetooth (printer). No location, camera,
  contacts, storage or phone permission.

## Step 5 - Save and submit
1. Click **Next**, check the preview ("Data collected" list must match the table), then **Save**.
2. Go to **Policy** > **App content** and make sure the Privacy policy URL shows the 1.2.0 wording from Step 4.
3. Upload `app-release.aab` (internal testing first). Fix any warning shown in **Publishing overview** and send the
   changes for review.
