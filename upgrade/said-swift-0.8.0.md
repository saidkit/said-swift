# Upgrade playbook said-swift-0.8.0 -- features and views in a package, tested without starting the app

- rollout: said-swift-0.8.0
- plugin: said >=1.6.0
- from: said-swift@0.7.0
- to: said-swift@0.8.0
- after: said-swift-0.7.0

This brings a lane stamped 0.7.0 onto said-swift 0.8.0. The project gets a second local package, `<App>UI/`, beside `<App>Core/`: features, views and framework seams live there, and `make unit-ui` tests them in seconds without starting the app. `make ci` now runs the tests of both packages; until 0.7.0 it ran neither. One commit.

**What this playbook does not do.** It does not move the features the project already has. That is the project's own work, one feature at a time (Step 5); the lane is on 0.8.0 before it is finished.

## Preconditions

All of these hold, else the walk waits:

1. **The owner's word** for this project. Each change of `CLAUDE.md` or an ADR is shown as exact lines and waits for a yes.
2. **The plugin first:** said 1.6.0 or later is installed.
3. **The stamp** of the lane reads `SAID.starter: said-swift@0.7.0`. A lane stamped lower, or not stamped, walks the earlier playbooks first.
4. **No feature is in work,** and no branch is open that will be merged. The 0.7.0 walk is merged first, or this walk's branch starts from its branch.
5. **A clean tree:** `git status --porcelain --untracked-files=no` prints nothing.
6. **Green checks:** the lane's `SAID.commands:` passes, and so does `make unit`. Run it by hand: `make ci` of 0.7.0 did not, so a red may have gone unseen. From 0.8.0 on, `make ci` needs the tests of both packages green. A red is fixed before the upgrade. `make ci` starts the app as the test host; ask the owner before you run it. Without a yes, run `make pre-commit unit build` in its place and write down that the app's tests did not run. Write down the result of each check and the number of tests.
7. **The logic package** `<App>Core/` is there. A lane without it walks playbook 0.3.0 for it first.
8. **The names are free:** the lane has no folder `<App>UI/`, and no module `<App>UI` or `<App>ViewTests`. If it has one, stop and ask the owner.
9. **Xcode 26 or later** (Swift 6.2), on the Mac (`xcodebuild -version`) and in the CI.
10. **The source:** a clean checkout of the 0.8.0 release commit of the starter, in any folder, with its tags. Below it is `R`.

Run the blocks in one bash shell (in zsh, run `bash` first), from the lane's root.

## Start

Set `A` to the app's name and `R` to the starter's checkout, then paste the block. A new shell needs it again.

```bash
: "${A:?set A to the app name first, for example A=Acme}"
: "${R:?set R to the checkout of the starter first}"
T="${T:-.}"      # the lane's root
git -C "$R" rev-parse --verify -q said-swift-v0.7.0 >/dev/null || echo "R has no tag said-swift-v0.7.0"

# take <n> <file of the starter>... : apply what the starter changed in that file since 0.7.0, with the
# app's name in place of MyApp. n is 1 for a file at the starter's root, 2 for one under stencils/.
take() {
  local n="$1" f top pre; shift
  top="$(git -C "$T" rev-parse --show-toplevel)"; pre="$(git -C "$T" rev-parse --show-prefix)"
  for f in "$@"; do
    if git -C "$R" diff --no-ext-diff --no-color --src-prefix=a/ --dst-prefix=b/ said-swift-v0.7.0 -- "$f" \
         | sed "s/MyApp/$A/g" | git -C "$top" apply -p"$n" ${pre:+--directory="$pre"} 2>/dev/null
    then echo "taken: $f"; else echo "by hand: $f"; fi
  done
}
```

`take` changes a file only when the whole change fits. `by hand: <file>` means the project changed that file where the starter did too, or the change is in already: read `git -C "$R" diff said-swift-v0.7.0 -- "<file>"` and make the same change, keeping what is the project's own.

```bash
git switch -c chore/said-swift-0.8.0
```

## Step 1 -- The package

Copy the view package and rename `MyApp` to the app's name in file names, folder names and contents:

```bash
(
[ ! -e "$T/${A}UI" ] || { echo "${A}UI exists: stop and ask the owner"; exit 1; }
cp -R "$R/stencils/MyAppUI" "$T/${A}UI"
find "$T/${A}UI" -mindepth 1 -depth -name '*MyApp*' | while read -r p; do
  mv "$p" "$(dirname "$p")/$(basename "$p" | sed "s/MyApp/$A/g")"
done
find "$T/${A}UI" -type f -print0 | xargs -0 sed -i '' -e "s/MyApp/$A/g"
)
```

