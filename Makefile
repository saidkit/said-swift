# said-swift — command facade (ADR-SWIFT-S10, tiering per ADR-SWIFT-S11)
#
# `make` is the stable verb for humans, CI, and agents. Gate targets carry the R-GATE-*
# rule they answer to; rule definitions live in docs/qa/feature-qa-checklist.md.
# Never inline a raw xcodebuild invocation into a doc, a task entry, or CI — put it here.
#
# TIERS (ADR-SWIFT-S11) — named for WHEN they run:
#   make unit         seconds   logic package tests       → inner loop (no app host)
#   make unit-ui      seconds   view package tests        → inner loop, a view change (no app host)
#   make pre-commit   seconds   format-check + lint       → .git pre-commit hook
#   make ci           minutes   + unit, unit-ui, build, test → .git pre-push hook, CI
#   make validate     release   signature + hardening     → on the built bundle
# `make install-hooks` wires `pre-commit` and `ci` to git.

SHELL := /bin/bash

# ---- Project seam -----------------------------------------------------------
# These are the only lines a consuming project edits. Everything below is generic.
APP_NAME      ?= MyApp
APP_ROOT      ?= .
APP_SOURCES   ?= $(APP_ROOT)/$(APP_NAME)
WORKSPACE     ?= $(APP_ROOT)/$(APP_NAME).xcworkspace
SCHEME        ?= $(APP_NAME)
BUILD_DIR     ?= $(APP_ROOT)/build
TEST_SOURCES  ?= $(APP_ROOT)/$(APP_NAME)Tests
ENTITLEMENTS  ?= $(APP_SOURCES)/Supporting/$(APP_NAME).entitlements
# The logic package (ADR-SWIFT-S11 rule 2): a local SwiftPM package the app depends on.
CORE_NAME     ?= $(APP_NAME)Core
CORE_ROOT     ?= $(APP_ROOT)/$(CORE_NAME)
CORE_SOURCES  ?= $(CORE_ROOT)/Sources/$(CORE_NAME)
CORE_TESTS    ?= $(CORE_ROOT)/Tests/$(CORE_NAME)Tests
# The view package (ADR-SWIFT-S11 rule 1b): the app's features and views. Its tests are named
# <App>ViewTests: <App>UITests is the XCUITest target's name (ADR-SWIFT-S01).
UI_NAME       ?= $(APP_NAME)UI
UI_ROOT       ?= $(APP_ROOT)/$(UI_NAME)
UI_SOURCES    ?= $(UI_ROOT)/Sources/$(UI_NAME)
UI_TESTS      ?= $(UI_ROOT)/Tests/$(APP_NAME)ViewTests
# Any other Swift of the project: a second app target, an extension, one more package. Folders
# or files, separated by spaces, a name with a space in double quotes: "Share Extension". Of a
# package name Package.swift, Sources and Tests, never its root (.build is in it). List the same
# folders in .swiftlint.yml `included:`; `make lint` fails on a Swift file left out of either.
EXTRA_SOURCES ?=

# Hardened-runtime exceptions this project has justified IN WRITING (ADR-SWIFT-S10).
# Empty by default: R-GATE-HARDENING fails on any exception not listed here. Add a key
# only alongside an ADR or task entry saying why. `get-task-allow` is never allowlistable.
HARDENING_ALLOW ?=

# Signing. Empty until a Developer ID Application certificate exists — `make doctor`
# reports readiness. SIGN_IDENTITY must be copied VERBATIM from
# `security find-identity -v -p codesigning`, including any trailing punctuation in the
# registered entity name (ADR-SWIFT-S10). NOTARY_PROFILE is a keychain profile created by
# `xcrun notarytool store-credentials`.
DEVELOPMENT_TEAM ?=
SIGN_IDENTITY    ?=
NOTARY_PROFILE   ?=
# -----------------------------------------------------------------------------

