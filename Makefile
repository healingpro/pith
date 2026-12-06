.PHONY: setup project run test lint format format-check check

# Every Swift file git tracks or would track, so new files are checked before their first commit.
SWIFT_FILES := $(shell git ls-files --cached --others --exclude-standard '*.swift')

# Turn on the checks that run before every push. Run once per computer.
setup:
	git config core.hooksPath .githooks
	@echo "Pre-push checks are on."

project:
	@test -f project.yml || { echo "No project.yml yet. It arrives in build step 1."; exit 1; }
	xcodegen generate

run: project
	@echo "make run arrives in build step 1."; exit 1

test:
	@if [ -f project.yml ]; then echo "make test arrives in build step 1."; exit 1; \
	else echo "No app code yet, so there are no tests to run."; fi

lint:
	swiftlint lint --quiet

format:
	@if [ -n "$(SWIFT_FILES)" ]; then swift format --in-place $(SWIFT_FILES); fi

format-check:
	@if [ -n "$(SWIFT_FILES)" ]; then swift format lint --strict $(SWIFT_FILES); fi

# Everything CI checks, in the same order.
check: format-check lint test
