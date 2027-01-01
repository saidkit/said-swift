# CLAUDE.md — said-swift Development Guide

## Lane

SAID lane definition. Every path below is relative to this lane's root.

- SAID.lane:         said-swift
- SAID.version:      said@1.0.1
- SAID.starter:      said-swift@0.7.0
- SAID.docs-root:    docs/
- SAID.mounts:       [<Product>/, <Product>Core/, <Product>UI/]
- SAID.feature-spec: docs/features/<id>.md
- SAID.task-log:     docs/features/<id>.tasks.md
- SAID.working:      docs/working/<id>/
- SAID.id-shape:     <FEAT>-<NN>
- SAID.adr-prefix:   ADR-<LANE>-*
- SAID.surface:      native
- SAID.reviewers:    [native-build]
- SAID.commands:     make ci
- SAID.profile:      code

## Project Overview
**Project**: <PROJECT> — <one line: what this app is>
**Template**: said-swift — Swift 6 / AppKit macOS app starter (the `ADR-SWIFT-S0x` spine + `docs/` contract)
**Architecture**: `AppDelegate` composes → `Features/<Name>/` implement → `Core/<Service>/` wraps system frameworks; logic in the `<Product>Core` package, features and views in the `<Product>UI` package, the app target a shell; AppKit shell hosting SwiftUI content; strict concurrency

## Quick Start
Start with **this file only**. Then load deeper context by task — see **Implementation References** (what to read before changing code) and **Context Loading** (what to load, when).

## Implementation References (Check BEFORE changing code)

| Creating / Changing… | Read First |
|---|---|
| ADR landscape (the starter's records, the lane's own, naming) | `docs/adr/README.md` |
| Repo structure / where code goes | `docs/adr/ADR-SWIFT-S01-repository-structure.md` |
| Stack (Swift version, AppKit vs SwiftUI, dependencies) | `docs/adr/ADR-SWIFT-S02-app-stack.md` |
| Feature internals (Views / State / Services, MainActor boundary) | `docs/adr/ADR-SWIFT-S03-feature-structure.md` |
| Touching a system framework or external system | `docs/adr/ADR-SWIFT-S06-pure-service-modules.md` |
| Wiring dependencies / adding to the composition root | `docs/adr/ADR-SWIFT-S05-dependency-injection.md` |
| Build settings, signing, entitlements, notarization, versioning | `docs/adr/ADR-SWIFT-S10-build-signing-distribution.md` |
| Concurrency, actor isolation, bridging a callback | `docs/adr/ADR-SWIFT-S07-concurrency-and-main-thread.md` |
| Where a piece of state lives on disk | `docs/adr/ADR-SWIFT-S08-settings-and-data-storage.md` |
| Error handling, logging, alerts | `docs/adr/ADR-SWIFT-S09-error-handling-and-logging.md` |
| Coding conventions (how-to, code patterns) | `docs/conventions.md` |
| Architecture overview | `docs/vision.md` |
| Surface UX shape | `docs/ux/README.md` |
| Surface UX checklist, checked by hand | `docs/qa/feature-ux-checklist.md` |
| Quality-gate definitions (`R-GATE-*`) | `docs/qa/feature-qa-checklist.md` |
| Which gate runs when / adding a gate / tool conflicts | `docs/adr/ADR-SWIFT-S11-quality-gates.md` |

## Context Loading Strategy

**Start light → add as needed → keep the working set lean (< ~50k tokens).**

**1. Session start (always):** this guide.

**2. Add by task type:**
- Code review / understanding → `docs/conventions.md`
- Touching a framework → `ADR-SWIFT-S06` + `ADR-SWIFT-S07`
- Build / signing / release → `ADR-SWIFT-S10` + `docs/qa/feature-qa-checklist.md`
- Adding or moving a quality gate → `ADR-SWIFT-S11`
- Architecture → `docs/vision.md` + `docs/idea.md` + `docs/adr/README.md`

**3. Load implementation files (only when editing):**
- Feature work → `<Product>UI/Sources/<Product>UI/Features/<Name>/`
- Wiring → `<Product>/App/`
- Framework seam → `<Product>UI/Sources/<Product>UI/Core/<Service>/`
- Build config → `<Product>/Build Configs/*.xcconfig`

## File Structure
- `docs/`
  - `idea.md` - product context (why)
  - `vision.md` - technical architecture (what)
  - `conventions.md` - code patterns (how)
  - `process-<id>.md` - the process this repo runs, imported by `CLAUDE.md` § Process
  - `adr/ADR-SWIFT-SXX-topic.md` - STARTER ADRs, came with the starter
  - `adr/ADR-<LANE>-00x-topic.md` - the lane's own ADRs
  - `features/` - the process's specs, task logs and templates (§ Process): read `README.md` for structure reference
  - `qa/feature-qa-checklist.md` - `R-GATE-*` definitions (the only place `verify:` lives); `qa/feature-ux-checklist.md` - the per-surface UX checklist, checked by hand
  - `ux/` - UX shape specs (shell, menubar, settings, lists, errors)
  - `working/<id>/` - the process's working folder (SAID: per feature), never cited from a task body

