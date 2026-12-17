# Upgrade playbook said-swift-0.4.0 -- the process rules, the commit policy, the release procedure, said 0.28.0

- rollout: said-swift-0.4.0
- plugin: said >=0.28.0
- from: said-swift@0.3.0
- to: said-swift@0.4.0
- after: said-swift-0.3.0

One ordered pass that brings a lane built from this starter onto said-swift 0.4.0. A lane stamped 0.3.0 walks this one playbook; a lane stamped below 0.3.0 walks the earlier playbooks first. Release 0.4.0 makes four changes:

- **The process file every SAID starter now ships.** `docs/process-said.md` is replaced whole: its own rules in a `## Process rules` section (`R-PROCESS-UNIT`, `R-PROCESS-DONE`, `R-PROCESS-COMMIT`), a per-change loop without the approval step, the phases named Scope, Act, Inspect, Debrief with `/said:review-feature` first in Inspect, and a `## Feature organization` section.
- **A new commit policy.** A task is committed to the feature branch when it closes green; `CLAUDE.md` names the policy in an `R-COMMIT-01` line the lane may rewrite.
- **The release procedure** (`ADR-SWIFT-S12`, new), named by an `R-RELEASE-01` line.
- **said 0.28.0.** The lane is stamped `said@0.28.0`; the phase names it needs live in the new process file.

The starter's own `CLAUDE.md` ships the import as a TODO comment; a lane keeps its live line. Every step checks before it edits, so a step already done is a no-op. The source of every copied text is the starter at its 0.4.0 release commit, never a later one. **Docs only: no engine edit, no new skill, no commit unless the project's owner asks.**

## Preconditions

- **Engine floor:** `said` 0.28.0 or later. No said skill reads `## Process`; the engine's scripts keep reading `## Lane` and `## Earned rules` in `CLAUDE.md`.
- **The source:** a checkout of the 0.4.0 release commit of the starter, in any folder. Below it is `R`; the steps copy from it and the checks may compare with it.
- **The steps change files of the project, never a plugin.** A step that edits a file the project's owner keeps by hand (the instructions file `CLAUDE.md`, an ADR) proposes the exact lines, and the owner says yes per diff.
- **Bash:** the blocks below are bash (in zsh, run `bash` first). They only read: they write nothing, call no model and use no network. `T` is the lane root, the directory holding the `CLAUDE.md` with the `## Lane` block. Each block prints what it found and exits 0 only when its step is done.

## Order (each step presupposes the prior)

The ADR copies first: they state the rules the next steps apply. The stamps go last: a stamp set before the other steps claims a walk that has not happened.

## Step 1 -- Re-propagate S01, add S12

1. Replace the lane's copy of `ADR-SWIFT-S01` with `R`'s 0.4.0 file, body verbatim, keeping any section the lane added of its own.
2. Copy `R`'s `docs/adr/ADR-SWIFT-S12-release-procedure.md`, body verbatim, and replace its `## This lane` section with the lane's own facts: its tag shape, its default branch, who pushes. The owner confirms them.
3. Add the S12 rows to `docs/adr/README.md` (Quick Reference and Index), as in `R`.

Check with C1.

## Step 2 -- The new process file

Replace `docs/process-said.md` with `R`'s file, whole. A lane that changed its copy carries its own changes into the new file by hand and shows them to the owner. What leaves with the old file: `## Orchestrators`, `## Commit policy`, "Before marking complete", `## Reading for feature work`, the numbered phases and the per-change loop's approval step. Check with C2.

With it, `docs/features/README.md` (the Authoring lines) and `docs/qa/feature-qa-checklist.md` (its header) drop the numbered phases, in `R`'s words.

## Step 3 -- The `CLAUDE.md` lines

Propose these to the owner as one diff, each as in `R`'s `CLAUDE.md`:

