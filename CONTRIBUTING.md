# Contributing

Thanks for helping with Salora POS Mobile. Read `README.md`, `docs/README.md` and
`docs/ARCHITECTURE.md` first.

## Branches
- Never push to `main`. Every change goes through a pull request.
- Branch names: `feat/<short-name>` (new feature), `fix/<short-name>` (bug), `chore/<short-name>`
  (tooling, deps, release), `docs/<short-name>`, `refactor/<short-name>`, `release/<version>`.

## Commits - Conventional Commits
`<type>(<scope>): <summary>` in English, imperative, max ~72 characters.
Types: `feat`, `fix`, `perf`, `refactor`, `style`, `test`, `docs`, `chore`, `ci`.
Examples: `feat(orders): web orders list`, `fix(nav): Tamil labels never touch`.
One logical change per commit.

## Code rules (short)
- Feature folders: `features/<feature>/{data,domain,presentation}`; `snake_case.dart` files;
  one public widget per screen file; tests mirror `lib/` under `test/`.
- Screen → Provider → Repository → ApiService. No Dio in screens.
- No hard-coded user text (ARB en/si/ta), colours, sizes (theme tokens), URLs (`Env`) or role
  checks (use `can('<permission>')`).
- Every screen handles loading, empty, error + Retry and offline; every create / update / delete
  shows a SnackBar.
- No `print` / `debugPrint`: use `AppLogger`. Never log tokens, passwords, phone numbers or bodies.
- Ask before adding a package.

## Pull request checklist
- [ ] `flutter analyze --no-fatal-infos` is clean
- [ ] `dart format --output=none --set-exit-if-changed lib test` passes
- [ ] `flutter test` passes (new logic has tests)
- [ ] Screenshots (en + si or ta, light or dark) for UI changes
- [ ] `CHANGELOG.md` updated (user-visible changes)
- [ ] `docs/ROADMAP.md` / `docs/DECISIONS.md` updated when something was decided or finished
- [ ] No secrets: `env/*.json`, `key.properties`, `*.jks`, tokens, passwords

## Reviews
- At least one approval from a code owner (`.github/CODEOWNERS`) before merging.
- CI must be green. The author merges after approval (squash or merge commit).
- Reviewers check: architecture rules above, permissions, translations, error states, tests.