CONFIGURATION ?= Debug
# xcodebuild defaults to a hashed DerivedData path, which would leave BUNDLE pointing at a
# path that never exists — making the release gates permanently unreachable while appearing
# configured. Pin the derived-data location so the artifact is findable and reproducible.
DERIVED_DATA  ?= $(BUILD_DIR)
BUNDLE        ?= $(DERIVED_DATA)/Build/Products/$(CONFIGURATION)/$(APP_NAME).app
INFO_PLIST    ?= $(BUNDLE)/Contents/Info.plist
# Test code is code: the ADR rules (no print, no force-unwrap, no ambient globals) apply
# there too, and an unformatted test file drifts just as fast as any other.
FORMAT_PATHS  := "$(APP_SOURCES)" $(shell [ -d "$(TEST_SOURCES)" ] && echo '"$(TEST_SOURCES)"') \
                 $(shell [ -f "$(CORE_ROOT)/Package.swift" ] && echo '"$(CORE_ROOT)/Package.swift" "$(CORE_SOURCES)"') \
                 $(shell [ -d "$(CORE_TESTS)" ] && echo '"$(CORE_TESTS)"') \
                 $(shell [ -f "$(UI_ROOT)/Package.swift" ] && echo '"$(UI_ROOT)/Package.swift" "$(UI_SOURCES)"') \
                 $(shell [ -d "$(UI_TESTS)" ] && echo '"$(UI_TESTS)"') \
                 $(foreach p,$(EXTRA_SOURCES),"$(p)")
# The logic package must stay free of UI frameworks. SwiftPM cannot forbid an import, so
# `make core-boundary` greps for one (attribute, access-level and `import struct` forms too).
CORE_FORBIDDEN_IMPORT := ^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*((public|package|internal|fileprivate|private)[[:space:]]+)?import[[:space:]]+((typealias|struct|class|enum|protocol|let|var|func)[[:space:]]+)?(AppKit|SwiftUI|Cocoa)([^A-Za-z0-9_]|$$)
SWIFTLINT     ?= swiftlint
SWIFTFORMAT   ?= xcrun swift-format

DANGEROUS_ENTITLEMENTS := \
  com.apple.security.cs.disable-library-validation \
  com.apple.security.cs.allow-unsigned-executable-memory \
  com.apple.security.cs.allow-dyld-environment-variables \
  com.apple.security.cs.disable-executable-page-protection

.DEFAULT_GOAL := help
.PHONY: help doctor build clean test unit unit-one unit-ui unit-ui-one core-boundary guard-core guard-ui guard-scope lint format format-check validate sign-check hardening \
        pre-commit ci scan scan-secrets scan-deadcode tooling-check install-hooks release \
        guard-workspace guard-bundle

## help: list targets
help:
	@grep -E '^## ' $(MAKEFILE_LIST) | sed 's/^## /  /'

