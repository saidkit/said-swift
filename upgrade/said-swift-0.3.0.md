# Upgrade playbook said-swift-0.3.0 -- the process as an imported file, and the logic tier

- rollout: said-swift-0.3.0
- plugin: said >=0.26.0
- from: said-swift@0.2.0
- to: said-swift@0.3.0
- after: none

One ordered pass that brings a lane built from this starter onto said-swift 0.3.0. Release 0.3.0 does two things:
- **The process moves out of `CLAUDE.md`** into `docs/process-said.md`, imported from a new `## Process` section (`ADR-SWIFT-S01` § The process is a file the instructions import). A lane can then switch the process off or run another one by changing one line.
- **The stack gains what a test-first process needs:** a logic package with a test tier that runs in seconds (`ADR-SWIFT-S01` rule 10, `ADR-SWIFT-S11` rule 1a), isolation of automated runs (`ADR-SWIFT-S08` rule 11), a declared signal channel (`ADR-SWIFT-S09` rule 7a), test-writing rules in `docs/conventions.md`, and a `## Hard constraints` section in the project part of `CLAUDE.md`.

Every step checks before it edits, so a step already done is a no-op. The source of every copied text is the starter at its 0.3.0 release commit, never a later one. **No engine edit, no new skill, no commit unless the project's owner asks.**

## Preconditions

- **Engine floor:** `said` 0.26.0 or later, as for 0.2.0. No said skill reads `## Process`; the engine's scripts keep reading `## Lane` and `## Earned rules` in `CLAUDE.md`, which stay there.
- **The source:** a checkout of the 0.3.0 release commit of the starter, in any folder. Below it is `R`. The steps copy from it and the checks may compare with it.
- **The steps change files of the project, never a plugin.** A step that edits a file the owner keeps by hand (`CLAUDE.md`, `docs/conventions.md`, the `Makefile`) proposes the exact lines, and the owner says yes per diff.
- **Bash:** the blocks below are bash (in zsh, run `bash` first). They only read: they write nothing, call no model and use no network. `T` is the lane root, the directory holding the `CLAUDE.md` with the `## Lane` block. Each block prints what it found and exits 0 only when its step is done.

## Order (each step presupposes the prior)

The ADR copies come first: they state the rules the later steps apply. The process split comes before the stack additions, because it edits the same `CLAUDE.md` sections they add lines to. The logic package comes before the commands that run it. The stamp goes last: a stamp set before the other steps claims a walk that has not happened.

## Step 1 -- Re-propagate S01, S08, S09 and S11

Replace the lane's copies of `ADR-SWIFT-S01`, `-S08`, `-S09` and `-S11` with the starter's 0.3.0 files from `R`, each body verbatim. A lane that amended one of them in a project ADR keeps that project ADR and re-reads it against the new text; a conflict is the owner's call. Check with C1.

## Step 2 -- The process moves to `docs/process-said.md`

