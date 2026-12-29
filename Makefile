# Run `make` to list the commands. CI runs `make check`, the same as you do.

GITLEAKS_VERSION := v8.30.1
LEFTHOOK_VERSION := v2.3.3

# Flutter comes from fvm at the version in .fvmrc. CI installs that same version
# itself and runs with FLUTTER=flutter DART=dart.
FLUTTER ?= fvm flutter
DART    ?= fvm dart

# The secret scan sees the repo at its real path, along with the shared git folder,
# so it also works in a git worktree. GIT_INDEX_FILE is the temporary index that
# `git commit -a` and `git commit <file>` use. Without these, gitleaks scans nothing
# and still passes.
GIT_COMMON := $(shell git rev-parse --path-format=absolute --git-common-dir)
GITLEAKS   := docker run --rm --user $(shell id -u):$(shell id -g) -v $(CURDIR):$(CURDIR) \
              -v $(GIT_COMMON):$(GIT_COMMON) -w $(CURDIR) $(if $(GIT_INDEX_FILE),-e GIT_INDEX_FILE) \
              ghcr.io/gitleaks/gitleaks:$(GITLEAKS_VERSION)

# Everything `make gen` writes.
GENERATED = lib/gen lib/di/get_it.config.dart lib/l10n/app_localizations.dart lib/l10n/app_localizations_en.dart

.DEFAULT_GOAL := help
.PHONY: help setup run gen gen-check fmt fmt-check lint test secrets secrets-staged check

help: ## List the commands
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-16s %s\n", $$1, $$2}'

setup: ## Install Flutter, the packages and the git hooks (run once after cloning)
	fvm install
	$(FLUTTER) pub get
	GOBIN=$(CURDIR)/bin go install github.com/evilmartians/lefthook/v2@$(LEFTHOOK_VERSION)
	./bin/lefthook install

run: ## Run the dev app on the connected phone
	$(FLUTTER) run --flavor dev -t lib/main_dev.dart

gen: ## Rebuild the generated code
	$(FLUTTER) gen-l10n
	$(DART) run build_runner build
	$(DART) format $(GENERATED)

gen-check: ## Check that the generated code is up to date
	@before=$$(mktemp -d) && trap 'rm -rf "$$before"' EXIT && \
	tar -cf - $(GENERATED) | tar -xf - -C "$$before" && \
	$(MAKE) --no-print-directory gen && \
	for path in $(GENERATED); do \
	  diff -ru "$$before/$$path" "$$path" || { echo "$$path was out of date and is now rebuilt: commit it"; exit 1; }; \
	done

fmt: ## Format the code
	$(DART) format lib test

fmt-check: ## Check the formatting
	$(DART) format --output=none --set-exit-if-changed lib test

lint: ## Analyze the code
	$(FLUTTER) analyze --no-pub

test: ## Run every test
	$(FLUTTER) test --no-pub

secrets: ## Scan the git history for secrets
	$(GITLEAKS) git --no-banner --redact

secrets-staged: ## Scan staged changes for secrets (used by the git hook)
	$(GITLEAKS) git --staged --no-banner --redact

# gen-check rewrites files the other checks read, so it runs first, on its own.
check: gen-check ## Run everything CI runs
	@$(MAKE) --no-print-directory -j4 --output-sync=target fmt-check lint test secrets
