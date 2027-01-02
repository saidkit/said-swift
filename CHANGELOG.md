# Changelog - said-swift

The releases of this Swift / AppKit macOS SAID starter, newest first. A cloned project records which release it is based on in its `## Lane` block (`SAID.starter:`); this file says what each release is. Versions follow [semver](https://semver.org/).

## said-swift@0.8.1 - 2027-01-02

Playbook: `upgrade/said-swift-0.8.1.md` (rollout `said-swift-0.8.1`). It needs said 1.6.0 or later. `make lint` may turn red after it: it then names Swift files that no gate has read until now.

- `scripts/swift-scope.sh` (new) and `Makefile`, fixed: `make lint`, and with it `make pre-commit` and `make ci`, fails on a Swift file that is not linted or not format-checked. Until now a second target, an extension or one more package passed both gates unread. `EXTRA_SOURCES` in the project seam names such folders.
- `.swiftlint.yml`: `stencils` is excluded, and a comment names `EXTRA_SOURCES`.
- `stencils/MyApp/Build Configs/MyApp-Release.xcconfig`, fixed: Release compiles the app target as one module. Until now it was compiled file by file, while the two packages were whole modules.
- `docs/qa/feature-qa-checklist.md`, `README.md`: what R-GATE-LINT checks, and where a new folder is named.
- `upgrade/said-swift-0.8.1.md` (new): the playbook for a lane on 0.8.0, checks C1 and C2.

## said-swift@0.8.0 - 2027-01-01

Playbook: `upgrade/said-swift-0.8.0.md` (rollout `said-swift-0.8.0`). It needs said 1.6.0 or later, and Swift 6.2 (Xcode 26) or later. Features a project already has do not have to move.

- `stencils/MyAppUI/` (new): the view package `<App>UI`, for features, views and framework seams, with one sample window and its tests, which click and press a key. The tests start no app and put nothing on screen. `scripts/bootstrap.sh` installs and renames it, `stencils/MyApp.xcodeproj` links it, and `stencils/MyApp/App/AppDelegate.swift` holds the sample window, made on first use. In the package, as in the app target, warnings are errors in Release.
- `Makefile`: `unit-ui` and `unit-ui-one T=<name>`, the view tier. `unit-one` and `unit-ui-one` fail unless a test passed. `doctor`, `clean`, the format paths and the lint scope know the package. The header and the `scan-deadcode` help line say what `install-hooks` wires and that the dead-code scan covers the app target only.
- `Makefile`, fixed: `make ci` runs the tests of both packages. Until now no gate ran the tests of `<App>Core`.
- `CLAUDE.md`, fixed: `SAID.mounts:` names all three code folders. Until now a change in `<App>Core/` left a feature's gate record current.
- `scripts/bootstrap.sh`, fixed: an app name that contains `MyApp` is no longer renamed twice, and `MyApp` itself is refused instead of stopping half done.
- `.github/workflows/ci.yml`: the runner is `macos-26`. The default Xcode of `macos-15` cannot build the view package.
- ADR-SWIFT-S01: the layout and rule 11, the view package. ADR-SWIFT-S11: rule 1b, the view tier. ADR-SWIFT-S07: the view package is app code, main-actor by default. ADR-SWIFT-S03, S05 and S06: the samples are `public` where the app target calls into the package. `docs/adr/README.md`: the rows of S01 and S11.
- `docs/conventions.md`: the project structure, where a view test goes and how it is written; the service, settings and dependency-injection samples are `public` across the package. `docs/qa/feature-qa-checklist.md`: R-GATE-TEST runs all three commands. `docs/ux/feature-ux-rules.md`: the words on the full gate.
- `CLAUDE.md`, `README.md`, `docs/vision.md`, `.swiftlint.yml`, `stencils/MyApp/Build Configs/Project-Base.xcconfig`: the new folder and commands.
- `upgrade/said-swift-0.8.0.md` (new): the playbook for a lane on 0.7.0, checks C1 to C5.

## said-swift@0.7.0 - 2026-12-31

Playbook: `upgrade/said-swift-0.7.0.md` (rollout `said-swift-0.7.0`). It needs said 1.6.0 or later. A lane whose own records carry the starter's name renames them; said 1.6.0 blocks it until then.

- `CLAUDE.md`: `SAID.adr-prefix: ADR-<LANE>-*`; the lines on where records lie name the two kinds apart.
- `docs/adr/README.md`, `docs/adr/template.md`: the starter's records (`ADR-SWIFT-S<NN>`) and the lane's own (`ADR-<LANE>-<NNN>`) are told apart.
- `docs/features/template.md`: `<LANE>` stands where the starter's name stood.
- `CLAUDE.md`: the surface UX checklist is checked by hand.
- `docs/features/template.md`: a requirement carries the line `Breaks when:`, with what a person sees when it does not hold. Said 1.4.6 and later write it.
- `README.md`, `docs/conventions.md`, `docs/vision.md`, ADR-SWIFT-S08: a decision of the project goes into the lane's own record.
- `stencils/`: the release build config names no team and no record in its comment.
- `upgrade/said-swift-0.7.0.md` (new): the walk that renames a project's own records, checks C1 to C6.

## said-swift@0.6.0 - 2026-12-29

Playbook: `upgrade/said-swift-0.6.0.md` (rollout `said-swift-0.6.0`). It needs said 1.3.0 or later.

- `docs/features/template.md` and `template-tasks.md`: a requirement has a full id, `REQ-<feature>-<NN>-<two to five words>`, where they showed `R1`. A feature opened under `R<n>` is finished under `R<n>`.
- `upgrade/said-swift-0.6.0.md` (new): the playbook for a lane on 0.5.1, checks C1 and C2.

## said-swift@0.5.1 - 2026-12-27

Upgrade an existing lane with `upgrade/said-swift-0.5.1.md` (read-only checks C1-C4; C1 runs the said plugin's setup check). It needs said 1.0.1 or later; walk the plugin's own playbook `said-1.0.1` first.

- `CLAUDE.md`: the comment under `## Process` no longer offers to switch the process off. The starter still ships the import as a TODO; a project replaces it with the live line at setup (`/said:setup --fix`). Until then `/said:setup` reports a BLOCKER, in a fresh copy of this starter too.
- `CLAUDE.md`: `SAID.version: said@1.0.1`.
- `README.md`: the Workflow section says that a project replaces the TODO at setup; it read as a choice.
- `README.md`: "After cloning" has a step that switches the process on.
- ADR-SWIFT-S01: `## Process` holds one live import line, no longer "at most one"; the item on switching the process off is now about the TODO the starter ships. Of the said skills only `/said:setup` checks the section; `/said:impl`, `/said:said` and `/said:debrief` read the commit rule there when `R-COMMIT-01` points to it, and commit nothing when no process is on.
- `upgrade/said-swift-0.5.1.md`: the playbook for a lane on 0.5.0, checks C1-C4. A lane that runs a process takes the changed words; a lane with no live import adds the line.
- The playbooks 0.3.0 and 0.4.0 stay as released. Where they say that a lane can switch its process off, or that no said skill reads `## Process`, this release replaces them.
- No `Makefile` target, script, lint rule or stencil changed.

## said-swift@0.5.0 - 2026-12-26

Upgrade an existing lane with `upgrade/said-swift-0.5.0.md` (read-only checks C1-C4, no engine script). Needs the said plugin 1.0.0 or later.

- `docs/features/template.md`: the short spec: Purpose, Non-goals, Sources, and Requirements, each with its acceptance lines; `**Surface:**` is written only where a feature differs from the lane's. The older sections are gone; the prompts on windows, states, keys, permissions, settings and entitlements are now hints under Requirements.
- `docs/features/template-tasks.md`: the short task: an outcome title, Status, Covers, Why, Decisions, Acceptance, then `### Fix` and `### Notes` at the close, and the `## Debrief close` footer. `Priority`, `Refs`, Problem, Approach, Reading list, Deviations, Gotchas, Out of scope and the summary table are gone; entries already written stay as they are. The platform-specific close notes stay. A task held on the operator's question carries the question with its options and may be built ahead; an answer lifts only the question it names. The close heading stands in a comment: a log copied from the template no longer shows as closed.
- `docs/features/README.md`: the `/said:add-task` line shows `[bug] [lane=<LANE>]`, with no priority.
- `docs/process-said.md`, the same file in every SAID starter: a closing task writes its own log entry, and the spec is made true at the debrief; a held task built ahead is committed when its checks pass and again at its close; tests may be written before or after the code, each able to fail; `/said:review-ux` runs once a feature, before `/said:review-qa`, and at a task's close only where the task asks for it; `/said:review-qa` runs the checklist rows that name a command; the debrief is short.
- `docs/qa/feature-ux-checklist.md`, `docs/conventions.md`, `docs/ux/README.md`: the UX checklist is checked by hand; the said plugin runs no Checker on it, though these pages said that `/said:review-ux` does. The rules do not change.
- `docs/qa/feature-qa-checklist.md`: `/said:review-qa` runs `make ci` once a feature; a rule outside `make ci` is run at the close of the task it applies to.
- `docs/adr/ADR-SWIFT-S04-versions-and-upgrades.md`: the stamp rule is stated in words, where it named a record that only the plugin's own repo holds.
- `CLAUDE.md`: `SAID.version:` is said@1.0.0.
- `upgrade/said-swift-0.5.0.md` (new): the playbook for a lane on 0.4.2 or 0.4.3, checks C1-C4.
- `upgrade/said-swift-0.3.0.md`, corrected: C2 finds the moved line under both names of the macro. What the steps ask is unchanged.

## said-swift@0.4.3 - 2026-12-17

No lane action.

- `upgrade/said-swift-0.4.0.md`: check C4 checks only the starter stamp; it no longer demands `SAID.version: said@0.28.0` exactly, which failed a lane already on a later said. Step 4 says `SAID.version:` stays as the lane has it.

## said-swift@0.4.2 - 2026-12-17

Upgrade an existing lane with `upgrade/said-swift-0.4.2.md` (read-only checks C1-C2, no engine script).

- `docs/conventions.md`: the line "**No commits without explicit user request.**" of the Never list is removed; it contradicted the process's rule `R-PROCESS-COMMIT`, which the `R-COMMIT-01` line of `CLAUDE.md` names. A lane removes its own copy of the line.
- `upgrade/said-swift-0.4.0.md`: check C3 also checks that the file the `R-COMMIT-01` line links exists, as it already did for `R-RELEASE-01`.
- `upgrade/said-swift-0.4.2.md`: the playbook for a lane on 0.4.0 or 0.4.1, checks C1-C2; C1 runs the same commit-line test, so a lane that walked 0.4.0 before this release gets it.

## said-swift@0.4.1 - 2026-12-15

No lane action.

- `upgrade/import-off-check.sh`: a failed `claude` call is a failure, not a pass: a live import is checked as a control, and the check exits non-zero when it does not expand or an off form does; it removes its temp files by name.

## said-swift@0.4.0 - 2026-12-15

Upgrade an existing lane with `upgrade/said-swift-0.4.0.md` (read-only checks C1-C4, no engine script).

- The `## Lane` block is stamped `said@0.28.0`.
- `docs/process-said.md` is the process every SAID starter now ships, the same file: its own rules in a `## Process rules` section (`R-PROCESS-UNIT`, the unit of work; `R-PROCESS-DONE`, before a task is marked complete its spec and task log are updated; `R-PROCESS-COMMIT`, the session commits each task to the feature branch when it closes green, the default branch moves only by a release); a per-change loop without the approval step; the phases named Scope, Act, Inspect, Debrief, `/said:review-ux` at each task's close and the Inspect gates (`/said:review-feature`, `/said:review-qa`, `/said:accept`) once every task is Done; a `## Feature organization` section. `## Orchestrators`, `## Commit policy`, "Before marking complete" and `## Reading for feature work` are gone.
- ADR-SWIFT-S12, the release procedure (new): the tag `said-swift-v<semver>`, the landing branch, who pushes, when a release is done, and the steps; `CLAUDE.md` names it in a new `R-RELEASE-01` line. The ADR index and the README list it.
- `CLAUDE.md`: `## Earned rules` names the commit policy in an `R-COMMIT-01` line that points to `R-PROCESS-COMMIT`; a project overrides the policy by rewriting that line. Reminders gain a line that re-reads the process rules before a unit of work, and "run the app for a UI-affecting change" (the old process's Test step held it). The `## Process` section ships its import as the TODO comment `<!--TODO: @docs/process-<id>.md-->` for the repo to fill. The `## Lane` prose is one line; `## File Structure` is a nested list in place of the box-drawing tree; the Earned rules heading and the Hard constraints comment are reworded.
- ADR-SWIFT-S01: a process file holds its own rules in a `## Process rules` section; it no longer lists what waits for the operator; the starter leaves the import line as a TODO.
- README: the process paragraph names the phases Scope, Act, Inspect, Debrief and the import left as a TODO.
- `docs/features/README.md` and `docs/qa/feature-qa-checklist.md`: Act's Architect step, Act and the Inspect hygiene gate in place of the numbered phases.
- `upgrade/said-swift-0.4.0.md`: the playbook for a lane on 0.3.0, checks C1-C4.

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
