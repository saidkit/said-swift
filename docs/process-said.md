# Process: said

This repo runs **said**: the `said:` plugin's skills drive each feature through Scope, Act, Inspect and Debrief over the `docs/` spine. This file is the repo's own (`ADR-SWIFT-S01` § The process is a file the instructions import): the starter ships it as the default, and the repo edits it, replaces it with another `docs/process-<id>.md`, or switches it off in `CLAUDE.md` § Process. No script reads this file; the engine's scripts read `## Lane` and `## Earned rules` in `CLAUDE.md`.

## The process in brief
- **Who runs it:** the `said:` skills (below), invoked by the operator or by `said!!` / `flow!!`.
- **Where the plan lives:** `docs/backlog.md` (written through `/said:backlog`) and each feature's task log `docs/features/<FEAT>-<NN>.tasks.md`.
- **The unit of work:** a task entry in the feature's task log; templates in `docs/features/` (`template.md`, `template-tasks.md`).
- **The path of a unit:** the SAID workflow and the per-change loop below.
- **Who commits:** the operator; a session commits only when asked (the commit policy below).
- **What waits for the operator:** the approval before coding in the per-change loop; every operator question a skill raises.
- **What closes a unit:** `/said:review-qa` and `/said:accept` passing, then the feature's `/said:debrief`.
- **Its own rules:** none beyond the lines below; earned rules stay in `CLAUDE.md` § Earned rules.
- **Precedence:** `CLAUDE.md` § Hard constraints, then § Earned rules, then this process's rules and the QA contract, then `docs/conventions.md` and rule files, then the plan, then the specs.

The sections below moved here unchanged from the starter's `CLAUDE.md` (said-swift 0.3.0).

## Orchestrators
Single-lane work is `said!`; `flow!` is for a feature spanning **two or more task logs**, which this project does not have.

## Workflow Process (the per-change loop)
1. **Analyze** — understand the task (load minimal context)
2. **Plan** — propose implementation (add relevant context)
3. **Wait** — get approval before coding
4. **Implement** — follow `docs/conventions.md`
5. **Test** — `make ci`; run the app for UI-affecting change
6. **Update** — update the feature / task log
7. **Commit** — save to branch (only when asked)

## SAID workflow — the `said:` plugin
This template is the **context spine** (`docs/conventions.md`, `docs/adr/`, `docs/features/`, `docs/working/`); the **`said:` plugin** drives the phases *over* that spine. Each command reads/writes a specific part of the context — invoke the phase you're in.

- **Triage** (find where a bug/behavior lives) → `/said:triage`
- **Phase 1 — Scope** → `/said:scope-refine` (from a handoff / current branch) or `/said:scope-grill` (ideate a thin idea) → writes `docs/working/<feature>/scope.md`
- **Phase 1.5 — Spec TOC** → `/said:uxtoc` (descriptive outline of a spec, for fast iteration)
- **Phase 2 — Architect** → `/said:architect` (`scope.md` → `docs/features/<FEAT>-<NN>.md` + `<FEAT>-<NN>.tasks.md`); `/said:add-task` to append a task discovered mid-flight
- **Phase 3 — Implement** → `/said:impl` (drive a task `Todo → Done` under TDD); `/said:review-ux` (per-surface UX gate for UI work)
- **Phase 3.5 — Verify** → `/said:review-qa` (quality gates + `### Fix` integrity) then `/said:accept` (acceptance-criteria contract)
- **Phase 4 — Debrief** → `/said:debrief` (feature retro; backport lessons into `docs/adr/` + `docs/conventions.md`)

The **Workflow Process** above is the lightweight per-change loop; the `said:` phases are the full feature lifecycle. Both land in the same spine.

## Commit policy
- **Commit Policy**: NEVER commit without explicit user request

## Task Log Rules (`<FEAT>-<NN>.tasks.md`)
**CRITICAL: Task logs are append-only historical records.** Authoring discipline + close-of-task review live in `docs/features/template-tasks.md` — canonical source. Read it before writing or closing any task entry.

Critical rules (full set in template-tasks.md):
- **NEVER overwrite or strip detail** from existing entries
- **New tasks get new IDs** appended at the end (no mid-task amendments)
- **`### Fix` = one verification line** + optional one-liners (spec edits) — never `**Files added:**` blocks; files are derivable from `git log --name-only`
- **When updating status**: change only the `Status:` line; add/update `### Fix`, optionally `### Deviations` and `### Gotchas`
- **When adding new tasks**: append new `## <FEAT>-<NN>` sections at the end. Never reorganize or renumber existing tasks.
- **Fix sections**: document what was actually done, including deviations, bugs found, and outcomes. This is the implementation record.

## Before marking complete (with the Quality Gates in `CLAUDE.md`)
- [ ] Feature / task log updated

## Reading for feature work
Implementation references:

| Creating / Changing… | Read First |
|---|---|
| Feature spec template | `docs/features/template.md` |
| Editing a specific feature | `docs/features/<FEAT>-<NN>.md` |

Context loading, by task type:
- Feature development → `docs/conventions.md` + `docs/features/<FEAT>-<NN>.md`
- New feature → `docs/conventions.md` + `ADR-SWIFT-S03` + `docs/features/template.md`

Navigation:

| Type | Location | Load When |
|---|---|---|
| Feature specs | `docs/features/<FEAT>-<NN>.md` | working on that feature |
