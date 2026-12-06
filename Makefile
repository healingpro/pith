.PHONY: setup project run test lint format format-check check

# Every Swift file git tracks or would track, so new files are checked before their first commit.
SWIFT_FILES := $(shell git ls-files --cached --others --exclude-standard '*.swift')

# Turn on the checks that run before every push. Run once per computer.
setup:
	git config core.hooksPath .githooks
	@echo "Pre-push checks are on."

# Builds land in build/, which git ignores, so they never mix with Xcode's own DerivedData.
XCODEBUILD := xcodebuild -project Pith.xcodeproj -scheme Pith -derivedDataPath build/DerivedData \
	-destination "platform=macOS,arch=$(shell uname -m)"
APP := build/DerivedData/Build/Products/Debug/Pith.app

project:
	xcodegen generate --quiet

run: project
	$(XCODEBUILD) -configuration Debug -quiet build
	@# open would bring a running Pith forward instead of starting the new build, so quit it first.
	@pkill -x Pith; for i in $$(seq 50); do pgrep -x Pith >/dev/null || break; sleep 0.1; done
	open $(APP)

# Prints compiler problems, failed checks and the summary. The full log stays in build/test.log.
test: project
	@mkdir -p build
	@$(XCODEBUILD) test > build/test.log 2>&1; status=$$?; \
	grep -E '^/.+: (error|warning): |^xcodebuild: error|^✘|Test run with|Testing cancelled|\*\* TEST' build/test.log; \
	if [ $$status -ne 0 ]; then echo "Full log: build/test.log"; fi; \
	exit $$status

lint:
	swiftlint lint --quiet

format:
	@if [ -n "$(SWIFT_FILES)" ]; then swift format --in-place $(SWIFT_FILES); fi

format-check:
	@if [ -n "$(SWIFT_FILES)" ]; then swift format lint --strict $(SWIFT_FILES); fi

# Everything CI checks, in the same order.
check: format-check lint test
