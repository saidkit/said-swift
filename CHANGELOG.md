# Changelog - said-swift

The releases of this Swift / AppKit macOS SAID starter, newest first. A cloned project records which release it is based on in its `## Lane` block (`SAID.starter:`); this file says what each release is. Versions follow [semver](https://semver.org/).

## said-swift@0.3.0 - 2026-12-14

Upgrade an existing lane with `upgrade/said-swift-0.3.0.md` (read-only checks C1-C5, no engine script).

- **The process is a file the instructions import** (`ADR-SWIFT-S01`, new section): the SAID process lines move from `CLAUDE.md` to `docs/process-said.md`, imported by the one live line of a new `## Process` section after `## Earned rules`. Switching the process off or to another one is a one-line change. `upgrade/import-off-check.sh` checks that the off form is not expanded.
- **A logic package with its own test tier** (`ADR-SWIFT-S01` rule 10, `ADR-SWIFT-S11` rule 1a): `stencils/MyAppCore/`, a local Swift package with Swift Testing tests, free of AppKit, SwiftUI and Cocoa (`make core-boundary`); `make unit` and `make unit-one T=<name>` run it in seconds, and a filter that matches nothing fails.
- **Isolation of automated runs** (`ADR-SWIFT-S08` rule 11): `StoragePaths` resolves the data root and a separate `<bundle id>.automated` defaults suite from `<PRODUCT>_DATA`; a relative or empty value is rejected.
- **A declared signal channel** (`ADR-SWIFT-S09` rule 7a), test-writing rules in `docs/conventions.md` (the tiers, the rules for writing a test), and a `## Hard constraints` section in the project part of `CLAUDE.md`.
- `Project-Base.xcconfig` builds the active architecture only in Debug, so a Debug build links the arm64-only package; `make clean` also removes the package's `.build`.
- The README ADR table lists S01-S11.

## said-swift@0.2.0 - 2026-11-04

- The `## Lane` block is stamped `said@0.26.0`: the lane passes the said upgrade checks up to that release.
- The task template carries the operator-question hold: the `**Blocked-on question:**` field and the `## Lifted holds` section, lifted only by a recorded ruling.
- A `native-build` Checker in `docs/ux/feature-ux-rules.md` runs `make ci` as the lane's oracle, and the lane declares it in `SAID.reviewers:`.
- Earned rules carry `R-SWIFT-NN` ids and one link to their record each.

## said-swift@0.1.0 - 2026-11-03

Initial versioned release of the **said-swift** Swift 6 / AppKit macOS app starter.

- The `ADR-SWIFT-S01..S11` spine (repository structure, app stack, feature structure, versions and upgrades, dependency injection, pure service modules, concurrency and the main thread, settings and data storage, error handling and logging, build / signing / distribution, quality gates).
- The `docs/` context spine (conventions, ADRs, feature spec and task-log templates, QA and UX checklists) and the append-only task-log discipline.
- The keyed `## Lane` block (`SAID.surface: native`, `SAID.profile: code`, `SAID.commands: make ci`) and the tiered `make` gates (`pre-commit`, `ci`, `validate`, `tooling-check`).
