# UI polish - release 1.1.2 (2026-12-09)

Goal: the app should feel like a polished, paid product. Before = release 1.1.1, after = 1.1.2.
Screenshots: `docs/handover/screenshots/1.1.2/` (demo data of the QA test salon only).

## Developer feedback (3 screenshots)
| Screen | Before | After |
|---|---|---|
| Dashboard summary cards | Trend ring top-right, "Total Count : N" pill, "Appointment rate: 100%" line; title cut ("Revenu…", "Appointme…"); cards of different heights | Icon + title (full width), value, "↓ -50%" pill + "vs yesterday". Every line is one line high (long text shrinks), the pill keeps its space while loading -> all 4 cards the same height in en / si / ta, 360 dp, font 1.3, `Rs. 1,250,000.00` (widget test) |
| Bottom nav | 5 items incl. "More" (sheet) | 4 items: Dashboard, Appointments, POS, Products |
| Side drawer (☰) | Logo, pages, clock, Settings / Packages / Logout | + profile header (avatar, name, role -> Profile). Clock row no longer overflows at 360 dp + font 1.3 (si / ta) |

## Consistency
| Area | Finding | Fix |
|---|---|---|
| Colours | 4 hard-coded colours in the platform banner (info style) | `AppColors.info` / `infoBg` |
| Spacing / radius | 12 magic numbers (`SizedBox(height: 12)`, `circular(12)`, `EdgeInsets(8, 4)` ...) in stock dialogs, packages, logo picker, header bar, nav bar, POS item card | `AppSpacing.*`, `AppRadius.*`; new tokens `AppSpacing.xxs = 2`, `AppSizes.iconTiny = 14` |
| Audit result | `grep` of `lib/`: no other `Color(0x...)`, `fontSize:` or numeric paddings outside `core/theme` (the dev-only "missing config" screen is the exception: it runs before the theme exists) | – |

## Loading and motion
| Area | Before | After |
|---|---|---|
| List loading | Grey bars pulsing | Placeholders shaped like the real cards (circle + 2 lines), one fade for the whole list |
| Dashboard summary | 2 grey bars | 2×2 card-shaped skeleton (same number of cards the user may see) |
| POS catalog | Spinner | Card-grid skeleton |
| Loading -> content | Instant swap | 200 ms fade (`AnimatedSwitcher`) on Dashboard sections |
| "Remove animations" (Android accessibility) | Pulses kept running | Skeleton still, fades 0 ms (`motionDuration`) |
| Splash | White window before the first frame (light mode) | Android 12+ system splash in brand plum with the app icon, light and dark; older Android plum background |
| Icon | Adaptive icon | + monochrome layer for Android 13 themed icons |

## Feedback and safety
| Area | Before | After |
|---|---|---|
| POS payment | Back during the request left the screen (receipt never shown, risk of paying twice) | Back ignored while paying, "Payment in progress. Please wait." |
| Haptics | none | light on successful payment, medium on a payment error |
| Double submit | guarded | still guarded; test: double tap = 1 request (also on the live test salon) |
| Password reset | "Resend code" -> "sent to ." | keeps the masked e-mail |

## Typography and accessibility
| Area | Before | After |
|---|---|---|
| Digits | proportional (totals "jump" when they change) | tabular figures in every text style |
| Back arrows (16 screens) | no TalkBack label | system "Back" label |
| Cart − / + | 40 dp, no label | 48 dp, "One less" / "One more" / "Remove from cart" (en / si / ta) |
| Skeletons | TalkBack read empty boxes | one "Loading" label |
| Drawer profile header | – | one button label "Profile: <name>" |
