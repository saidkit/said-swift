#!/bin/bash
# Fails when a Swift file of the repository is outside the linter's scope or the
# formatter's: such a file is never checked, and both gates still report green.
# ADR-SWIFT-S11 rule 7. `make lint` runs it first, as `guard-scope`.
#
# usage: swift-scope.sh <format path>...   (the Makefile's FORMAT_PATHS; reads .swiftlint.yml)
#
# A path under `excluded:` in .swiftlint.yml is left out on purpose and never reported.
# Package.swift manifests are format-checked, not linted.

set -euo pipefail

CONFIG=.swiftlint.yml

# The entries of one block list of the config, without quotes and comments.
entries() {
    awk -v key="$1:" '
        index($0, key) == 1 { on = 1; next }
        /^[^[:space:]#-]/   { on = 0 }
        on && /^[[:space:]]*-[[:space:]]/ {
            sub(/^[[:space:]]*-[[:space:]]+/, ""); sub(/[[:space:]]+#.*$/, "")
            gsub(/^["\047]|["\047][[:space:]]*$/, ""); sub(/^\.\//, ""); sub(/\/?[[:space:]]*$/, "")
            print
        }' "$CONFIG"
}

# under <file> <entries>: the file is one of the entries, or lies under one.
under() {
    local entry
    while IFS= read -r entry; do
        [[ -n "$entry" ]] || continue
        # shellcheck disable=SC2053,SC2254  # an entry may be a glob, as SwiftLint allows
        case "$1" in $entry | $entry/*) return 0 ;; esac
    done <<<"$2"
    return 1
}

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "error: not a git repository, so the Swift files cannot be listed. Run 'git init' first." >&2
    exit 1
}

included="$(entries included)"
excluded="$(entries excluded)"
formatted=$'\n'"$(find "$@" -name '*.swift' 2>/dev/null | sed 's|^\./||' || true)"$'\n'

seen=0
bad=0
while IFS= read -r -d '' file; do
    [[ -f "$file" ]] || continue # deleted, not committed yet
    under "$file" "$excluded" && continue
    seen=$((seen + 1))
    missing=""
    [[ "${file##*/}" == Package.swift ]] || under "$file" "$included" || missing="not linted"
    [[ "$formatted" == *$'\n'"$file"$'\n'* ]] || missing="${missing:+$missing, }not format-checked"
    [[ -z "$missing" ]] || {
        echo "error: $file: $missing" >&2
        bad=$((bad + 1))
    }
done < <(git ls-files -z --cached --others --exclude-standard -- '*.swift')

if [[ $bad -gt 0 ]]; then
    echo "       $bad Swift file(s) no gate reads. Add the folder in both places:" >&2
    echo "       'included:' in $CONFIG (linted) and EXTRA_SOURCES in the Makefile (format-checked)." >&2
    echo "       Code that is not yours to check goes under 'excluded:' in $CONFIG." >&2
    exit 1
fi
if [[ $seen -eq 0 ]]; then echo "swift scope: no Swift sources yet"; else echo "swift scope: OK, $seen files"; fi