## doctor: report which gates can currently run
doctor:
	@echo "app sources : $(APP_SOURCES) $$([ -d "$(APP_SOURCES)" ] && echo present || echo MISSING)"
	@echo "workspace   : $(WORKSPACE) $$([ -d "$(WORKSPACE)" ] && echo present || echo MISSING)"
	@echo "core package: $(CORE_ROOT) $$([ -f "$(CORE_ROOT)/Package.swift" ] && echo present || echo 'MISSING — make unit cannot run')"
	@echo "view package: $(UI_ROOT) $$([ -f "$(UI_ROOT)/Package.swift" ] && echo present || echo 'MISSING — make unit-ui cannot run')"
	@echo "bundle      : $(BUNDLE) $$([ -d "$(BUNDLE)" ] && echo present || echo 'MISSING — run make build')"
	@echo "entitlements: $(ENTITLEMENTS) $$([ -f "$(ENTITLEMENTS)" ] && echo present || echo MISSING)"
	@echo "swiftlint   : $$(command -v $(SWIFTLINT) >/dev/null && $(SWIFTLINT) version || echo 'MISSING — brew bundle')"
	@echo "swift-format: $$($(SWIFTFORMAT) --version 2>/dev/null || echo 'MISSING — ships with Xcode')"
	@echo "xcodebuild  : $$(xcodebuild -version 2>/dev/null | head -1 || echo MISSING)"
	@echo "gitleaks    : $$(command -v gitleaks >/dev/null && gitleaks version 2>/dev/null || echo 'not installed (opt-in, R-GATE-SECRETS)')"
	@echo "periphery   : $$(command -v periphery >/dev/null && periphery version 2>/dev/null || echo 'not installed (opt-in, R-GATE-DEADCODE)')"
	@printf "git hooks   : "; \
	  if [ "$$(git config --get core.hooksPath 2>/dev/null)" = "scripts/hooks" ]; then echo "installed"; \
	  else echo "NOT installed — run 'make install-hooks'"; fi
	@printf "lint scope  : "; \
	  inc=$$(awk '/^included:/{f=1;next} /^[a-z_]+:/{f=0} f && /^  - /{gsub(/^  - /,"");print}' .swiftlint.yml); \
	  miss=""; for want in "$(APP_SOURCES)" "$(TEST_SOURCES)" "$(CORE_SOURCES)" "$(CORE_TESTS)" "$(UI_SOURCES)" "$(UI_TESTS)"; do want="$${want#./}"; \
	    echo "$$inc" | grep -qx "$$want" || miss="$$miss $$want"; done; \
	  if [ -z "$$miss" ]; then echo "OK ($$(echo $$inc | tr '\n' ' '))"; \
	  else echo "MISSING from .swiftlint.yml included:$$miss"; \
	       echo "              an unlisted path is NEVER linted — silently unenforced"; fi
	@printf "signing     : "; \
	  if security find-identity -v -p codesigning 2>/dev/null | grep -q "Developer ID Application"; \
	  then echo "Developer ID Application present"; \
	  else echo "NO Developer ID Application cert — R-GATE-SIGN stages 2-3 cannot pass"; \
	       security find-identity -v -p codesigning 2>/dev/null \
	         | sed -n 's/.*"\(Apple [A-Za-z]*\).*/                 have: \1 (dev\/App Store only)/p' | sort -u; fi
	@printf "notary      : "; \
	  if [ -n "$(NOTARY_PROFILE)" ] && xcrun notarytool history --keychain-profile "$(NOTARY_PROFILE)" >/dev/null 2>&1; \
	  then echo "keychain profile '$(NOTARY_PROFILE)' works"; \
	  else echo "NOT configured — xcrun notarytool store-credentials <name>"; fi
	@echo "release     : NOT WIRED — see ADR-SWIFT-S10 for the required chain"

guard-workspace:
	@test -d "$(WORKSPACE)" || { \
	  echo "error: $(WORKSPACE) does not exist yet."; \
	  echo "       The app target has not been created — this gate cannot run."; \
	  echo "       Say so explicitly in the task's ### Fix rather than claiming a pass."; \
	  exit 1; }

guard-bundle:
	@test -d "$(BUNDLE)" || { echo "error: $(BUNDLE) not found — run 'make build' first."; exit 1; }

guard-core:
	@test -f "$(CORE_ROOT)/Package.swift" || { \
	  echo "error: $(CORE_ROOT)/Package.swift does not exist — the logic package is missing."; \
	  echo "       make unit cannot run; say so in the task's ### Fix rather than claiming a pass."; \
	  exit 1; }
	@find "$(CORE_TESTS)" -name '*.swift' 2>/dev/null | grep -q . || { \
	  echo "error: no Swift test files under $(CORE_TESTS) — make unit would pass vacuously."; \
	  exit 1; }

guard-ui:
	@test -f "$(UI_ROOT)/Package.swift" || { \
	  echo "error: $(UI_ROOT)/Package.swift does not exist — the view package is missing."; \
	  echo "       make unit-ui cannot run; say so in the task's ### Fix rather than claiming a pass."; \
	  exit 1; }
	@find "$(UI_TESTS)" -name '*.swift' 2>/dev/null | xargs grep -lE '@Test|XCTestCase' 2>/dev/null | grep -q . || { \
	  echo "error: no test under $(UI_TESTS) — make unit-ui would pass vacuously."; \
	  exit 1; }

## core-boundary: fail if the logic package imports AppKit, SwiftUI or Cocoa (part of make unit)
core-boundary: guard-core
	@hits=$$(grep -rnE --include='*.swift' '$(CORE_FORBIDDEN_IMPORT)' \
	           "$(CORE_ROOT)/Package.swift" "$(CORE_ROOT)/Sources" "$(CORE_ROOT)/Tests" || true); \
	if [ -n "$$hits" ]; then \
	  echo "error: $(CORE_NAME) must not import a UI framework (ADR-SWIFT-S11, logic tier):"; \
	  echo "$$hits" | sed 's/^/       /'; exit 1; \
	else echo "core boundary: no AppKit/SwiftUI/Cocoa import in $(CORE_NAME)"; fi

