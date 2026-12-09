# Firebase setup (Salora POS) — පියවරෙන් පියවර

Push notifications (FCM) සහ crash reports (Crashlytics) සඳහා Firebase project එකක් ඕනේ. මේක එක පාරක් විතරයි කරන්න ඕනේ.
Screen එකේ තියෙන button නම් English වලින් දාලා තියෙනවා (ඒ විදිහටම screen එකේ පේනවා).

> ⚠ ආරක්ෂාව: `google-services.json` file එක සහ **service account** JSON file එක **කවදාවත් git එකට, chat එකට, e-mail එකට දාන්න එපා.**
> `google-services.json` යන්නේ `android/app/` එකට විතරයි (git ignore කරලා තියෙනවා). CI එකට GitHub **secret** එකක් විදිහට දාන්න.

## 1. Firebase project එක හදන්න
1. Browser එකේ https://console.firebase.google.com විවෘත කරලා company එකේ Google account එකෙන් sign in වෙන්න
   (ඔයාගේ personal account එක නෙවෙයි — project එක company එකට අයිති වෙන්න ඕනේ).
2. **Create a project** (හෝ **Add project**) ඔබන්න.
3. Project name: `Salora POS` ලියලා **Continue**.
4. Google Analytics: **Enable Google Analytics for this project** එක **off** කරන්න (අපිට ඕනේ නෑ; data අඩුවෙන් යවන්න).
5. **Create project** → ඉවර වුණාම **Continue**.

## 2. Android app එක එකතු කරන්න
1. Project overview එකේ Android icon එක (**Add app** → **Android**) ඔබන්න.
2. **Android package name**: `lk.salora.pos` (හරියටම මේක — වෙනස් කරන්න බෑ).
3. **App nickname**: `Salora POS Android`.
4. **Debug signing certificate SHA-1**: පහළ තියෙන upload key එකේ SHA-1 එක දාන්න:
   `4D:32:1E:45:DF:BA:F2:CF:B2:C9:A8:B7:CC:26:44:FB:16:94:F1:45`
5. **Register app** ඔබන්න.
6. **Download google-services.json** ඔබලා file එක download කරගන්න. ⚠ මේක chat එකේ යවන්න එපා.
7. ඒ file එක මෙතනට දාන්න: `C:\Users\New\Desktop\Salon_POS_Mobile\android\app\google-services.json`
8. ඉතුරු පියවර ("Add Firebase SDK" …) **Next** → **Next** → **Continue to console** — code එක මම දාන්නම්.

## 3. SHA fingerprints එකතු කරන්න
1. **Project settings** (⚙ icon එක, වම් පැත්තේ උඩ) → **General** tab → පහළට ගිහින් `lk.salora.pos` app එක.
2. **Add fingerprint** ඔබලා මේ දෙකම එකතු කරන්න (upload key — `CN=Salora POS`):
   - SHA-1: `4D:32:1E:45:DF:BA:F2:CF:B2:C9:A8:B7:CC:26:44:FB:16:94:F1:45`
   - SHA-256: `89:90:3F:3C:AA:81:C7:B8:00:75:C9:1F:7E:BB:29:C6:15:46:AA:21:76:E3:3C:8C:C3:A6:65:8B:D8:A9:0B:1F`
3. Company එක **Play App Signing** පාවිච්චි කරන නිසා, Play එකෙන් install කරන app එක sign වෙන්නේ Google ගේ **app signing key** එකෙන්.
   ඒ නිසා company එකෙන් ඉල්ලන්න: Play Console → **Setup** → **App signing** → **App signing key certificate** එකේ
   **SHA-1** සහ **SHA-256**. ඒ දෙකත් මෙතනම **Add fingerprint** කරන්න.

## 4. Cloud Messaging (push) on කරන්න
1. **Project settings** → **Cloud Messaging** tab.
2. **Firebase Cloud Messaging API (V1)** එක **Enabled** කියලා පේනවා නම් හරි. **Disabled** නම් ඒ ලඟ තියෙන ⋮ → **Manage API in Google Cloud Console** → **Enable**.

## 5. Crashlytics on කරන්න
1. වම් menu එකේ **Run** (හෝ **Release & Monitor**) → **Crashlytics**.
2. **Enable Crashlytics** ඔබන්න. (App එකෙන් පළමු crash report එක එනකම් "waiting" කියලා පේනවා — ඒක සාමාන්‍යයි.)

## 6. Backend team එකට දෙන්න ඕනේ දේ (push යවන්න)
1. **Project settings** → **Service accounts** tab → **Generate new private key** → **Generate key**. JSON file එකක් download වෙනවා.
2. ⚠ මේ file එකෙන් ඕනෑම කෙනෙක්ට ඔයාගේ app එකට push යවන්න පුළුවන්. **Chat / e-mail / git වලින් යවන්න එපා.**
   Backend team එකත් එක්ක කතා කරලා **ආරක්ෂිත ක්‍රමයකින්** (උදා: company password manager එක, හෝ ඔවුන්ගේ server එකේ secret store එකට ඔවුන් ඉස්සරහදී) දෙන්න.
3. ඒ එක්කම `BACKEND_QUESTIONS.md` **Part 12 C** ප්‍රශ්න ටිකත් යවන්න (payload format, events).

## 7. CI (GitHub Actions) එකට
1. GitHub repo → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**.
2. Name: `GOOGLE_SERVICES_JSON`, Secret: `google-services.json` file එකේ **සම්පූර්ණ අන්තර්ගතය** paste කරන්න → **Add secret**.
   (CI workflow එක මම update කරන්නම්.)

## ඉවර වුණාම මට කියන්න
- "google-services.json දැම්මා" (file එක දාපු බව විතරක් — අන්තර්ගතය යවන්න එපා)
- Play App Signing key එකේ SHA එකතු කළාද නැද්ද
- Backend team එකට service account key එක දුන්නද
