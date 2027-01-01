# ADR-SWIFT-S01: Repository Structure (macOS app)

**Date:** 2026-07-25
**Status:** Accepted
**Class:** System (portable across Swift / macOS app projects)
**Amended:** 2026-12-14 (said-swift 0.3.0: the logic package `<Product>Core/`, rule 10; the process imported by `CLAUDE.md`)
**Amended:** 2026-12-15 (said-swift 0.4.0: the process's own rules in a `## Process rules` section; the starter leaves the import as a TODO)
**Amended:** 2026-12-27 (said-swift 0.5.1: the starter ships the import as a TODO that a project replaces at setup; of the said skills only `/said:setup` checks `## Process`)
**Amended:** 2027-01-01 (said-swift 0.8.0: the view package `<Product>UI/`, rule 11; the app target is a shell)

## Problem

An Xcode-built macOS app needs a predictable internal organization so features land in the same places every time, the main-thread boundary is obvious, and context loading stays targeted. Xcode's defaults actively work against this: the New Project template drops every file into one flat group, build settings default to the `.pbxproj`, and `AppDelegate` is the path of least resistance for any logic that needs to run at launch.

**Context:**
- One target compiles as a **single module**, so there is no compiler-enforced boundary between its folders.
- A test of code that lives in the app target needs `xcodebuild test`, which starts the app as the test host. A test of code in a package runs in the test's own process.
- `project.pbxproj` is a generated, merge-hostile file. Anything stored there is invisible to `git diff` review and is the single worst merge-conflict surface in the repo.
- macOS apps carry non-source surface — entitlements, `Info.plist`, asset catalogs, signing identity — that is as load-bearing as the code.
- Optimised for both humans and LLMs finding code by convention.

## Decision

**A thin app target plus two local packages. `AppDelegate` composes; features implement. Logic that needs no window lives in `<Product>Core/`, kept free of AppKit; features and views live in `<Product>UI/`, where they are tested without starting the app. All build settings live in `.xcconfig` files. System frameworks and external systems sit behind service protocols in the view package's `Core/`.**

### Canonical layout

```
project/
├── docs/                              # the SAID spine (this directory)
├── <Product>Core/                     # LOGIC PACKAGE (SwiftPM): no AppKit, no SwiftUI — rule 10
│   ├── Sources/<Product>Core/
│   └── Tests/<Product>CoreTests/      # Swift Testing; `make unit`, seconds, no app host
├── <Product>UI/                       # VIEW PACKAGE (SwiftPM): features, views, seams — rule 11
│   ├── Sources/<Product>UI/
│   │   ├── Features/<Name>/           # FEATURE MODULES — where capability lives (S03)
│   │   ├── Core/                      # cross-feature, feature-agnostic
│   │   │   ├── <Service>/             # external-system / framework seam (S06)
│   │   │   ├── Extensions/            # Foundation/AppKit extensions (Type+Feature.swift)
│   │   │   └── Support/               # logging, errors, small utilities
│   │   └── UI/                        # shared cross-feature views + design tokens
│   └── Tests/<Product>ViewTests/      # Swift Testing; `make unit-ui`, seconds, no app host
├── <Product>/                         # the app target: a shell — ours
│   ├── App/                           # lifecycle + composition root (S05)
│   │   ├── AppDelegate.swift          # thin: builds the environment, hands off
│   │   ├── AppEnvironment.swift       # the composition root's dependency graph
│   │   └── main.swift                 # the entry point — see rule 9
│   ├── Resources/                     # Assets.xcassets, .xib/.storyboard, .strings
│   ├── Supporting/                    # Info.plist, *.entitlements, bridging header
│   └── Build Configs/                 # ALL build settings (S06)
│       ├── Project-Base.xcconfig
│       ├── <Product>-Base.xcconfig
│       └── <Product>-{Debug,Release}.xcconfig
├── <Product>Tests/                    # app-hosted tests: what only the assembled app can show
├── <Product>UITests/                  # XCUITest — optional
├── scripts/                           # build / release / notarize entry points
├── Makefile                           # command facade → scripts + xcodebuild (S06)
├── .swiftlint.yml  .swift-format      # lint / format config (R-GATE-LINT, R-GATE-FORMAT)
└── <Product>.xcodeproj                # (+ .xcworkspace when a package manager needs one)
```

### Rules

1. **`AppDelegate` composes; it doesn't implement.**
   `applicationDidFinishLaunching` builds the dependency graph (S05) and hands control to feature coordinators. It holds no business logic, no window layout, no I/O. If it exceeds ~100 lines, logic has leaked into it.
2. **Features are the unit of implementation.**
   A cohesive capability lives in `<Product>UI/Sources/<Product>UI/Features/<Name>/` and owns its views, view models, feature-local services, and types — see ADR-SWIFT-S03.
3. **All build settings live in `.xcconfig`.**
   The target's Build Settings tab must show no overrides beyond the xcconfig assignment. A setting in `project.pbxproj` is a setting nobody will review — see ADR-SWIFT-S10.
4. **System frameworks and external systems sit behind protocols in `Core/<Service>/`.**
   Never call a permission-gated or process-global framework API directly from a view or view model. The protocol is the seam that makes the feature testable — see ADR-SWIFT-S06.
5. **`Core/` and `UI/` never import `Features/`.**
   The dependency direction is one-way. Because the view package compiles as one module the compiler will not stop you; this is enforced by review and by the folder discipline.
6. **Resources are declarative.**
   No logic in `.xib`/`.storyboard` beyond outlets and actions. Prefer programmatic views or SwiftUI content hosted in AppKit (ADR-SWIFT-S02).
7. **One target per shipped binary.**
   CLI helpers, login items, XPC services, and Spotlight/Share extensions are their own targets with explicit dependency edges and their own xcconfig — never files bolted onto the app target.
8. **Tests mirror the source tree.**
   `<Product>UI/Tests/<Product>ViewTests/Features/<Name>/…` matches `<Product>UI/Sources/<Product>UI/Features/<Name>/…`. A reader who knows where the code is knows where its test is.

9. **The entry point is `main.swift`, not `@main` on the delegate.**
   Construct `NSApplication`, assign the delegate, set the activation policy, call `run()`.
   Verified failure: `@main` on an `NSApplicationDelegate` did **not** invoke
   `applicationDidFinishLaunching` in an app target — the process launched and stayed alive,
   the callback never fired, and no window appeared. Nothing errored, which is what makes it
   expensive to diagnose. The explicit form is also the only one that states activation policy
   plainly, which an agent or menu-bar app must control anyway.

10. **Logic that needs no window lives in `<Product>Core/`, a local Swift package.**
   The app target depends on its library product; the package never imports AppKit, SwiftUI or Cocoa, and `make unit` fails if it does. Its tests run with `swift test` in seconds, without the app host, so a red fails on its assertion at once and a reviewer can re-run one test by name (`make unit-one T=<name>`, ADR-SWIFT-S11). Models, parsing, rules, formatting and pure decisions belong here; views, view models bound to AppKit and `Core/<Service>/` seams belong to the view package (rule 11). Evidence: an app grown on the single-module layout imported AppKit and a media stack into its model and spent about 160 carve-out commits in nine days to undo it.

11. **Features and views live in `<Product>UI/`, a second local Swift package.**
   The app target depends on its library product and keeps `App/`, `Resources/`, `Supporting/` and `Build Configs/`. The view package depends on `<Product>Core`; the dependency never goes back. Its tests run with `swift test` in seconds, in their own process, on windows placed far outside every screen (`make unit-ui`, ADR-SWIFT-S11 rule 1b).
   - **A separate package, not a second target in `<Product>Core/`.** `make unit` stays as fast as the logic alone, because it never compiles a view. The cost is that Core is compiled once for each package's `.build`.
   - **The `public` surface is what the shell calls:** a feature's factory, its coordinator, and the service types that `AppEnvironment` builds. Everything else stays `internal`; tests use `@testable import`.
   - **It is app code, not a library.** `Package.swift` states the app target's concurrency posture (`.defaultIsolation(MainActor.self)` and the upcoming features), because a package does not read the xcconfig files. It also makes warnings errors in Release. The `-warn-long-*` compile-time alarms of `Project-Base.xcconfig` do not reach the package.
   - **The test target is `<Product>ViewTests`.** `<Product>UITests` is the name of the XCUITest target.

### Dependency direction

```
App/ (composition root, app target)  →  Features/<Name>/  →  Core/<Service>/  →  system frameworks / external
                         ↘   UI/ (shared views)   ↗
```

Lower layers never import upward. **Features never reach into another feature's internals** — share via `Core/`, `UI/`, or dependency injection (ADR-SWIFT-S05).

### When the single-module boundary is not enough

Swift's `internal` is module-wide, so nothing prevents a view from calling another feature's service. The packages of rules 10 and 11 are the boundaries the starter enforces from day one: logic, views, shell. Beyond it, two escalations, in order:

1. **Convention + review** (default). Cheap, sufficient for a single-team app.
2. **Another local SPM package per boundary.** Move `Core/<Service>/` or a feature into `Packages/<Name>/` and depend on it from the view package. Now `public` is a real contract and the compiler enforces it. Do this when a boundary has been violated twice, not preemptively — it costs build-graph complexity and slows incremental builds.

Do **not** reach for a split beyond the two packages as the starting layout. Most macOS apps never need it.

## The process is a file the instructions import

The repo's development process (how work is planned, built, checked and closed) is not written into `CLAUDE.md`. It lives in one file, `docs/process-<id>.md`, which `CLAUDE.md` imports from its `## Process` section. The starter ships `docs/process-said.md` and leaves the import line as a TODO, `<!--TODO: @docs/process-<id>.md-->`; a repo built from it writes the live line of the process it runs.

- **The section.** `## Process` names the process in words and holds one live import line, `@docs/process-<id>.md`; the starter ships a TODO in its place, and a project replaces it at setup. It sits after `## Earned rules`.
- **The TODO.** The starter ships the import in an HTML comment, `<!--TODO: @docs/process-<id>.md-->`, and a project replaces it with the live line at setup (`/said:setup --fix`); without a live import `/said:setup` reports a BLOCKER. Claude Code does not expand an import inside a comment. That is a checked fact, not a documented one; the starter's `upgrade/import-off-check.sh` checks it. If the comment ever expands, the import goes in a code span instead (`` `@docs/process-<id>.md` ``), which is documented as not expanded.
- **Changing it.** Write `docs/process-<other>.md`, then point the import line at it and change the section's first line. The old file may stay in the repo, not imported.
- **What a process file holds:**
  - the process id and the skills or agents that run it;
  - where the plan lives;
  - the unit of work and its templates;
  - the path of a unit;
  - who commits, when, and where;
  - what closes a unit;
  - its own rules, in a `## Process rules` section, one line each under an `R-PROCESS-*` id
  - the precedence: Hard constraints, then earned rules, then the process's rules and the QA contract, then conventions and rule files, then the plan, then the specs.
- **What a process file must not hold:**
  - a stack gate (those stay in `CLAUDE.md` and the QA checklist);
  - an earned rule (those stay in `CLAUDE.md`);
  - anything a script parses.
- **What stays in `CLAUDE.md`**, whatever the process: `## Lane` and `## Earned rules`, because the engine's scripts read them there and do not follow imports; the stack's commands, references and gates; and the project part with `## Hard constraints`.
- **The file is the repo's own.** A starter or plugin ships one only as a starting copy; the repo edits it. Of the said skills only `/said:setup` checks `## Process`. `/said:impl`, `/said:said` and `/said:debrief` read the commit rule there when `R-COMMIT-01` points to it, and commit nothing when no process is on. The other skills run on a repo whatever it says.

## Out of scope

- **Feature internals** — ADR-SWIFT-S03.
- **Service-module internals** — ADR-SWIFT-S06.
- **Wiring / DI** — ADR-SWIFT-S05.
- **Build settings, signing, distribution** — ADR-SWIFT-S10.
- **Where user data and settings live on disk** — ADR-SWIFT-S08 (this ADR covers the *repo*, not the *installed footprint*).

## Alternatives considered

| Option | Verdict |
|---|---|
| `App/` in the app target, `Features/` + `Core/` + `UI/` in the view package, settings in xcconfig | **Chosen** — predictable locations, reviewable build config, testable seams |
| Xcode default flat group, settings in the target editor | Rejected — every setting change is an unreviewable `pbxproj` diff; no seams |
| MVC-by-kind (`Controllers/`, `Views/`, `Models/`) | Rejected — a feature's files scatter across three folders; touching one capability means three directories |
| One logic package from day one (`<Product>Core/`) | **Chosen** (0.3.0) — the window-free logic gets a compiler-checked boundary and a test tier that runs in seconds; one package, not one per feature |
| One view package from day one (`<Product>UI/`) | **Chosen** (0.8.0) — a test of a view runs in seconds without starting the app; moving the views out later touches every file and every access level |
| Features and views in the app target | Rejected (0.8.0) — every view test goes through `xcodebuild test` and starts the app |
| Views as a second target in `<Product>Core/` | Rejected (0.8.0) — `swift test` on one package builds all its targets, so the logic tier would pay for the views |
| Multi-module SPM from day one (`Packages/*` per feature) | Rejected as the default — real enforcement, but pays build-graph and incremental-build cost before any boundary has been violated. Available as an escalation |
| Workspace of several app targets | Rejected — one shipped binary; a second target is a second thing to sign, notarize, and keep in version lockstep |

## Consequences

**Positive:** predictable locations for humans and LLMs; build configuration is a reviewable text diff; `pbxproj` conflicts drop to file-membership changes only; each external system has exactly one swappable seam; `AppDelegate` stays readable.

**Negative:** more folders than Xcode's default; inside the view package the `Core/`→`Features/` direction has no compiler enforcement and depends on review; two packages are in the build graph and Core compiles once for each package's tests; what the shell uses must be `public`; the concurrency posture and the deployment target are written in the xcconfig and in each `Package.swift`, and must agree.

## Related

- **Stack:** [ADR-SWIFT-S02](ADR-SWIFT-S02-app-stack.md) — language, UI framework, and dependency policy this layout assumes.
- **Feature internals:** [ADR-SWIFT-S03](ADR-SWIFT-S03-feature-structure.md) — the anatomy of `Features/<Name>/`.
- **Service modules:** [ADR-SWIFT-S06](ADR-SWIFT-S06-pure-service-modules.md) — the `Core/<Service>/` seam.
- **Dependency injection:** [ADR-SWIFT-S05](ADR-SWIFT-S05-dependency-injection.md) — how features receive services.
- **Build & distribution:** [ADR-SWIFT-S10](ADR-SWIFT-S10-build-signing-distribution.md) — the `Build Configs/` layer and the `Makefile` facade.
- **Conventions:** [`../conventions.md`](../conventions.md).
