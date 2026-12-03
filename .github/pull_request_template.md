## What and why
<!-- One or two sentences. Link the issue / roadmap row. -->

## How to test
<!-- Screen, steps, expected result. Mention staff vs owner and offline if relevant. -->

## Screenshots
<!-- en + si or ta; light or dark. Delete for non-UI changes. -->

## Checklist
- [ ] `flutter analyze --no-fatal-infos` clean
- [ ] `dart format --output=none --set-exit-if-changed lib test` passes
- [ ] `flutter test` passes; new logic has tests
- [ ] Text in ARB files (en / si / ta); no hard-coded colours, sizes or URLs
- [ ] Loading / empty / error + Retry / offline handled; SnackBar after create / update / delete
- [ ] `CHANGELOG.md`, `docs/ROADMAP.md`, `docs/DECISIONS.md` updated if needed
- [ ] No secrets (`env/*.json`, `key.properties`, `*.jks`, tokens, passwords)