## unit: LOGIC tier (seconds) — <App>Core tests via swift test, no app host — R-GATE-TEST (logic tier)
unit: core-boundary
	swift test --package-path "$(CORE_ROOT)"

## unit-one: LOGIC tier — re-run one test by name: make unit-one T=<name>
unit-one: core-boundary
	$(call one_test,$(CORE_ROOT))

## unit-ui: VIEW tier (seconds) — <App>UI tests via swift test, no app host, nothing on screen — R-GATE-TEST (view tier)
unit-ui: guard-ui
	swift test --package-path "$(UI_ROOT)"

## unit-ui-one: VIEW tier — re-run one test by name: make unit-ui-one T=<name>
unit-ui-one: guard-ui
	$(call one_test,$(UI_ROOT))

# One package's tests filtered by T. It passes only when a test passed: no match, or only skipped
# matches, is a failure.
define one_test
@test -n "$(T)" || { echo "usage: make $@ T=<test name or filter regex>"; exit 1; }
@set -o pipefail; \
out=$$(swift test --package-path "$(1)" --filter '$(T)' 2>&1); rc=$$?; echo "$$out"; \
if [ $$rc -eq 0 ] && ! echo "$$out" | awk '/Test Case .* passed \(/ || (/^[^A-Za-z]*Test .+ passed after/ && !/Test run with [0-9]+ test/) {ok=1} END {exit !ok}'; then \
  echo "error: no test passed for T=$(T) — none matched, or every match was skipped."; rc=1; fi; \
exit $$rc
endef

## build: compile the app — R-GATE-BUILD (Swift has no separate typecheck; the build is it)
build: guard-workspace
	xcodebuild -workspace "$(WORKSPACE)" -scheme "$(SCHEME)" \
	           -configuration $(CONFIGURATION) -derivedDataPath "$(DERIVED_DATA)" build

## test: APP tier (minutes) — the Xcode test targets via xcodebuild, the app as test host — R-GATE-TEST
test: guard-workspace
	xcodebuild -workspace "$(WORKSPACE)" -scheme "$(SCHEME)" \
	           -configuration $(CONFIGURATION) -derivedDataPath "$(DERIVED_DATA)" test

# A Swift file outside both tools' scope would pass both gates unread.
guard-scope:
	@./scripts/swift-scope.sh $(FORMAT_PATHS)

## lint: SwiftLint, warnings as errors; fails on a Swift file no gate reads — R-GATE-LINT
lint: guard-scope
	@if [ -d "$(APP_SOURCES)" ]; then \
	  $(SWIFTLINT) lint --strict --config .swiftlint.yml; \
	else echo "no Swift sources at $(APP_SOURCES) yet — R-GATE-LINT vacuous, say so in ### Fix"; fi

# NOTE: swift-format's `--recursive` renders each discovered file's display path by
# naively stripping the CWD string prefix, then tries to open THAT. When the target's
# absolute path merely *starts with* the CWD string without being inside it (cwd
# `…/proj`, target `…/proj-src/…`), every path is mangled and every file fails to open.
# Enumerating with `find` and passing explicit paths avoids the code path entirely.
## format-check: verify formatting without writing — R-GATE-FORMAT
format-check:
	@if [ -d "$(APP_SOURCES)" ]; then \
	  find $(FORMAT_PATHS) -name '*.swift' -print0 | xargs -0 $(SWIFTFORMAT) lint --strict --configuration .swift-format; \
	else echo "no Swift sources at $(APP_SOURCES) yet — R-GATE-FORMAT vacuous, say so in ### Fix"; fi

## format: rewrite sources in place (what your editor should do on save)
format:
	@if [ -d "$(APP_SOURCES)" ]; then \
	  find $(FORMAT_PATHS) -name '*.swift' -print0 | xargs -0 $(SWIFTFORMAT) format --in-place --configuration .swift-format; \
	else echo "no Swift sources at $(APP_SOURCES) yet — nothing to format"; fi

## tooling-check: assert swift-format and SwiftLint agree — run after changing either config
tooling-check:
	@./scripts/tooling-fixedpoint.sh

