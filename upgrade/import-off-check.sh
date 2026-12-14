#!/bin/sh
# Checks which forms of the `## Process` import line Claude Code expands
# (ADR-SWIFT-S01 § The process is a file the instructions import). Expected: live yes, span no, html no.
# Usage: sh import-off-check.sh   (needs `claude` signed in; makes a temp dir)
set -eu
T=$(mktemp -d)
for v in live span html; do
  mkdir -p "$T/$v/docs"
  echo "Process marker: token-$v-$(openssl rand -hex 4)" > "$T/$v/docs/process-said.md"
done
printf '## Process\n@docs/process-said.md\n'             > "$T/live/CLAUDE.md"
printf '## Process\n`@docs/process-said.md`\n'           > "$T/span/CLAUDE.md"
printf '## Process\n<!-- @docs/process-said.md -->\n'    > "$T/html/CLAUDE.md"
claude --version
for v in live span html; do
  out=$(cd "$T/$v" && echo "Without using any tools: quote verbatim any line in your context that contains the words 'Process marker'. If there is none, answer exactly NONE." \
    | claude -p --model haiku --tools= 2>/dev/null || true)
  tok=$(sed 's/^Process marker: //' "$T/$v/docs/process-said.md")
  case "$out" in *"$tok"*) r=expanded ;; *) r=not-expanded ;; esac
  echo "$v: $r"
done
rm -rf "$T"