1. The `## Lane` prose: the paragraph "A **lane** is a tree that owns a full SAID cycle: ..." gives way to the one line "SAID lane definition. Every path below is relative to this lane's root."
2. `## File Structure` as a nested list in place of the box-drawing tree, with the `process-<id>.md` and `features/` lines.
3. Two Claude Code Reminders lines: "**Before starting a unit of work (feature, task)**, re-read the process rules ..." first in the list, and "**UI change**: run the app for a UI-affecting change" after the Quality Gates line (the old process's Test step held it).
4. The heading `## Earned rules` and the line under it, "Full context in linked ADR or files:"; the `R-RELEASE-01` and `R-COMMIT-01` lines, in that order, as the last lines of the section. A lane whose commit policy is not the process's writes its own `R-COMMIT-01` line instead, pointing to its own record.
5. The `## Process` section: its first line and the HTML comment on how to change the process or switch it off. `R`'s import line is the TODO comment `<!--TODO: @docs/process-<id>.md-->`; an existing lane has run SAID, so it keeps its live line `@docs/process-said.md`.
6. The comment of `## Hard constraints` in `R`'s wording, the lane's own example kept.

Check with C3.

## Step 4 -- Stamp the lane

Set by hand, last, after the walk: `SAID.version: said@0.28.0` and `SAID.starter: said-swift@0.4.0` in the `## Lane` block, proposed to the owner as a diff, never written by this step. Check with C4.

## Verify

**C1 -- the S01 copy and S12.** Expect `S01 copy: ok`, `S12 copy: ok`, `S12 indexed: ok`.

```bash
T="${T:-.}"; N=0
f=$(ls "$T"/docs/adr/ADR-*-S01-*.md 2>/dev/null | head -n 1)
if [ -n "$f" ] && grep -qF 'its own rules, in a `## Process rules` section' "$f" && ! grep -qF 'what waits for the operator' "$f"; then echo "S01 copy: ok"; else echo "S01 copy: not 0.4.0 (${f:-absent})"; N=$((N+1)); fi
s=$(ls "$T"/docs/adr/ADR-*-S12-release-procedure.md 2>/dev/null | head -n 1)
if [ -n "$s" ] && grep -q '^## This lane' "$s"; then echo "S12 copy: ok"; else echo "S12 copy: absent"; N=$((N+1)); fi
if grep -q 'S12-release-procedure' "$T/docs/adr/README.md" 2>/dev/null; then echo "S12 indexed: ok"; else echo "S12 indexed: no"; N=$((N+1)); fi
exit $N
```

**C2 -- the process file.** Expect `process rules: ok`, `feature organization: ok`, every old line `gone`.

```bash
T="${T:-.}"; N=0; P="$T/docs/process-said.md"
[ -f "$P" ] || { echo "docs/process-said.md: absent"; exit 1; }
for id in R-PROCESS-UNIT R-PROCESS-COMMIT R-PROCESS-DONE; do
  awk '/^## Process rules$/{f=1;next} /^## /{f=0} f' "$P" | grep -qE "^- \*\*$id\*\* - " || { echo "$id: absent from ## Process rules"; N=$((N+1)); }
done
[ "$N" -eq 0 ] && echo "process rules: ok"
grep -q '^## Feature organization$' "$P" && echo "feature organization: ok" || { echo "feature organization: absent"; N=$((N+1)); }
while IFS= read -r m; do
  if grep -qF -- "$m" "$P"; then echo "still in process-said.md: $m"; N=$((N+1)); else echo "gone: $m"; fi
done <<'OLD'
## Orchestrators
## Commit policy
## Reading for feature work
Phase 3
**Wait**
OLD
exit $N
```

**C3 -- the `CLAUDE.md` lines.** Expect every old line `removed from CLAUDE.md`, every new line `in CLAUDE.md`, `release line: ok (<path>)`, `commit line: ok (<path>)`, `process section: ok`, `live imports: 1` (`0` on the starter's own tree, which ships the TODO; a lane that has switched its process off on purpose reads `0` too, its choice).

```bash
T="${T:-.}"; N=0; C="$T/CLAUDE.md"
while IFS= read -r m; do
  if grep -qF -- "$m" "$C"; then echo "still in CLAUDE.md: $m"; N=$((N+1)); else echo "removed from CLAUDE.md: $m"; fi
done <<'REMOVED'
A **lane** is a tree
├──
## Earned rules (full context in the linked ADR)
REMOVED
while IFS= read -r m; do
  if grep -qF -- "$m" "$C"; then echo "in CLAUDE.md: $m"; else echo "missing from CLAUDE.md: $m"; N=$((N+1)); fi
done <<'NEW'
SAID lane definition. Every path below is relative to this lane's root.
`process-<id>.md` - the process this repo runs
**Before starting a unit of work (feature, task)**, re-read the process rules
**UI change**: run the app for a UI-affecting change
Full context in linked ADR or files:
NEW
r=$(grep -E '^- \*\*R-RELEASE-01\*\* .*(->|→) `?docs/adr/ADR-[A-Z]+-S12-release-procedure\.md`?$' "$C" | sed -E 's/.*(->|→) //; s/`//g')
if [ -n "$r" ] && [ -f "$T/$r" ]; then echo "release line: ok ($r)"; else echo "release line: absent or its file missing"; N=$((N+1)); fi
c=$(grep -E '^- \*\*R-COMMIT-01\*\* .*(->|→) ' "$C" | head -1 | sed -E 's/.*(->|→) //; s/`//g; s/#.*//; s/[[:space:]]*$//')
if [ -n "$c" ] && [ -f "$T/$c" ]; then echo "commit line: ok ($c)"; else echo "commit line: absent or its file missing"; N=$((N+1)); fi
er=$(grep -n '^## Earned rules' "$C" | head -1 | cut -d: -f1); pr=$(grep -n '^## Process$' "$C" | head -1 | cut -d: -f1)
if [ -n "$pr" ] && [ -n "$er" ] && [ "$pr" -gt "$er" ]; then echo "process section: ok"; else echo "process section: absent or above Earned rules"; N=$((N+1)); fi
L=$(grep -cE '^@docs/process-[a-z0-9-]+\.md[[:space:]]*$' "$C"); echo "live imports: $L"; [ "$L" -le 1 ] || N=$((N+1))
exit $N
```

**C4 -- the stamps.** Expect `SAID.version: said@0.28.0` and `SAID.starter: said-swift@0.4.0`.

```bash
T="${T:-.}"; N=0
grep -nE 'SAID\.version:[[:space:]]*said@0\.28\.0' "$T/CLAUDE.md" || { echo "version stamp: not said@0.28.0"; N=$((N+1)); }
grep -nE 'SAID\.starter:[[:space:]]*said-swift@0\.4\.0' "$T/CLAUDE.md" || { echo "starter stamp: not 0.4.0"; N=$((N+1)); }
exit $N
```