1. **Write `docs/process-said.md`** from `R`'s file. Its first part, "The process in brief", is copied as it stands. Its sections below that hold the lines this step moves; where the lane changed one of them, the lane's wording moves, not `R`'s.
2. **Move these lines out of `CLAUDE.md`**, whole, into `docs/process-said.md` (the manifest; C2 reads the same list):
   - the sentence "Single-lane work is `said!`; `flow!` is for a feature spanning …" (or with the macros' later names, `said!!` and `flow!!`) in the `## Lane` prose;
   - the rows "Feature spec template" and "Editing a specific feature" of Implementation References;
   - the lines "Feature development →" and "New feature →" of Context Loading Strategy;
   - the row "Feature specs" of Navigation Map;
   - the whole `## Workflow Process` section (the per-change loop);
   - the whole `## SAID workflow` section;
   - the line "**Commit Policy**: NEVER commit without explicit user request" of Claude Code Reminders;
   - the whole `## Task Log Rules` section;
   - the line "- [ ] Feature / task log updated" of Quality Gates.
3. **Add the `## Process` section** after `## Earned rules` and before the project part, as in `R`'s `CLAUDE.md`: the sentence naming the process, then the one live line `@docs/process-said.md`. An existing lane has run SAID, so it keeps it switched on.
4. **Mark the File Structure tree** as `R` does: `process-said.md` listed, `features/` marked as the SAID process's, `working/<id>/` as the process's working folder.

Propose the `CLAUDE.md` diff to the owner as one diff. Check with C2. Optional, needs a signed-in `claude`: `sh upgrade/import-off-check.sh` from `R` prints `live: expanded`, `span: not-expanded`, `html: not-expanded` on the lane's Claude Code.

## Step 3 -- The logic package and `make unit`

1. **The package.** Add `<Product>Core/` as in `R`'s `stencils/MyAppCore/`, renamed for the lane's product: `Package.swift`, `Sources/<Product>Core/`, `Tests/<Product>CoreTests/` with at least one Swift Testing test. The app target depends on its library product through the Xcode project (`R`'s `stencils/MyApp.xcodeproj/project.pbxproj` shows the package reference and the product dependency).
2. **The commands.** Add `R`'s `unit` and `unit-one` targets to the `Makefile`, with their seam variables, and the package's folders to `.swiftlint.yml` `included:` and the format paths. Add the two command lines to `CLAUDE.md` Development Commands.
3. **The build settings.** Add `R`'s `ONLY_ACTIVE_ARCH[config=Debug] = YES` line, with its comment, to the lane's `Build Configs/Project-Base.xcconfig`: without it a Debug build is universal while the package builds for the active architecture only, and the build fails with `Unable to resolve module dependency: '<Product>Core'` once the app imports the package. Add `.build/` to `.gitignore`, so the package's build folder is never committed.
4. **The move of existing logic is work for the lane, not for this playbook.** This step creates the package and the tier; which models, parsers and rules move into it, and when, is the owner's plan. List the candidates as backlog entries if the owner wants them.

Check with C3.

## Step 4 -- Isolation, signals, test rules and hard constraints

1. **Isolation (S08 rule 11).** Add `R`'s data-root resolver and its tests to `<Product>Core/`, renamed, and have the composition root use it. A lane with its own resolver keeps it and checks it against rule 11.
2. **Signals (S09 rule 7a).** Nothing to add unless the lane's tools read the app's output; if they do, the owner lists those lines as the lane's signal contract.
3. **Test rules.** Copy `R`'s `docs/conventions.md` § Testing subsections "Where a test goes (the tiers)" and "Rules for writing a test", and the `<Product>Core/` lines of § Project structure.
4. **Hard constraints.** Add `## Hard constraints` to the project part of `CLAUDE.md`, as in `R`, empty or with the owner's standing directives.

Check with C4.

## Step 5 -- Stamp the lane

Set by hand, last, after the walk: `SAID.starter: said-swift@0.3.0` in the `## Lane` block, proposed to the owner as a diff, never written by this step. Check with C5.

## Verify

**C1 -- the four ADR copies.** Expect `S01 copy: ok`, `S08 copy: ok`, `S09 copy: ok`, `S11 copy: ok`.

```bash
T="${T:-.}"; N=0
pick() { ls "$T"/docs/adr/ADR-*-"$1"-*.md 2>/dev/null | head -n 1; }
chk() { f="$(pick "$1")"; if [ -n "$f" ] && grep -qF "$2" "$f"; then echo "$1 copy: ok"; else echo "$1 copy: not 0.3.0 (${f:-absent})"; N=$((N+1)); fi; }
chk S01 "## The process is a file the instructions import"
chk S08 "An automated run never touches the user's store or defaults"
chk S09 "A line a tool reads is a declared signal"
chk S11 "Tests are tiered by target, not only gates by tool"
exit $N
```

**C2 -- the process split.** Expect every moved line `out of CLAUDE.md` and `in process-said.md`, `process section: ok`, `live imports: 1`.

```bash
T="${T:-.}"; N=0; C="$T/CLAUDE.md"; P="$T/docs/process-said.md"
[ -f "$P" ] || { echo "docs/process-said.md: absent"; exit 1; }
while IFS= read -r m; do
  [ -z "$m" ] && continue
  if grep -qF -- "$m" "$C"; then echo "still in CLAUDE.md: $m"; N=$((N+1)); else echo "out of CLAUDE.md: $m"; fi
  if grep -qF -- "$m" "$P"; then echo "in process-said.md: $m"; else echo "missing from process-said.md: $m"; N=$((N+1)); fi
done <<'MOVED'
Single-lane work is `said!
| Feature spec template |
| Editing a specific feature |
- Feature development →
- New feature →
| Feature specs |
## Workflow Process
## SAID workflow
**Commit Policy**
## Task Log Rules
- [ ] Feature / task log updated
MOVED
er=$(grep -n '^## Earned rules' "$C" | head -1 | cut -d: -f1); pr=$(grep -n '^## Process$' "$C" | head -1 | cut -d: -f1)
if [ -n "$pr" ] && [ -n "$er" ] && [ "$pr" -gt "$er" ]; then echo "process section: ok"; else echo "process section: absent or above Earned rules"; N=$((N+1)); fi
L=$(grep -cE '^@docs/process-[a-z0-9-]+\.md[[:space:]]*$' "$C"); echo "live imports: $L"; [ "$L" -le 1 ] || N=$((N+1))
exit $N
```

**C3 -- the logic tier.** Expect `package: ok`, `make unit: ok`, `make unit-one: ok`, `debug arch: ok`, `gitignore .build: ok`.

```bash
T="${T:-.}"; N=0
pkg=$(ls -d "$T"/*Core/Package.swift 2>/dev/null | head -n 1)
if [ -n "$pkg" ]; then echo "package: ok ($pkg)"; else echo "package: absent"; N=$((N+1)); fi
for t in unit unit-one; do
  if grep -qE "^$t:" "$T/Makefile"; then echo "make $t: ok"; else echo "make $t: absent"; N=$((N+1)); fi
done
xc=$(ls "$T"/*/"Build Configs"/Project-Base.xcconfig 2>/dev/null | head -n 1)
if [ -n "$xc" ] && grep -qE '^ONLY_ACTIVE_ARCH\[config=Debug\][[:space:]]*=[[:space:]]*YES' "$xc"; then echo "debug arch: ok"; else echo "debug arch: absent (${xc:-no Project-Base.xcconfig})"; N=$((N+1)); fi
if grep -qE '^/?\.build/?$' "$T/.gitignore" 2>/dev/null; then echo "gitignore .build: ok"; else echo "gitignore .build: absent"; N=$((N+1)); fi
exit $N
```

Then, once, by hand and outside these read-only blocks: `make unit` runs the package's tests and passes, and the app still builds (`make build`).

**C4 -- test rules and hard constraints.** Expect `conventions tiers: ok`, `conventions rules: ok`, `hard constraints: ok`.

```bash
T="${T:-.}"; N=0
grep -qF "### Where a test goes (the tiers)" "$T/docs/conventions.md" && echo "conventions tiers: ok" || { echo "conventions tiers: absent"; N=$((N+1)); }
grep -qF "### Rules for writing a test" "$T/docs/conventions.md" && echo "conventions rules: ok" || { echo "conventions rules: absent"; N=$((N+1)); }
grep -q '^## Hard constraints' "$T/CLAUDE.md" && echo "hard constraints: ok" || { echo "hard constraints: absent"; N=$((N+1)); }
exit $N
```

**C5 -- the stamp.** Expect `SAID.starter: said-swift@0.3.0`.

```bash
T="${T:-.}"
grep -nE 'SAID\.starter:[[:space:]]*said-swift@0\.3\.0' "$T/CLAUDE.md" || { echo "stamp: not 0.3.0"; exit 1; }
```