## Navigation Map

| Type | Location | Load When |
|---|---|---|
| Composition root | `<Product>/App/` | wiring a dependency, launch sequencing |
| Logic | `<Product>Core/` | any behaviour that needs no window |
| Feature modules | `<Product>UI/Sources/<Product>UI/Features/<Name>/` | building a feature |
| Framework seams | `<Product>UI/Sources/<Product>UI/Core/<Service>/` | touching a system framework |
| Shared UI | `<Product>UI/Sources/<Product>UI/UI/` | extracting cross-feature views |
| Build settings | `<Product>/Build Configs/*.xcconfig` | any build/signing change |
| Entitlements / Info.plist | `<Product>/Supporting/` | capabilities, URL schemes, permissions |
| ADRs | `docs/adr/ADR-<LANE>-XXX-topic.md` | an architectural decision |

## Development Commands

Run from the repo root through `make` (the command facade → `scripts/` + `xcodebuild`):

```bash
make doctor         # what can run, hooks installed, lint scope agreement
make unit           # LOGIC tier (seconds) — the <Product>Core package's tests, no app host
make unit-one T=<name>  # one test by name — re-run a red
make unit-ui        # VIEW tier (seconds) — the <Product>UI package's tests, no app host, nothing on screen
make unit-ui-one T=<name>  # one view test by name
make pre-commit     # FAST tier (seconds) — format-check + lint
make ci             # FULL tier (minutes) — + unit + unit-ui + build + test   ← run at task close
make validate       # RELEASE tier — R-GATE-SIGN + R-GATE-HARDENING (needs a built bundle)
make tooling-check  # assert swift-format and SwiftLint agree — after any config change
make install-hooks  # pre-commit hook → fast tier, pre-push hook → full tier
make format         # rewrite in place (your editor should do this on save)
make scan           # opt-in: gitleaks + periphery
make clean
```

Gates are **tiered by cost** — in Swift the build *is* the typecheck and costs minutes, so a
pre-commit hook that builds gets bypassed, and a bypassed gate is worse than none
(ADR-SWIFT-S11).

Never inline a raw `xcodebuild` invocation into a doc, a task entry, or CI — add a `Makefile` target instead (ADR-SWIFT-S10).

## Core Principles
- **Context Efficiency** — load only what you need
- **KISS** — simple solutions over complex
- **MVP First** — working version, then improve
- **Compile-time safety** — let the type system and strict concurrency catch it
- **Main thread is sacred** — anything that can block doesn't run on it
- **Test Everything** — untested code is broken code; logic is tested without a window, views in `<Product>UI/` in a window off every screen (`make unit-ui`); no test needs a permission prompt

## Claude Code Reminders
- **Before starting a unit of work (feature, task)**, re-read the process rules (`## Process rules` of the imported process).
- **Context Management**: start with this guide only, add incrementally
- **File Loading**: only load files you're actively editing
- **Quality Gates**: always run `make ci` before marking complete; if a gate cannot run, say which and why — never claim a pass that didn't happen
- **UI change**: run the app for a UI-affecting change
- **Read First**: always read files before editing them
- **Build settings**: `.xcconfig` only, never the Xcode target editor
- **Diagrams**: use Mermaid or nested outlines — NEVER ASCII art / pseudographics
- **Markdown**: one line per paragraph; bullets one line each; no hard-wrap; prefer lists over tables — use tables only when necessary

## Documentation Rules
IMPORTANT: NEVER use ASCII/Unicode box-drawing characters for diagrams.
Use instead:
1. **Mermaid** (preferred for complex flows)
2. **Nested outlines** (simpler alternative)

## Quality Gates
Before marking complete:
- [ ] `make ci` clean — R-GATE-FORMAT, R-GATE-LINT, R-GATE-BUILD, R-GATE-TEST
- [ ] `make validate` — R-GATE-SIGN + R-GATE-HARDENING (signing / entitlements / release tasks only)
- [ ] `make tooling-check` — R-GATE-TOOLING (only if a lint/format config or tool version changed)
- [ ] New dependency or entitlement justified — R-GATE-DEPS

**`make ci` is the task-close bundle**, not `make pre-commit` — the latter is the fast inner-loop
subset. Rule definitions and tiers: `docs/qa/feature-qa-checklist.md`. Tiering rationale:
`docs/adr/ADR-SWIFT-S11-quality-gates.md`.

---

**Usage Philosophy**: Start minimal, expand thoughtfully, clean up regularly.

---