## sign-check: signature / Gatekeeper / staple / entitlements — R-GATE-SIGN
sign-check: guard-bundle
	@# Stage-wise, so a failure names WHICH stage failed and whether it needs Apple.
	@# Stages 1 and 4 work with any identity (including ad-hoc). Stages 2 and 3 CANNOT
	@# pass without a Developer ID + notarization — an ad-hoc or self-signed build is
	@# expected to fail them, and that is not a defect in the gate.
	@fail=0; \
	printf "  1/4 signature valid ............ "; \
	if codesign --verify --deep --strict "$(BUNDLE)" 2>/dev/null; then echo "PASS"; \
	else echo "FAIL"; codesign --verify --deep --strict --verbose=2 "$(BUNDLE)" || true; fail=1; fi; \
	printf "  2/4 Gatekeeper accepts ........ "; \
	if spctl --assess --type execute "$(BUNDLE)" 2>/dev/null; then echo "PASS"; \
	else echo "FAIL  (needs Developer ID + notarization)"; fail=1; fi; \
	printf "  3/4 notarization stapled ...... "; \
	if xcrun stapler validate "$(BUNDLE)" >/dev/null 2>&1; then echo "PASS"; \
	else echo "FAIL  (needs notarization; unstapled fails for offline users)"; fail=1; fi; \
	printf "  4/4 entitlements as reviewed .. "; \
	if [ ! -f "$(ENTITLEMENTS)" ]; then echo "FAIL  ($(ENTITLEMENTS) not found)"; fail=1; \
	elif diff <(xmllint --nonet --c14n --format "$(ENTITLEMENTS)" 2>/dev/null) \
	           <(codesign -d --entitlements :- "$(BUNDLE)" 2>/dev/null | xmllint --nonet --c14n --format - 2>/dev/null) >/dev/null; \
	then echo "PASS"; \
	else echo "FAIL  (shipped entitlements differ from the reviewed file)"; \
	     diff -u <(xmllint --nonet --c14n --format "$(ENTITLEMENTS)" 2>/dev/null) \
	             <(codesign -d --entitlements :- "$(BUNDLE)" 2>/dev/null | xmllint --nonet --c14n --format - 2>/dev/null) || true; fail=1; fi; \
	if [ $$fail -ne 0 ]; then exit 1; fi

## hardening: get-task-allow / runtime flag / exceptions / ATS — R-GATE-HARDENING (release tier)
hardening: guard-bundle
	@# A Debug bundle can NEVER pass this gate, by construction: Xcode's debug-dylib layout
	@# (ENABLE_DEBUG_DYLIB) ships a shim plus *.debug.dylib/__preview.dylib and is signed
	@# WITHOUT hardened runtime — library validation would block loading them. Say that,
	@# rather than reporting a misleading "hardened runtime is not enabled".
	@if [ -e "$(BUNDLE)/Contents/MacOS/$(APP_NAME).debug.dylib" ]; then \
	  echo "error: $(BUNDLE) is a DEBUG build (debug-dylib layout present)."; \
	  echo "       R-GATE-HARDENING is a release-tier gate — a Debug bundle cannot pass it."; \
	  echo "       Run: make build CONFIGURATION=Release && make hardening CONFIGURATION=Release"; \
	  exit 1; fi
	@ents=$$(codesign -d --entitlements :- "$(BUNDLE)" 2>/dev/null || true); fail=0; \
	if echo "$$ents" | grep -q 'get-task-allow'; then \
	  echo "error: com.apple.security.get-task-allow is present in the shipped bundle."; \
	  echo "       Any process could attach a debugger and read its memory, and"; \
	  echo "       notarization will reject the build. Never allowlistable."; fail=1; \
	else echo "  get-task-allow absent"; fi; \
	for k in $(DANGEROUS_ENTITLEMENTS); do \
	  if echo "$$ents" | grep -q "$$k"; then \
	    case " $(HARDENING_ALLOW) " in \
	      *" $$k "*) echo "  allowed (justified via HARDENING_ALLOW): $$k" ;; \
	      *) echo "error: hardened-runtime exception '$$k' is not in HARDENING_ALLOW."; \
	         echo "       Remove it, or add it to the Makefile seam with a written justification."; fail=1 ;; \
	    esac; \
	  fi; \
	done; \
	if codesign --display --verbose=2 "$(BUNDLE)" 2>&1 | grep -q 'flags=.*runtime'; then \
	  echo "  hardened runtime enabled"; \
	else echo "error: hardened runtime is not enabled on the bundle"; fail=1; fi; \
	if [ -f "$(INFO_PLIST)" ] && \
	   /usr/libexec/PlistBuddy -c 'Print :NSAppTransportSecurity:NSAllowsArbitraryLoads' \
	     "$(INFO_PLIST)" 2>/dev/null | grep -qi true; then \
	  echo "error: NSAllowsArbitraryLoads is true — App Transport Security is disabled"; fail=1; fi; \
	if [ $$fail -ne 0 ]; then exit 1; else echo "  hardening OK"; fi

