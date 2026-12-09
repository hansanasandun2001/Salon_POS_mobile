# Design system & Figma review — Salora POS Mobile

The Figma draft ("Salora POS · Mobile UI Draft 01", ~90 screens, exported PNGs in `docs/design/`) is a
**rough reference only**. This file wins where they differ. Attach ONE screen PNG to a chat only when building that screen.

## 1. Tokens (implement in `lib/core/theme/`)

### Colors
| Token | Hex | Use |
|---|---|---|
| plum | #59083C | brand dark, hero cards, headings accent |
| rose | #D9145A | primary buttons, active tab, prices |
| petal | #FCE7F3 | secondary buttons, selected chips |
| paper | #FFFAFC | screen background |
| surface | #FFFFFF | cards, fields |
| ink | #251827 | main text |
| inkMuted | #6B5A6E | secondary text, labels |
| border | #EADCE4 | card/field borders |
| disabledBg | #EADDE5 | disabled button bg; text #7A6A78 |
| success | #126649 on #E7F4EE | confirmed, paid, synced |
| warning | #9A5B00 on #FFF1D6 | pending, offline, unknown payment |
| error | #B42318 on #FEE4E2 | failed, cancelled, validation |
Status always = color + text (never color alone).

Dashboard gradients (`AppColors.gradientBlue/Orange/Green/Red`, start → end, white text on top):
blue #3B82F6→#1D4ED8 (revenue), orange #FB923C→#EA580C (appointments), green #34D399→#047857 (customers / sold),
red #F87171→#B91C1C (sold products, like the web; also alerts).

### Typography (sp) — Inter + fallback `Noto Sans Sinhala`, `Noto Sans Tamil` (Inter has NO Sinhala/Tamil glyphs)
| Style | Size / weight / line height |
|---|---|
| display (amounts) | 28 / 700 / 34 |
| title (screen title) | 22 / 700 / 28 |
| section | 18 / 600 / 24 |
| body | 16 / 400 / 22 |
| bodySmall | 14 / 400 / 20 |
| label (field label, chips, nav) | 12 / 500 / 16 — **minimum size anywhere** |
Sinhala/Tamil text runs ~15–20% wider/taller: never fix heights on text; allow 2 lines on buttons.

### Spacing, radius, sizes (dp)
- Spacing scale: 4, 8, 12, 16, 24, 32. Screen side padding 16. Gap between list cards 8, between sections 24.
- Radius: fields/cards 12, buttons 14, chips/pills 999, hero card 16.
- Touch target min 48×48. Primary button height 52, full width. Secondary button 48.
- Text field height 56 (label 12 + value 16 inside). List row min height 64. Bottom nav 64 + system inset, icons 24.
- Sticky bottom action bar: 16 padding, above system gesture bar (use SafeArea).
- Icons: Material Symbols Rounded 24 (20 inside rows).

### Flat look (simplified 2026-11-30, replaces the "premium 3D" look)
- Surfaces are flat white with a 1 px `border` line. Only resting cards get one very faint shadow (`AppShadows.card`). No glow, no big shadows, no gradients on app bar, nav or buttons.
- Header bar (`AppHeaderBar`): white, 1 px bottom divider, no shadow, no rounded corners.
- Bottom nav = `AppNavBar`: full width, white, 1 px top divider, 64 dp. Every tab = icon + label (12 sp). Selected tab = plum icon/label + short rose line on top. Light haptic on change, no animation.
- Primary button = solid rose, no gradient/glow. Brand colours stay plum `#59083C` and rose `#D9145A`.
- Dashboard cards keep their blue/orange/green/red gradients (Figma/web match).
- Dialogs radius 24, bottom sheets radius 24 + drag handle, snackbars floating plum. Page transition = FadeForwards.

## 2. Components (`lib/core/widgets/`)
List kit (`lib/core/widgets/lists/`, added 2026-11-30): PagedListView (skeleton / empty / error+retry / pull-to-refresh / load-more), DebouncedSearch, FilterChips, StatStrip, AppFormPage (title + fields + sticky Save), confirmDialog, AppSnack (+ `errorText`), pushPage. Every list screen = header (stats, search, chips) + PagedListView + FAB add (hidden without permission).

AppNavBar, AppButton (primary / secondary / text / disabled / loading), AppTextField (label inside, error text below),
AppCard, ListRowCard (title, subtitle, trailing, chevron), AppointmentCard (time, client, service·staff, status),
ItemCard (name, meta, price, Add+ / qty stepper), StatusChip, SegmentedTabs (Today/Upcoming/All, Walk-in/Load appointment),
SearchBar, HeroAmountCard (plum), InfoBanner (success/warning/error), **DisplayRow** (read-only label+value — NOT a text field),
EmptyView, ErrorView, LoadingSkeleton, OfflineBanner, PendingSyncBadge, PermissionGate, ConfirmSheet (bottom sheet).

Dashboard kit (`lib/core/widgets/dashboard/`): GradientStatCard (icon, label, value, "Total Count" pill, optional % ring — ONLY a real backend percent, see DECISIONS), ChartCard (title + trailing chip), BarChartView (fl_chart bars, ~5 x labels), RankedProgressList (name, value,
thin progress bar), PeriodChip ("Today ▾" pill), PeriodPickerSheet (bottom sheet, returns chosen value). All texts are
passed in by the caller (ARB), the kit has none.

## 3. Figma flaws to fix in the app (do NOT copy these)
1. **No POS-type picker**; texts hard-code "salon" ("Create a salon account", "Salon details", "Your salon is ready").
   → Welcome + POS picker screens; generic "business" wording in `platform/`, module supplies its own words.
2. **"Checkout unavailable offline"** screen contradicts our rule. → Offline checkout works: "Saved · will sync" receipt,
   pending-sync badge, Sync problems screen.
3. **"Your salon is ready → Back to login"**: register/complete already returns a token. → Go straight to Home.
4. **No staff/permission states**: every tab/button visible. → Hide nav items and buttons by permission; "No access" view.
5. **No business switcher** in Profile. → "My businesses" + "Add a business".
6. **Read-only screens drawn as input fields** (Appointment, Customer, Service, Staff details). → Use DisplayRow; fields only on edit screens.
7. **Two back-button styles** (arrow vs pink chevron box) and **inconsistent bottom nav** (Customers/More screens have no icons
   and show back + nav together). → One AppBar style; nav only on the 4 tab roots (Dashboard, Appointments, POS, Products; no "More" since 1.1.2 - the rest is in the ☰ drawer); pushed screens have back only.
8. **Text too small** in labels/hints (~9–10 px). → Minimum 12 sp (see typography).
9. **Language setting shows "English / [blank] / தமிழ்"** — Sinhala glyphs missing. → Noto Sans Sinhala fallback.
10. **No loading / empty / error states** except payment. → Every list: skeleton, empty, error + retry, pull-to-refresh.
11. **Payment**: only "Cash full / Card full"; no change-to-give, no split. → Show change when cash received > due;
    split payment later (Phase 6) if backend supports it.
12. **Receipt** only has "View invoice". → Share PDF / WhatsApp (online); simple local receipt (offline).
13. Customer phone shows "Not shown in demo"; dates without year in lists — fine for demo, use real data + `intl`.

## 4. Mobile scope (what NOT to build on mobile yet)
Packages/subscription, Shared Web, Referrals, Receipt layout, Notifications settings, Categories editor,
Operating hours editor — these stay on the web app for now (Phase 6+). The mobile drawer shows only what is built.