## Earned rules
Full context in linked ADR or files:
- **R-SWIFT-01** — **`AppDelegate` composes, it doesn't implement** — it builds `AppEnvironment` and hands off; no logic (also ADR-SWIFT-S05) → docs/adr/ADR-SWIFT-S01-repository-structure.md
- **R-SWIFT-02** — **All build settings live in `.xcconfig`** — a setting in `project.pbxproj` is a setting nobody reviewed → docs/adr/ADR-SWIFT-S10-build-signing-distribution.md
- **R-SWIFT-03** — **UI is `@MainActor`, logic is not** — annotate the type; blocking work never runs on the main actor (also ADR-SWIFT-S07) → docs/adr/ADR-SWIFT-S03-feature-structure.md
- **R-SWIFT-04** — **Every legacy callback hops explicitly, on its first line** — a C/ObjC callback carries no isolation information → docs/adr/ADR-SWIFT-S07-concurrency-and-main-thread.md
- **R-SWIFT-05** — **`DispatchQueue.main.sync` is forbidden** — deadlocks now or later, never correct → docs/adr/ADR-SWIFT-S07-concurrency-and-main-thread.md
- **R-SWIFT-06** — **One import site per framework** — the `Live<Service>` file; contracts speak the app's types, never `AXUIElement`/`OSStatus` → docs/adr/ADR-SWIFT-S06-pure-service-modules.md
- **R-SWIFT-07** — **Never cast `NSApp.delegate`** — if an object needs it, it should have been handed it → docs/adr/ADR-SWIFT-S05-dependency-injection.md
- **R-SWIFT-08** — **No singletons with I/O, state, or permissions** — `static let shared` is for immutable values → docs/adr/ADR-SWIFT-S05-dependency-injection.md
- **R-SWIFT-09** — **Three stores, split by the text-editor test** — `UserDefaults` for app settings, a user-visible dir for hand-authored config, Application Support for generated data → docs/adr/ADR-SWIFT-S08-settings-and-data-storage.md
- **R-SWIFT-10** — **Expected vs unexpected decides the response** — expected failures surface in place; unexpected ones are logged; alerts are for decisions → docs/adr/ADR-SWIFT-S09-error-handling-and-logging.md
- **R-SWIFT-11** — **`os.Logger`, never `print`** — a background app has no stdout → docs/adr/ADR-SWIFT-S09-error-handling-and-logging.md
- **R-SWIFT-12** — **Permission failures get a route, not a message** — a System Settings deep link, not an OK button → docs/adr/ADR-SWIFT-S09-error-handling-and-logging.md
- **R-SWIFT-13** — **Gates are tiered by cost, and both git hooks are wired** — `pre-commit` fast, `pre-push` full; a bypassed gate is worse than none → docs/adr/ADR-SWIFT-S11-quality-gates.md
- **R-SWIFT-14** — **One owner per concern, asserted** — where swift-format and SwiftLint overlap the formatter wins, and `make tooling-check` proves they agree → docs/adr/ADR-SWIFT-S11-quality-gates.md
- **R-SWIFT-15** — **`get-task-allow` never ships** — debugger attach on a release build, and a notarization rejection → docs/adr/ADR-SWIFT-S10-build-signing-distribution.md
- **R-SWIFT-16** — **Write `@MainActor` and `nonisolated` explicitly** — never rely on the absence of an annotation; default isolation is a build setting → docs/adr/ADR-SWIFT-S07-concurrency-and-main-thread.md
- **R-SWIFT-17** — **Bundle ID and `CFBundleVersion` are one-way doors** — TCC grants and update floors are keyed to them → docs/adr/ADR-SWIFT-S10-build-signing-distribution.md
- **R-RELEASE-01** — Releases of this repo follow its release ADR → docs/adr/ADR-SWIFT-S12-release-procedure.md
- **R-COMMIT-01** — Commits follow the process's rule R-PROCESS-COMMIT → CLAUDE.md#process

## Process
The process this repo runs (how work is planned, built, checked and closed) is the file imported below.
<!--To change the process, write `docs/process-<id>.md` and import it instead (`ADR-SWIFT-S01` § The process is a file the instructions import). The starter ships the TODO below; a project replaces it with the live line at setup (`/said:setup --fix`). -->
<!--TODO: @docs/process-<id>.md-->

<!-- ============================================================================
     PROJECT-SPECIFIC SECTION — intentionally empty in the said-swift starter.
     A consuming app appends its product overview, repository topology, platform
     integrations, signing identity, and open questions here
     (Model A: one file = template + project section).
     ============================================================================ -->

## Hard constraints
<!-- Custom standing directives for this project, one line each (for example "every app launch from a test or tool sets MYAPP_DATA to a fresh temp dir"). They bind every session, agent and process; a broken one is a P0 in any review. Empty until the project defines one. -->