## validate: the release tier — R-GATE-SIGN + R-GATE-HARDENING
validate: sign-check hardening

## scan-secrets: R-GATE-SECRETS (opt-in — install gitleaks first)
scan-secrets:
	@command -v gitleaks >/dev/null || { \
	  echo "error: gitleaks not installed — R-GATE-SECRETS cannot run. Uncomment it in the Brewfile."; exit 1; }
	gitleaks detect --no-banner --redact

## scan-deadcode: R-GATE-DEADCODE, the app target only (opt-in — install periphery first)
scan-deadcode: guard-workspace
	@command -v periphery >/dev/null || { \
	  echo "error: periphery not installed — R-GATE-DEADCODE cannot run. Uncomment it in the Brewfile."; exit 1; }
	periphery scan --workspace "$(WORKSPACE)" --schemes "$(SCHEME)" --targets "$(SCHEME)"

## scan: both opt-in scanners — add to the ci chain once the tools are installed
scan: scan-secrets scan-deadcode

## pre-commit: FAST tier (seconds) — format-check + lint. Wired to the git pre-commit hook.
pre-commit: format-check lint

## ci: FULL tier (minutes) — pre-commit + unit + unit-ui + build + test. Wired to the git pre-push hook.
ci: pre-commit unit unit-ui build test

## install-hooks: point git at scripts/hooks (pre-commit → fast, pre-push → full)
install-hooks:
	git config core.hooksPath scripts/hooks
	@echo "hooks installed: pre-commit → make pre-commit, pre-push → make ci"

## clean: remove build products
clean:
	rm -rf "$(BUILD_DIR)" "$(CORE_ROOT)/.build" "$(UI_ROOT)/.build"

## notarize: zip -> notarytool submit --wait -> staple -> validate (ADR-SWIFT-S10)
notarize: guard-bundle
	@test -n "$(NOTARY_PROFILE)" || { \
	  echo "error: NOTARY_PROFILE is empty. Create one first:"; \
	  echo "       xcrun notarytool store-credentials <name> --key AuthKey_XXX.p8 --key-id XXX --issuer <uuid>"; \
	  exit 1; }
	@codesign -dvv "$(BUNDLE)" 2>&1 | grep -q "Authority=Developer ID Application" || { \
	  echo "error: $(BUNDLE) is not signed with a Developer ID Application certificate."; \
	  echo "       Apple Development and Apple Distribution certs are rejected by notarization."; \
	  exit 1; }
	@# ditto, not zip: zip flattens symlinks and drops extended attributes, and a bundle
	@# flattened that way fails notarization or fails to launch.
	ditto -c -k --keepParent "$(BUNDLE)" "$(BUILD_DIR)/$(APP_NAME).zip"
	xcrun notarytool submit "$(BUILD_DIR)/$(APP_NAME).zip" \
	      --keychain-profile "$(NOTARY_PROFILE)" --wait
	@# Stapling is the step people skip; without it the app fails for offline users.
	xcrun stapler staple "$(BUNDLE)"
	$(MAKE) --no-print-directory validate

## release: NOT WIRED — the chain is specified in ADR-SWIFT-S10, not yet scripted
release:
	@echo "release is not wired yet. ADR-SWIFT-S10 specifies the required order:"
	@echo "  clean -> build -c Release -> validate -> notarytool submit --wait -> stapler staple -> archive"
	@echo "Implement it as a script under scripts/ and point this target at it."
	@exit 1
