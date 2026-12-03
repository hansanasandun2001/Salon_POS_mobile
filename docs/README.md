# Docs index

Read top to bottom the first time. After that, open only the file the task needs.

| File | What it is | Read when |
|---|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Folders, module system, data flow, permissions, offline plan | Before adding a feature or a POS module |
| [DESIGN.md](DESIGN.md) | Colours, fonts, spacing, components, Figma flaws to avoid | Before any UI work |
| [API.md](API.md) | Backend endpoints the app uses, with real response shapes | Before calling a new endpoint |
| [WEB_REFERENCE.md](WEB_REFERENCE.md) | Read-only facts from the web app (features, rules, wording) | When copying a web feature (never copy its fake values) |
| [DECISIONS.md](DECISIONS.md) | Dated decisions and why | Before changing behaviour; add a line for every decision |
| [ROADMAP.md](ROADMAP.md) | Phases, task list, what is done / open | To pick the next task; tick it when done |
| [BACKEND_QUESTIONS.md](BACKEND_QUESTIONS.md) | Open questions / bugs for the backend team (Parts 1-7) | When something needs the server |
| [SECURITY.md](SECURITY.md) | Security setup and checklist (storage, network, R8, signing) | Before a release; before touching auth or storage |
| [PERFORMANCE.md](PERFORMANCE.md) | Start-up time, APK size, frame times, memory (before / after) | Before a release; after a big UI change |
| [OFFLINE_SYNC.md](OFFLINE_SYNC.md) | Plan for offline checkout (drift outbox + sync engine) | When building offline checkout |
| [PHONE_CHECKLIST.md](PHONE_CHECKLIST.md) | What the owner checks on a real phone after installing an APK | Every new APK |
| [TEST_REPORT_2026-12-03.md](TEST_REPORT_2026-12-03.md) | Full test pass of release 1.1.0 | Before the next release (compare) |
| [WORKFLOW.md](WORKFLOW.md) | How the AI assistant works with the owner | AI sessions |
| [screenshots/](screenshots/) | App screenshots (release builds) | README / reviews |
| [design/](design/) | Figma PNG exports (rough reference only) | Building that one screen |
| [archive/](archive/) | Old one-off notes and prompts | Rarely |

Root files: `README.md` (setup), `CONTRIBUTING.md` (branches, commits, PR checklist), `CHANGELOG.md`,
`CLAUDE.md` (rules for the AI assistant).
