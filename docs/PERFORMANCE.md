# Performance (release 1.1.0, measured 2026-12-03)

**Before** = release / profile build of commit `566a9a4` (all 1.1.0 fixes, none of the performance changes).
**After** = `1.1.0+4`. Same emulators, same live backend, same test login.
Emulators run on the PC's CPU, so absolute times are worse than a real phone; compare before vs after only.

## How it was measured
| What | How |
|---|---|
| Frame times | `integration_test/perf_test.dart` with `flutter drive --profile` on the **Pixel 6a API 34** emulator (20:9). Logs in, opens Dashboard, Appointments, POS, Customers, waits 12 s for data, then 3 flings down + 3 up. Frame build / raster times come from `SchedulerBinding.addTimingsCallback` (`build/perf/<screen>.json`). The QA login is passed with `--dart-define` only. |
| Cold start | `adb shell am start -W` (`TotalTime`), app force-stopped first, logged out (opens on Login), 5-6 runs, median. Pixel 6a API 37 emulator. |
| APK size | file size of the release outputs of `tool/build_apk.ps1`. |
| Memory | release build, 5 minutes of tab switching and scrolling by an adb script, then `dumpsys meminfo lk.salora.pos` (TOTAL PSS). |

## Frame times while scrolling (ms; budget 16.7 ms at 60 Hz)
| Screen | Build avg | Build p99 | Raster avg | Raster p90 | Raster p99 | Frames over budget (build / raster) |
|---|---|---|---|---|---|---|
| Dashboard before | 3.2 | 24.4 | 47.0 | 59.8 | 360.6 | 7 / 222 of 253 |
| Dashboard after | 2.3 | 16.4 | **25.1** | **39.2** | **58.0** | 3 / 249 of 330 |
| Appointments before | 2.3 | 17.1 | 28.8 | 47.4 | 102.0 | 4 / 207 of 272 |
| Appointments after | 1.8 | 10.0 | 20.2 | 31.4 | 45.4 | 0 / 192 of 287 |
| POS before | 2.8 | 14.7 | 35.7 | 56.3 | 111.2 | 3 / 219 of 263 |
| POS after | 1.4 | 7.0 | 22.2 | 36.6 | 54.3 | 2 / 188 of 281 |
| Customers before | 1.5 | 6.0 | 22.2 | 32.3 | 48.1 | 0 / 236 of 318 |
| Customers after | 1.6 | 7.3 | 21.9 | 34.1 | 47.6 | 0 / 230 of 331 |

Reading it: Dart **build** time is far inside the budget on every screen. **Raster** time is dominated by the emulator's
software GPU (also on Customers, which did not change), so "frames over budget" is not meaningful here; the Dashboard
raster time halved and its worst frames dropped from 361 ms to 58 ms (charts on their own layer, smaller logo decode).
More frames were drawn in the same scroll time after the change (smoother). Check on a real phone with
`flutter run --profile` + DevTools (Performance tab) before the next release.

## Cold start, APK size, memory
| Metric | Before | After |
|---|---|---|
| Cold start to Login, median of 5-6 (API 37 emulator; logged-in runs were too noisy while the other emulator was building) | 2.0 s (1.4-2.7) | 2.3 s (2.2-2.6) - no real change: engine start dominates; non-critical calls now wait 3 s after the first screen |
| Universal APK | 65.3 MB | 66.0 MB (+0.7 MB: R8 keep rules for the plugins) |
| arm64-v8a APK (share on WhatsApp) | – (not built) | **24.7 MB** (-62 %) |
| AAB for Google Play | – (not built) | 64.3 MB upload; Play delivers ~25 MB per phone |
| Logo asset | 389 KB, 1591×633 decoded | 169 KB, decoded at display size |
| Memory after 5 min (TOTAL PSS) | 122.8 MB (native heap 46.0 MB) | 123.2 MB (native heap 37.8 MB) - same total; image memory lower |

## What was changed (and why)
| Change | Why |
|---|---|
| arm64-v8a APK + AAB next to the universal APK | the universal APK carries native code for 3 CPU types (~20 MB each); phones only need one |
| Logo 965×384, `BrandLogo` with `cacheHeight` | was decoded at 1591×633 (~4 MB RGBA) on splash, login and drawer |
| `RepaintBoundary` around the bar charts | scrolling the Dashboard no longer repaints the charts |
| Picker lists cached 2 min, refreshed on every change / sale | POS and the booking form stop re-downloading services, staff and products every time |
| Notifications, platform notice, `/auth/me` wait 3 s after start | the Dashboard's own calls go first on a slow server |
| `--tree-shake-icons`, R8 shrink, obfuscation | smaller code, unused icons and resources removed |

