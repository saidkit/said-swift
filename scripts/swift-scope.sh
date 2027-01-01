#!/bin/bash
# Fails when a Swift file is outside the linter's scope or the formatter's: such a file is
# never checked, and both gates still report green. ADR-SWIFT-S11 rule 7. `make lint` runs
# it first, as `guard-scope`.
#
# usage: swift-scope.sh <format path>...   (the Makefile's FORMAT_PATHS; reads .swiftlint.yml)
#
# It reads the files git lists under this folder, committed or new. Ignored files and the
# files of a submodule are not among them. A path under `excluded:` in .swiftlint.yml is left
# out on purpose and never reported. Package manifests are format-checked, not linted.

set -euo pipefail
export LC_ALL=C

CONFIG=.swiftlint.yml

# The entries of one list of the config, `- a` lines or `[a, b]`, without quotes and comments.
entries() {
    tr -d '\r' <"$CONFIG" | awk -v key="$1:" '
        function out(s) {
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", s); gsub(/^["\047]|["\047]$/, "", s)
            if (s ~ /^\.\/?$/) s = "**" # the whole folder
            sub(/^\.\//, "", s); sub(/\/+$/, "", s)
            if (s != "") print s
        }
        function flow(s,   n, i, part) {
            if (s ~ /\]/) { on = 0; sub(/\].*/, "", s) }
            n = split(s, part, ","); for (i = 1; i <= n; i++) out(part[i])
        }
        { sub(/^[[:space:]]*#.*/, ""); sub(/[[:space:]]#.*/, "") }
        index($0, key) == 1 {
            on = 1; s = substr($0, length(key) + 1)
            if (sub(/^[[:space:]]*\[/, "", s)) { on = 2; flow(s) }
            next
        }
        on == 2 { flow($0); next }
        /^[^[:space:]-]/ { on = 0 }
        on == 1 && sub(/^[[:space:]]*-[[:space:]]+/, "") { out($0) }'
}

# One spelling for every path: no "./", no "//", not absolute, accents composed.
normal() { sed -e "s|^$PWD/||" -e 's|//*|/|g' -e 's|^\./||' | iconv -f UTF-8-MAC -t UTF-8; }

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
    echo "error: not a git repository, so the Swift files cannot be listed. Run 'git init' first." >&2
    exit 1
}

{
    # Without `included:` SwiftLint reads the whole folder.
    if grep -q '^included:' "$CONFIG"; then entries included | sed 's/^/I /'; else echo 'I **'; fi
    entries excluded | sed 's/^/X /'
    { find "$@" -name '*.swift' 2>/dev/null || true; } | normal | sed 's/^/F /'
    git ls-files -z --cached --others --exclude-standard -- '*.swift' \
        | while IFS= read -r -d '' file; do
            if [[ -f "$file" ]]; then printf '%s\n' "$file"; fi # else deleted, not committed yet
        done | normal | sed 's/^/S /'
} | awk -v config="$CONFIG" '
    # A list entry as a regular expression: "*" stays inside one folder, "**" does not.
    function pattern(s) {
        gsub(/[][\\.^$+(){}|]/, "\\\\&", s)
        gsub(/\*\*\//, "\001", s); gsub(/\*\*/, "\002", s); gsub(/\*/, "[^/]*", s); gsub(/\?/, "[^/]", s)
        gsub(/\001/, "(.*/)?", s); gsub(/\002/, ".*", s)
        return "^" s "(/.*)?$"
    }
    function under(file, list, n,   i) { for (i = 1; i <= n; i++) if (file ~ list[i]) return 1; return 0 }
    { kind = $1; path = substr($0, 3) }
    kind == "I" { inc[++ni] = pattern(path) }
    kind == "X" { exc[++nx] = pattern(path) }
    kind == "F" { formatted[path] = 1 }
    kind == "S" {
        if (under(path, exc, nx)) next
        seen++; missing = ""
        if (path !~ /(^|\/)Package(@swift-[^\/]*)?\.swift$/ && !under(path, inc, ni)) missing = "not linted"
        if (!(path in formatted)) missing = (missing == "" ? "" : missing ", ") "not format-checked"
        if (missing != "") { bad++; print "error: " path ": " missing }
    }
    END {
        if (bad) {
            print "       " bad " Swift file(s) that a gate does not read. Name their folder in both places:"
            print "       `included:` in " config " (linted) and EXTRA_SOURCES in the Makefile (format-checked)."
            print "       Of a package name Sources and Tests in both, and Package.swift in EXTRA_SOURCES;"
            print "       never its root, which holds .build. Name a loose file itself. In EXTRA_SOURCES a"
            print "       name with a space stands in double quotes."
            print "       Code that is not yours to check goes under `excluded:` in " config "."
            exit 1
        }
        if (seen) print "swift scope: OK, " seen " files"; else print "swift scope: no Swift sources yet"
    }' >&2
