# Upgrade playbook said-swift-0.5.0 -- the short task and spec forms of said 1.0.0

- rollout: said-swift-0.5.0
- plugin: said >=1.0.0
- from: said-swift@0.4.3
- to: said-swift@0.5.0
- after: said-swift-0.4.2

One ordered pass that brings a lane built from this starter onto said-swift 0.5.0. A lane stamped 0.4.2 or 0.4.3 walks this one playbook; a lane stamped below 0.4.2 walks the earlier playbooks first. The release follows said 1.0.0: the templates, the process file, one ADR copy, and the pages that sent a UI check to `/said:review-ux`, which runs none here. No code, command or `SAID.reviewers:` value changes. Every step checks before it edits, so a step already done is a no-op. **Docs only: no engine edit, no new skill, no commit unless the project's owner asks.**

## Preconditions

- **said 1.0.0 first.** The lane has walked the said plugin's own playbook `said-1.0.0` (`upgrade/said-1.0.0.md` of the plugin's repository) up to its stamp `SAID.version: said@1.0.0`. It asks again the questions that open tasks wait on, removes Checkers the plugin no longer has and names the scripts of your own to mend. Where it replaces the two templates, use the files of step 2 below. The two playbooks meet in the templates: what one has done is a no-op in the other.
- **The source:** a checkout of the 0.5.0 release commit of the starter, in any folder. Below it is `R`; the steps copy from it.
- **The steps change files of the project, never a plugin.** A step that edits a file the project's owner keeps by hand (`CLAUDE.md`, an ADR, a rules page, a checklist) proposes the exact lines, and the owner says yes per diff.
- **Bash:** the blocks below are bash (in zsh, run `bash` first). They only read: they write nothing, call no model and use no network. `T` is the lane root, the directory holding the `CLAUDE.md` with the `## Lane` block. Each block prints what it found and exits 0 only when its step is done.

## Order (each step presupposes the prior)

The ADR copy first, then the forms, then the pages that speak of them. The stamp goes last: a stamp set before the other steps claims a walk that has not happened.

## Step 1 -- Re-propagate S04

Replace the body of the lane's copy of `ADR-SWIFT-S04` with `R`'s file, and keep any section the lane added. Two lines change: the Problem paragraph states the stamp rule in words, where it named a record that only the plugin's own repo holds, and the last line of the record names the lane's own stack and gate records (`ADR-SWIFT-S02` and `ADR-SWIFT-S11` in `R`). Check with C1.

## Step 2 -- The templates, the features page and the process file

1. **`docs/features/template.md` and `docs/features/template-tasks.md`:** bring to `R`'s text. The lane keeps its id shape (`<FEAT>-<NN>` in `R`), its surfaces and any section it added. The spec is Purpose, Non-goals, Sources and Requirements, each requirement with its acceptance lines. A task is an outcome title, Status, Covers, Why, Decisions and Acceptance, then `### Fix` and `### Notes` at its close; a held task carries its question with the options, and an answer lifts only the question it names. Specs and tasks already written stay as they are; they still read.
2. **`docs/features/README.md`:** the `/said:add-task` line shows `[bug] [lane=<LANE>]`; a priority does nothing any more.
3. **`docs/process-said.md`:** take `R`'s file whole. In it `/said:review-ux` runs once a feature, before `/said:review-qa`, and at a task's close only where the task asks for it. A lane that changed its copy carries its own lines over by hand and shows them to the owner. A lane that runs another process, its own `docs/process-<id>.md`, skips this item; C2 then reads `process: another`.

Optional: a lane whose `R-COMMIT-01` line points to a record of its own, and that wants a held task built before the owner's answer, names the form there: "A held task built ahead (`/said:impl <task-id> ahead`) is committed when its checks pass, and again at its close." Without it a held task is not built, as before.

Check with C2.

## Step 3 -- The checklists and the pages that name them

The said plugin runs no Checker on the UX checklist of a macOS app, though three pages said that `/said:review-ux` does. Bring these to `R`'s text:

1. **`docs/qa/feature-ux-checklist.md`,** the introduction: a person or the session checks the rules by hand. The rules do not change.
2. **`docs/conventions.md`,** the line on UI-touching tasks in the quality gates.
3. **`docs/ux/README.md`:** specs cite a UX file under Sources; a reviewer, not `/said:review-ux`, checks a surface against it.
4. **`docs/qa/feature-qa-checklist.md`:** the `id` field (no `Refs:` line), and the `/said:review-qa` line at the end: it runs `make ci` once a feature, and a rule outside `make ci` is run at the close of the task it applies to.

A lane that has a Checker block of its own for its UI in `docs/ux/feature-ux-rules.md` keeps its own wording in items 1 to 3; C3 then prints the line it kept, the owner's choice.

Check with C3.

## Step 4 -- Stamp the lane

Set by hand, last, after the walk: `SAID.starter: said-swift@0.5.0` in the `## Lane` block, proposed to the owner as a diff, never written by this step. `SAID.version:` was set by the plugin's own steps (Preconditions) and stays as the lane has it, said@1.0.0 or later. Check with C4, then run the lane's `SAID.commands:` line: it passes as it did before the walk, since no step touches code.

## Verify

**C1 -- the ADR copy.** Expect `S04 copy: ok`.

```bash
T="${T:-.}"
f=$(ls "$T"/docs/adr/ADR-*-S04-versions-and-upgrades.md 2>/dev/null | head -n 1)
if [ -n "$f" ] && grep -qF "a hand-set marker per release, a release history, marker not migration" "$f" && ! grep -qF "(the stamp rule: the marker, the release history" "$f"; then echo "S04 copy: ok"; else echo "S04 copy: not 0.5.0 (${f:-absent})"; exit 1; fi
```

**C2 -- the templates and the process.** Expect `spec template: ok`, `tasks template: ok`, `features page: ok`, `process: ok` (or `process: another`).

```bash
T="${T:-.}"; N=0; F="$T/docs/features"
if grep -q '^## Requirements' "$F/template.md" && grep -q '^## Purpose' "$F/template.md" && ! grep -qE '^## (What & Why|Acceptance Criteria|Definition of Done|Feature Tasks|Context to load)' "$F/template.md"; then echo "spec template: ok"; else echo "spec template: older form"; N=$((N+1)); fi
if grep -q '^### Why' "$F/template-tasks.md" && grep -qF '**Covers:**' "$F/template-tasks.md" && grep -qF -- '`- <id>-A: <option>`' "$F/template-tasks.md" && ! grep -qE '^### (Problem|Approach|Reading list)|^\*\*(Priority|Refs|Files):' "$F/template-tasks.md"; then echo "tasks template: ok"; else echo "tasks template: older form"; N=$((N+1)); fi
if grep -qF '[priority=' "$F/README.md"; then echo "features page: still names a priority"; N=$((N+1)); else echo "features page: ok"; fi
P="$T/docs/process-said.md"
if grep -qE '^@docs/process-' "$T/CLAUDE.md" && ! grep -qE '^@docs/process-said\.md' "$T/CLAUDE.md"; then echo "process: another"
elif grep -qF 'is committed when its checks pass, and again at its close' "$P" && grep -qF '/said:review-ux <feature-id>' "$P" && ! grep -qF 'Rules applied:' "$P"; then echo "process: ok"
else echo "process: not 0.5.0"; N=$((N+1)); fi
exit $N
```

**C3 -- the checklists and their pages.** Expect `UX by hand: ok`, `QA page: ok`.

```bash
T="${T:-.}"; N=0; D="$T/docs"
if grep -nF '/said:review-ux' "$D/conventions.md" "$D/qa/feature-ux-checklist.md" "$D/ux/README.md"; then echo "UX by hand: a page still names /said:review-ux"; N=$((N+1)); else echo "UX by hand: ok"; fi
if grep -nE '`Refs:` lines|reads this file at task close' "$D/qa/feature-qa-checklist.md"; then echo "QA page: older text"; N=$((N+1)); else echo "QA page: ok"; fi
exit $N
```

**C4 -- the stamp.** Expect `SAID.starter: said-swift@0.5.0`.

```bash
T="${T:-.}"
grep -nE '^- SAID\.starter:[[:space:]]*said-swift@0\.5\.0[[:space:]]*$' "$T/CLAUDE.md" || { echo "stamp: not 0.5.0"; exit 1; }
```