Already in place before this release: one Dio client, `ListView.builder` / paged lists, one provider per Dashboard
section, debounced search, search cache 60 s, parallel Dashboard calls.

## Not done (and why)
- **Font subsetting** (Inter 856 KB, Noto Sans Sinhala 1.15 MB, Tamil 333 KB): needs `fonttools` on the PC, would
  save ~1 MB, and a missing glyph would break Sinhala / Tamil text. Revisit with a glyph test.
- **Server gzip**: the backend sends plain JSON (459 KB for `openapi.json`); the app already asks for gzip. Asked in
  BACKEND_QUESTIONS Part 8.
- **Cancel requests when leaving a screen**: autoDispose providers already drop the result; Dio cancel tokens per screen
  would add code for little gain on these small lists.

# Release 1.1.2 (measured 2026-12-09)

Same method as 1.1.0. Emulators: Pixel 6a **API 37** (Android 17 preview, 16 KB pages, 20:9) and **API 34** (20:9).
"Before" = first 1.1.2 release build; "after" = with the start-up change below.

| Metric | 1.1.0 | 1.1.2 before | 1.1.2 after | Target |
|---|---|---|---|---|
| Cold start to first frame (Login), API 34, median of 6 | – | 1.62 s (1.44-2.37) | **1.30 s** (1.19-1.36) | < 1.5 s ✅ |
| Cold start, API 37, median of 6 | 2.3 s | 2.46 s (2.06-5.11) | **1.07 s** (1.03-1.33) | ✅ |
| Universal APK | 66.0 MB | 66.1 MB | 66.1 MB | – |
| arm64-v8a APK | 24.7 MB | 24.8 MB | 24.8 MB | – |
| AAB | 64.3 MB | 64.4 MB | 64.4 MB | – |
| Monkey 5000 events (logged out), API 34 | – | – | no crash, no ANR, 0 `E/flutter` | ✅ |

Start-up change: the saved language and theme are read from encrypted storage **in parallel** before the first frame
(each read is an Android Keystore round-trip). Part of the API 37 gain is emulator noise (its first run was 5.1 s).

Monkey on API 37: "Input dispatching timed out (Application does not have a focused window)" right after the app
window is shown. The **system Settings app gets the same ANR at event 3** with the same command, so it is a bug of the
API 37 preview emulator image (window focus), not of the app.

### Frame times while scrolling (API 34, profile, `perf_test.dart`, QA Test Salon Dec2)
| Screen | Build avg | Build p99 | Raster avg | Raster p99 | Frames over budget (build / raster) |
|---|---|---|---|---|---|
| Dashboard | 1.0 | 2.8 | 16.9 | 30.5 | 0 / 204 of 457 |
| Appointments | 1.4 | 5.3 | 23.2 | 57.1 | 0 / 260 of 339 |
| POS | 0.9 | 3.0 | 16.6 | 30.7 | 0 / 184 of 464 |
| Customers | 0.7 | 1.4 | 15.1 | 25.9 | 0 / 101 of 398 |

Dart build time is far inside the 16.7 ms budget everywhere (0 build frames over budget; 1.1.0 build p99 was
16.4 / 10.0 / 7.0 / 7.3 ms). Raster time is the emulator's software GPU, as in 1.1.0. The test salon has little data, so
the lists are shorter than in the 1.1.0 run: compare build times, not frame counts.

### Memory and Dashboard time
- Memory after 5 minutes (31 rounds of drawer -> Customers -> scroll -> back, staff user): **108.1 MB TOTAL PSS**,
  native heap 41.4 MB (1.1.0: 123.2 MB with the owner of a bigger salon - not like-for-like).
- App start -> Dashboard data (already logged in, normal network): Dashboard visible at ~3-4 s (includes the fixed
  1.8 s brand splash), data within ~2 s after that. API timings: login 1.35 s, `dashboard/summary` 0.2 s.
  Suggestion: a 1.0 s splash would show the Dashboard ~0.8 s sooner (owner decision).
- EDGE (emulator speed + delay): skeleton, then data after ~9 s, no error.
Changes in 1.1.2 that affect frames: content-shaped skeletons (a single `FadeTransition` per list, no per-row
animation), `AnimatedSwitcher` on Dashboard sections (200 ms, off with "Remove animations"), tabular figures.
R8 minify + shrink, obfuscation and `--tree-shake-icons` are still on (checked in `build.gradle.kts` and the build log).
