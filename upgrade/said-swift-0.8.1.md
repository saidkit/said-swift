# Upgrade playbook said-swift-0.8.1 -- a Swift file no gate reads turns the lint red, and Release builds the app as one module

- rollout: said-swift-0.8.1
- plugin: said >=1.6.0
- from: said-swift@0.8.0
- to: said-swift@0.8.1
- after: said-swift-0.8.0

The linter and the formatter read only the folders they are given. Until 0.8.0, Swift in any other folder (a second target, an extension, one more package) was never checked, and both gates were green. From 0.8.1 `make lint` names every such file and fails; so do `make pre-commit` and `make ci`, which run it. The Release build of the app target was compiled file by file, while the two packages were whole modules; now all three are. One short pass, one commit. No app code changes unless Step 2 brings in files that were never linted.

## Preconditions

1. **The owner's word** for this project.
2. **The stamp** of the lane reads `SAID.starter: said-swift@0.8.0`. A lane stamped lower walks the earlier playbooks first.
3. **A clean tree:** `git status --porcelain --untracked-files=no` prints nothing. `make pre-commit` is green.
4. **The source:** a clean checkout of the 0.8.1 release commit of the starter, in any folder, with its tags. Below it is `R`.

Run the blocks in one bash shell (in zsh, run `bash` first), from the lane's root.

## Start

```bash
: "${A:?set A to the app name first, for example A=Acme}"
: "${R:?set R to the checkout of the starter first}"
T="${T:-.}"      # the lane's root
git -C "$R" rev-parse --verify -q said-swift-v0.8.0 >/dev/null || echo "R has no tag said-swift-v0.8.0"

# take <n> <file of the starter>... : apply what the starter changed in that file since 0.8.0, with the
# app's name in place of MyApp. n is 1 for a file at the starter's root, 2 for one under stencils/.
take() {
  local n="$1" f top pre; shift
  top="$(git -C "$T" rev-parse --show-toplevel)"; pre="$(git -C "$T" rev-parse --show-prefix)"
  for f in "$@"; do
    if git -C "$R" diff --no-ext-diff --no-color --src-prefix=a/ --dst-prefix=b/ said-swift-v0.8.0 -- "$f" \
         | sed "s/MyApp/$A/g" | git -C "$top" apply -p"$n" ${pre:+--directory="$pre"} 2>/dev/null
    then echo "taken: $f"; else echo "by hand: $f"; fi
  done
}
git switch -c chore/said-swift-0.8.1
```

`by hand: <file>` means the project changed that file where the starter did too, or the change is in already: read `git -C "$R" diff said-swift-v0.8.0 -- "<file>"` and make the same change, keeping what is the project's own.

## Step 1 -- The check

```bash
take 1 scripts/swift-scope.sh Makefile .swiftlint.yml docs/qa/feature-qa-checklist.md README.md
take 2 "stencils/MyApp/Build Configs/MyApp-Release.xcconfig"
```

What the change holds, for a file taken by hand:

- `scripts/swift-scope.sh`: new; copy it, and keep it executable.
- `Makefile`: `EXTRA_SOURCES` in the seam and at the end of `FORMAT_PATHS`, the target `guard-scope`, `lint: guard-scope`, `.PHONY`. A `FORMAT_PATHS` the project wrote itself stays, if `guard-scope` is given the same list `format-check` reads.
- `.swiftlint.yml`: `stencils` under `excluded:`, and a comment.
- `docs/qa/feature-qa-checklist.md`: what `R-GATE-LINT` now checks.
- `README.md`: one sentence. A README of the project's own needs nothing.
- `<App>-Release.xcconfig`: `SWIFT_COMPILATION_MODE = wholemodule`. A project that sets its build settings elsewhere sets it there, for Release only.

A project that already has a check of its own for this keeps one of the two, not both.

## Step 2 -- The files it names

Run `make guard-scope`. `swift scope: OK` ends this step. Else decide for each folder it names:

- **The project's own code:** add the folder to `included:` in `.swiftlint.yml` and to `EXTRA_SOURCES` in the `Makefile`. Of a package, name `Package.swift`, `Sources` and `Tests`, never its root, which holds `.build`. `Package.swift` goes into `EXTRA_SOURCES` only. A name with a space stands in double quotes there. Then run `make format` and `make lint`, and mend what they find.
- **Code that is not the project's own** (vendored, generated): add it to `excluded:` in `.swiftlint.yml`. The owner sees this list.

Check with C1.

## Step 3 -- Stamp and commit

1. Run `make pre-commit unit unit-ui`, then `make build CONFIGURATION=Release`. Warnings are errors in Release, and a whole-module build may show one that was not seen before: mend it.
2. Set by hand: `SAID.starter: said-swift@0.8.1` in the `## Lane` block, proposed to the owner as a diff. The stamp makes every existing gate record read as out of date, once. Check with C2.
3. Commit once, by the project's commit rule. Merge and push are the owner's word.

**Way back:** drop the branch; after the merge, `git revert` of the one commit.

## Verify

Read-only. Each block exits 0 only when its step is done.

**C1 -- the check runs and is green, and Release builds one module.** Expect `scope: ok`.

```bash
(
T="${T:-.}"
for t in lint pre-commit ci; do
  make -C "$T" -n "$t" 2>/dev/null | grep -q 'swift-scope\.sh ' || { echo "scope: make $t does not run scripts/swift-scope.sh"; exit 1; }
done
make -C "$T" guard-scope || { echo "scope: a Swift file is outside the gates"; exit 1; }
git -C "$T" grep -qE '^[^/]*SWIFT_COMPILATION_MODE *= *wholemodule' -- '*.xcconfig' '*.pbxproj' || { echo "scope: Release does not build the app as one module"; exit 1; }
echo "scope: ok"
)
```

A project that kept its own check instead: add a Swift file in a new folder, see `make lint` fail, remove the file.

**C2 -- the stamp.** Expect the line with `SAID.starter: said-swift@0.8.1`.

```bash
(
T="${T:-.}"
grep -nE 'SAID\.starter:[[:space:]]*said-swift@0\.8\.1([^0-9]|$)' "$T/CLAUDE.md" || { echo "stamp: not 0.8.1"; exit 1; }
)
```