- In `<App>UI/Package.swift`, `platforms:` matches `MACOSX_DEPLOYMENT_TARGET`, and the settings match the concurrency posture in `Project-Base.xcconfig`. Below macOS 14 the sample does not compile (`@Observable`): write the first real view and its test in its place.
- `Features/Welcome/` is a sample. It stays until the first real feature with a test is in the package; an empty test target fails `make unit-ui`.
- The sample window in the starter's `AppDelegate.swift` is a placeholder. No project needs to take it, one with no window of its own (a menu-bar app, say) included: nothing else refers to it.

Check with C1.

## Step 2 -- The project links it

```bash
take 2 stencils/MyApp.xcodeproj/project.pbxproj
```

On `by hand`: in Xcode, *File, Add Package Dependencies, Add Local*, choose `<App>UI`, and add the library `<App>UI` to the app target. Then run `make build`. Check with C2.

## Step 3 -- The commands and the CI runner

```bash
take 1 Makefile .swiftlint.yml .github/workflows/ci.yml
take 2 "stencils/MyApp/Build Configs/Project-Base.xcconfig"
```

What the change holds, for a file taken by hand:

- `Makefile`: the `UI_` names in the seam, `FORMAT_PATHS`, the `view package` line and the lint scope of `doctor`, `guard-ui`, `unit-ui`, `unit-ui-one`, `one_test` (which `unit-one` now uses too), `ci`, `clean`, `.PHONY`. The project's own changes stay.
- `.swiftlint.yml`: `<App>UI/Sources/<App>UI` and `<App>UI/Tests/<App>ViewTests` under `included:`.
- `.github/workflows/ci.yml`: **the runner changes to `macos-26`.** The default Xcode of `macos-15` cannot build the view package. The same holds for every other workflow that builds or tests the app (`make build`, `make test`, `make ci`, `make unit-ui`, `xcodebuild`), and for every other CI the project has. A step that pins an older Xcode is changed too. A lane in a subfolder changes the workflows at the repository's root by hand.
- `Project-Base.xcconfig`: a comment only.

Run `make doctor`: `view package` says present, `lint scope` says OK. Then run `make unit-ui`. Check with C3.

## Step 4 -- The documents

Show the owner the changes of `CLAUDE.md` and of the ADRs, with the app's name in them, and wait for the yes:

```bash
git -C "$R" diff said-swift-v0.7.0 -- CLAUDE.md docs/adr | sed -e "s/<Product>/$A/g" -e "s/MyApp/$A/g"
```

Then take the documents:

```bash
take 1 docs/adr/ADR-SWIFT-S01-repository-structure.md docs/adr/ADR-SWIFT-S03-feature-structure.md \
       docs/adr/ADR-SWIFT-S05-dependency-injection.md docs/adr/ADR-SWIFT-S06-pure-service-modules.md docs/adr/ADR-SWIFT-S07-concurrency-and-main-thread.md \
       docs/adr/ADR-SWIFT-S11-quality-gates.md docs/adr/README.md docs/conventions.md \
       docs/qa/feature-qa-checklist.md docs/ux/feature-ux-rules.md docs/vision.md
```

`take` leaves `<Product>` in them as it is. They hold: S01 rule 11 and the layout; S03, S05 and S06, what is `public` when the shell calls a feature or builds a service; S07 one more sentence, that the view package is app code; S11 rule 1b; the rows of the index; where a view test goes and how it is written; `R-GATE-TEST` with all three test commands; the words on the full gate.

Change `CLAUDE.md` by hand; the project's own sections stay. **`scripts/bootstrap.sh` does not fill the `<Product>` placeholders in `CLAUDE.md`,** so they may still stand there: write the app's name for `<Product>` in the lines below and in `SAID.mounts:`. Other placeholders are the project's own.

- `SAID.mounts:` names all three code folders, `[<App>/, <App>Core/, <App>UI/]`, beside any other the lane has. With only `<App>/`, a change in a package does not make a feature's gate record out of date. **The new line makes every existing gate record read as out of date, once;** so does the new stamp.
- `## Project Overview`: the `**Architecture**` line.
- `## Context Loading Strategy`, item 3: the lines "Feature work" and "Framework seam".
- `## Navigation Map`: the rows "Feature modules", "Framework seams" and "Shared UI", and the new row "Logic".
- `## Development Commands`: `make unit-ui`, `make unit-ui-one`, the `make ci` line. `## Core Principles`: "Test Everything".

Until Step 5 is finished, those two maps name both places. Write the line so, and the other lines and rows the same way: ``Feature work → `<App>UI/Sources/<App>UI/Features/<Name>/`; not moved yet: `<App>/Features/<Name>/` ``.

