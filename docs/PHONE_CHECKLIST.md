# Phone checklist (release 1.1.0+4)

For the owner, when installing a new APK on a real phone. Send a screenshot + the time for anything that fails.

## Install
1. Share `app-arm64-v8a-release.apk` on WhatsApp (small file, every phone from the last ~8 years). Use
   `app-release.apk` (universal) only if a phone says "App not installed" / "not compatible".
2. 1.1.0+3 or newer is already signed with the upload key: install **over** the old app (no uninstall).
   From 1.1.0+2 or older (debug-signed): uninstall once first.

## Check
1. Log in. The e-mail keyboard shows `@`; **Next** jumps to the password field.
2. Dashboard: each card shows a % pill; chart titles and their "Last 7 days" chip never overlap (also in Tamil).
3. Bottom nav in **Tamil**: முகப்பு · முன்பதிவு · POS · பொருட்கள் · மேலும் - five separate labels, never glued.
4. Customers / Services / Products / Staff: scroll to the end - the last card is fully above the "+ Add" button.
5. Book an appointment for a staff member at a time they are already booked: the app refuses with a clear message.
6. Lock the app (Settings > Security, biometric on, wait or restart): a screenshot on the lock screen is blocked.
7. Settings > Language: switch en → si → ta → en and Appearance light → dark: the app redraws **full screen**, no black bars.
8. Swipe back on the Dashboard: "Press back again to exit", the app never shrinks.

## Black bars above and below the app (letterboxing)
The app itself now always asks for the full screen (resizeable, max aspect 2.4, no fixed orientation; checked on Android 14
and 16/17 emulators, also with Android's "16:9" override forced on: not letterboxed). If a phone still shows black bars,
it is the **phone's own per-app setting**. Switch Salora POS to full screen:
- **Samsung (One UI):** Settings > Display > **Full screen apps** (older: "Full screen apps / App aspect ratio") > Salora POS > **Full screen** (or "Auto"). Also check Settings > Display > **Camera cutout** > Salora POS > Default / Full screen.
- **Xiaomi / Redmi / POCO (MIUI / HyperOS):** Settings > Display > **Full screen display** (or "More display settings > Full screen") > **Full screen apps** > Salora POS **on**.
- **Vivo (Funtouch / OriginOS):** Settings > Display and brightness > **Full-screen apps** (or "App display ratio") > Salora POS > **Full screen**.
- **Oppo / Realme (ColorOS / Realme UI):** Settings > Display & brightness > **App display / Full-screen display** > Salora POS > **Full screen**.
- **Android 14+ (Pixel and others with large screens):** Settings > Apps > Salora POS > **Aspect ratio** > **App default** / Full screen.
Then close Salora POS from Recents and open it again.

## If something is wrong
- POS blank, black bars, glued labels: screenshot + time.
- "Server is slow, please wait…" after 8 s is normal on the first call of the day (server cold start).
