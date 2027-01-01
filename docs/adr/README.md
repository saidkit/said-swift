# Architecture Decision Records

Point-in-time records of **why** a non-obvious decision was made. ADRs are history, not live state — read the relevant one when working in that area; **don't preload all of them**, and verify against the actual code (an ADR may have been superseded).

Two kinds live here:

- **STARTER ADRs** (`ADR-SWIFT-S0x`) came with the starter: cross-cutting decisions **portable across Swift / macOS app projects** (repo anatomy, stack, patterns, build chain).
- **The lane's own ADRs** (`ADR-<LANE>-00x`) are the decisions of *this* project. The starter ships none: the first one is yours. `<LANE>` is the id of the lane, the one in `SAID.adr-prefix:`.

## Quick Reference: the STARTER ADRs

| Load this | When you need to |
|---|---|
| ADR-SWIFT-S01-repository-structure.md | Understand where code goes (app target and `<Product>UI/` layout, xcconfig, dependency direction) |
| ADR-SWIFT-S02-app-stack.md | Choose / understand the stack (Swift 6, AppKit shell + SwiftUI content, dependency policy) |
| ADR-SWIFT-S03-feature-structure.md | Lay out a feature's internals (Views / State / Services, the `@MainActor` boundary) |
| ADR-SWIFT-S04-versions-and-upgrades.md | Stamp or read the starter's release; walk its upgrade playbooks |
| ADR-SWIFT-S05-dependency-injection.md | Wire dependencies (`AppEnvironment`, per-feature `Deps`, no singletons) |
| ADR-SWIFT-S06-pure-service-modules.md | Wrap a system framework or external system behind a contract |
| ADR-SWIFT-S07-concurrency-and-main-thread.md | Cross an isolation boundary, bridge a callback, or keep work off the main thread |
| ADR-SWIFT-S08-settings-and-data-storage.md | Decide where a piece of state lives on the user's disk |
| ADR-SWIFT-S09-error-handling-and-logging.md | Handle a failure, log it, or decide whether the user sees it |
| ADR-SWIFT-S10-build-signing-distribution.md | Build, sign, notarize, version, or ship |
| ADR-SWIFT-S11-quality-gates.md | Add or move a quality gate or a test tier (`make unit`, `make unit-ui`), or reconcile the formatter with the linter |
| ADR-SWIFT-S12-release-procedure.md | Release the repo: the tag shape, the landing branch, who pushes, when a release is done, the steps |

## Index

### STARTER ADRs

| ADR | Topic |
|---|---|
| ADR-SWIFT-S01-repository-structure.md | Repository structure (app target shell, `<Product>Core/` and `<Product>UI/` packages; settings in xcconfig; one-way dependency direction) |
| ADR-SWIFT-S02-app-stack.md | App stack (Swift 6 strict concurrency; AppKit shell with SwiftUI content; near-zero dependencies) |
| ADR-SWIFT-S03-feature-structure.md | Feature structure (feature anatomy along the `@MainActor` boundary) |
| ADR-SWIFT-S04-versions-and-upgrades.md | Versions and upgrades (the stamp, the CHANGELOG, the `upgrade/` playbooks) |
| ADR-SWIFT-S05-dependency-injection.md | Dependency injection (`AppDelegate` composition root; `AppEnvironment`; per-feature `Deps`) |
| ADR-SWIFT-S06-pure-service-modules.md | Pure service modules (system frameworks and external systems behind contracts) |
| ADR-SWIFT-S07-concurrency-and-main-thread.md | Concurrency & the main-thread boundary (actor isolation; explicit hops from legacy callbacks) |
| ADR-SWIFT-S08-settings-and-data-storage.md | Settings & data storage (three stores split by the text-editor test) |
| ADR-SWIFT-S09-error-handling-and-logging.md | Error handling & logging (typed per-seam errors; expected vs unexpected; `os.Logger`) |
| ADR-SWIFT-S10-build-signing-distribution.md | Build, signing & distribution (xcconfig layering; `make` facade; notarize -> staple; derived versioning) |
| ADR-SWIFT-S11-quality-gates.md | Quality gates (tiering by feedback cost; the test tiers `make unit` and `make unit-ui`; both git hooks; one owner per concern, asserted) |
| ADR-SWIFT-S12-release-procedure.md | The release procedure (the repo's own release, not the app's: tag, landing branch, who pushes, done) |

### The lane's own ADRs

| ADR | Topic |
|-----|-------|
<!-- One row for each ADR-<LANE>-00x. -->

### Relationships

- **ADR-SWIFT-S01 is the structural spine.** S03 (feature internals), S06 (service seam), and S05 (wiring) each elaborate one seam of the S01 layout; S10 owns its `Build Configs/` layer.
- **ADR-SWIFT-S02 sets the stack** (Swift 6, AppKit+SwiftUI, strict concurrency) that S01's layout and S03's boundary assume.
- **ADR-SWIFT-S07 is the boundary S03 organizes around** — S03 is *where the folders go*, S07 is *what the compiler enforces across them*.
- **ADR-SWIFT-S06 and S05 are two halves of one seam**: S06 defines the contract, S05 decides who constructs and injects it. S09 rule 1 lives at the same boundary (translate framework errors there).
- **ADR-SWIFT-S10 ships what S01/S02 build** - it delivers the artifact and owns version identity; it does not re-decide the stack.
- **ADR-SWIFT-S08 is the installed footprint**, the counterpart to S01's repository footprint. Its `SettingsService` facade is an S06 contract, injected per S05 rule 9.
- **ADR-SWIFT-S11 decides when every gate runs**, and is the counterpart to the QA checklist (which owns the `verify:` command) and the `Makefile` (which owns the command). It defers the release tier to S10 and the compiler posture to S02.
- **ADR-SWIFT-S09 spans the whole structure** - translation at the S06 seam, classification in S03 features, surfacing per the UX gate.

## Naming

- **ADR-SWIFT-S0x** - STARTER ADR. Portable across Swift / macOS app projects. Changing one is a template-level decision, and diverging from the shipped text means your copy has forked from the template.
- **ADR-<LANE>-00x** — the lane's own decision, never named after the starter.

## Creating a new ADR

1. A new ADR is the lane's own: take the next number of `ADR-<LANE>-`. Its numbers are separate from the STARTER ADRs'.
2. Use [`template.md`](template.md).
3. Create an ADR when the decision **affects multiple features or is hard to reverse**. Record the decision and its *why*; link the feature / working notes that drove it.
4. **Cross-reference** related ADRs in the Relationships section.
5. **After landing:** add a row to the lane's own table in the Index and update Relationships. Don't list an ADR file that doesn't exist (**no dangling pointers**).
6. **A STARTER ADR is not edited.** When the lane decides otherwise, write its own ADR and name in it the STARTER ADR it departs from.