If the project's `README.md` came from the starter, make every change of it there, the command list and the table of ADRs: `git -C "$R" diff said-swift-v0.7.0 -- README.md`. A README of its own that lists the commands gets `make unit-ui` and the new `make ci` line. Check with C4.

## Step 5 -- The features the project has

Later, not checked here, and not a condition of the stamp. Plan it as tasks of the project:

1. A new feature is built in `<App>UI/` from today.
2. An existing feature moves when the project next changes it, or as its own task. Shared code moves first: `Core/Support/`, then the services, then `UI/`, then the features one by one.
3. A move changes places and access levels only, never behaviour. What the shell calls becomes `public`; the rest stays `internal`.
4. The feature's tests move with it to `<App>UI/Tests/<App>ViewTests/`. Those that need the assembled app stay in `<App>Tests/`. The test target is main-actor by default, so an `XCTestCase` subclass is marked `nonisolated` there; a Swift Testing suite needs nothing.
5. Look before the move for what a package changes: `Bundle.main` (a package's own resources are in `Bundle.module`), asset and string catalogs, `NSApp.delegate`, and a type name used by a nib or a saved archive, which holds the module's name.

## Step 6 -- Stamp and commit

1. Run `make pre-commit unit unit-ui build`. Then, on the owner's yes (it starts the app), `make ci`. Without a yes, those four stand in its place: write in the commit message that `make ci` and the app's tests did not run.
2. Set by hand: `SAID.starter: said-swift@0.8.0` in the `## Lane` block, proposed to the owner as a diff.
3. Run the checks C1 to C5 below.
4. Commit once, by the project's commit rule. `git status` shows `<App>UI/` as new; its `.build/` and `.swiftpm/` are not committed.

Merge and push are the owner's word.

## Way back

- **Before the merge:** drop the branch. Before the commit, restore the changed files and remove the new folder `<App>UI/` first.
- **After the merge:** `git revert` of the one commit. This is clean only until the first feature is built in or moved into `<App>UI/`.

Either way the ignored folders `<App>UI/.build` and `<App>UI/.swiftpm` can stay on disk; remove `<App>UI/` before another try.

## Verify

Read-only, after the Start block. Each block runs in its own shell, so a red one does not close yours; it exits 0 only when its step is done.

**C1 -- the package.** Expect `package: ok`.

```bash
(
T="${T:-.}"; : "${A:?set A to the app name}"
[ -f "$T/${A}UI/Package.swift" ] || { echo "package: ${A}UI/Package.swift absent"; exit 1; }
case "$A" in *MyApp*) own="$A" ;; *) own=" no such name " ;; esac
left="$(grep -rl --include='*.swift' --exclude-dir=.build 'MyApp' "$T/${A}UI" | while IFS= read -r f; do sed "s/$own//g" "$f" | grep -q 'MyApp' && echo "$f"; done)"
[ -z "$left" ] || { echo "$left"; echo "package: the stencil's name is left"; exit 1; }
grep -q 'defaultIsolation' "$T/${A}UI/Package.swift" || { echo "package: no concurrency posture"; exit 1; }
grep -q "\.\./${A}Core" "$T/${A}UI/Package.swift" || { echo "package: no dependency on ${A}Core"; exit 1; }
find "$T/${A}UI/Tests/${A}ViewTests" -name '*.swift' 2>/dev/null | xargs grep -lE '@Test|XCTestCase' 2>/dev/null | grep -q . || { echo "package: no test"; exit 1; }
echo "package: ok"
)
```

**C2 -- the project links it.** Expect `link: ok`.

```bash
(
T="${T:-.}"; : "${A:?set A to the app name}"
P="$T/$A.xcodeproj/project.pbxproj"
grep -qE "relativePath = \"?${A}UI\"?;" "$P" || { echo "link: the project has no local package ${A}UI"; exit 1; }
grep -qE "productName = \"?${A}UI\"?;" "$P" || { echo "link: no target depends on the product ${A}UI"; exit 1; }
grep -qE "${A}UI in Frameworks" "$P" || { echo "link: ${A}UI is not linked"; exit 1; }
echo "link: ok"
)
```

**C3 -- the commands and the CI runner.** Expect `commands: ok`. It reads each workflow file whole: a file that builds or tests the app and also has a job on an older runner is red, even when that job only lints; move the job to its own file or to `macos-26`. Check by eye what it does not read: a pinned Xcode, a build behind a script, any other CI.

```bash
(
T="${T:-.}"; : "${A:?set A to the app name}"
plan="$(make -C "$T" -n ci)" || { echo "commands: make -n ci fails"; exit 1; }
calls="$(echo "$plan" | awk '{ if (sub(/\\$/, "")) printf "%s ", $0; else print }' | grep -E '(^|[[:space:]])xcodebuild[[:space:]]')"
for v in build test; do
  echo "$calls" | grep -qE "[[:space:]]$v(-for-testing|-without-building)?([[:space:]]|$)" || { echo "commands: make ci does not $v the app"; exit 1; }
done
for p in "${A}Core" "${A}UI"; do
  echo "$plan" | grep -qE "swift test --package-path \"[^\"]*$p\"" || { echo "commands: make ci does not test $p"; exit 1; }
done
for p in "${A}UI/Sources/${A}UI" "${A}UI/Tests/${A}ViewTests"; do
  grep -qE "^  - $p\$" "$T/.swiftlint.yml" || { echo "commands: $p is not linted"; exit 1; }
  make -C "$T" -n format-check | grep -qF "$p" || { echo "commands: $p is not format-checked"; exit 1; }
done
for t in unit-one unit-ui-one; do
  make -C "$T" -n "$t" T=x 2>/dev/null | grep -q 'no test passed' || { echo "commands: make $t is absent, or passes when no test ran"; exit 1; }
done
make -C "$T" -n doctor | grep -q 'view package' || { echo "commands: make doctor does not know the view package"; exit 1; }
make -C "$T" -n clean | grep -q "${A}UI/\.build" || { echo "commands: make clean leaves ${A}UI/.build"; exit 1; }
top="$(git -C "$T" rev-parse --show-toplevel)"
for f in "$top"/.github/workflows/*.yml "$top"/.github/workflows/*.yaml; do
  [ -f "$f" ] || continue
  yml="$(grep -vE '^[[:space:]]*#' "$f")"
  echo "$yml" | grep -vE 'xcodebuild[[:space:]]+-(version|showsdks|license|runFirstLaunch)' \
    | grep -qE "(^|[^A-Za-z0-9_-])make([[:space:]]+[^#&|;[:space:]]+)*[[:space:]]+(ci|build|test|unit-ui|unit-ui-one)([^A-Za-z0-9_./=-]|$)|(^|[^A-Za-z0-9_-])xcodebuild([[:space:]]|$)|swift[[:space:]]+(build|test)[^#]*${A}UI" || continue
  if echo "$yml" | grep -qE 'macos-(1[0-9]|2[0-5])([^0-9]|$)'; then echo "commands: $f runs on a runner older than macos-26"; exit 1; fi
done
echo "commands: ok"
)
```

**C4 -- the documents.** Expect `docs: ok`.

```bash
(
T="${T:-.}"; : "${A:?set A to the app name}"
has() { grep -qE -- "$2" "$T"/$1 || { echo "docs: $1 $3"; exit 1; }; }
has 'docs/adr/ADR-SWIFT-S01-*.md' '^11\. ' "has no rule 11"
has 'docs/adr/ADR-SWIFT-S03-*.md' 'public static func make' "does not make the factory public"
has 'docs/adr/ADR-SWIFT-S05-*.md' 'public static func make' "does not make the factory public"
has 'docs/adr/ADR-SWIFT-S06-*.md' 'public nonisolated protocol' "does not make the contract public"
has 'docs/adr/ADR-SWIFT-S07-*.md' 'is app code, not a library' "does not say what the view package is"
has 'docs/adr/ADR-SWIFT-S11-*.md' '^1b\. ' "has no rule 1b"
has docs/adr/README.md 'unit-ui' "has the old rows"
has docs/conventions.md 'unit-ui' "does not name unit-ui"
has docs/qa/feature-qa-checklist.md 'unit-ui' "does not run the view tests"
has CLAUDE.md 'make unit-ui' "does not name make unit-ui"
has CLAUDE.md "(${A}|<Product>)UI/" "does not say where a view goes"
if grep -q 'no test needs a window' "$T/CLAUDE.md"; then echo "docs: CLAUDE.md still says that no test needs a window"; exit 1; fi
if grep -q 'No test needs `NSApplication`' "$T/docs/conventions.md"; then echo "docs: docs/conventions.md still says that no test needs a window"; exit 1; fi
m="$(grep -E '^- SAID\.mounts:' "$T/CLAUDE.md" | sed 's/^[^:]*://' | tr ',' '\n' | tr -d '][`"'"'"' \t')"
for p in "$A" "${A}Core" "${A}UI"; do
  echo "$m" | grep -qE "^([^<>]*/)?$p/?$" || { echo "docs: SAID.mounts does not name $p/"; exit 1; }
done
echo "docs: ok"
)
```

**C5 -- the stamp.** Expect the line with `SAID.starter: said-swift@0.8.0`.

```bash
(
T="${T:-.}"
grep -nE 'SAID\.starter:[[:space:]]*said-swift@0\.8\.0([^0-9]|$)' "$T/CLAUDE.md" || { echo "stamp: not 0.8.0"; exit 1; }
)
```
