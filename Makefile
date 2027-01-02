# Run `make` to list the commands. CI runs `make check`, the same as you do.

GITLEAKS_VERSION := v8.30.1
LEFTHOOK_VERSION := v2.3.3

# The same version the api-spec repo checks the spec with.
GENERATOR_VERSION := v7.29.0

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

# The API client. Only its lib/ is generated, from the spec release in SPEC_VERSION.
API      = packages/sangh_api
SPEC_URL = https://raw.githubusercontent.com/sangh-social/api-spec/$(1)/openapi.yaml

.DEFAULT_GOAL := help
.PHONY: help setup run gen gen-check api api-check fmt fmt-check lint test goldens e2e secrets secrets-staged check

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

# Generates in build/ and copies only lib/ over. It never deletes: files the spec no
# longer needs are listed for you to delete.
api: ## Rebuild the API client; to move to another spec release: make api V=v0.2.0
	@version="$(or $(V),$(shell cat $(API)/SPEC_VERSION))" && \
	{ echo "$$version" | grep -qE '^v[0-9]+\.[0-9]+\.[0-9]+$$' || { echo "usage: make api V=v0.2.0"; exit 1; }; } && \
	mkdir -p build && curl -fsSL --retry 3 -o build/openapi.yaml $(call SPEC_URL,$$version) && \
	echo "$$version" > $(API)/SPEC_VERSION
	@docker run --rm --user $(shell id -u):$(shell id -g) -v $(CURDIR):/src -w /src \
	  openapitools/openapi-generator-cli:$(GENERATOR_VERSION) generate -g dart-dio \
	  -i build/openapi.yaml -o build/sangh_api \
	  --additional-properties=pubName=sangh_api,serializationLibrary=built_value,enumUnknownDefaultCase=true \
	  > build/generator.log 2>&1 || { cat build/generator.log; exit 1; }
	@cd build/sangh_api && grep '^lib/' .openapi-generator/FILES | sort > ../api-files.txt && \
	tar -cf - -T ../api-files.txt | tar -xf - -C $(CURDIR)/$(API)
	cd $(API) && $(DART) run build_runner build
	@cd $(API) && stale=$$(find lib -name '*.dart' ! -name '*.g.dart' | sort | comm -23 - $(CURDIR)/build/api-files.txt) && \
	{ test -z "$$stale" || { echo "No longer in the spec, delete with their .g.dart files:"; echo "$$stale"; exit 1; }; }

api-check: ## Check that the API client matches its spec release
	@sums() { find $(API)/lib -type f | sort | xargs sha256sum; } && \
	before=$$(sums) && $(MAKE) --no-print-directory api && \
	{ test "$$before" = "$$(sums)" || { echo "$(API) was out of date and is now rebuilt: commit it"; exit 1; }; }

fmt: ## Format the code
	$(DART) format lib test integration_test

fmt-check: ## Check the formatting
	$(DART) format --output=none --set-exit-if-changed lib test integration_test

lint: ## Analyze the code
	$(FLUTTER) analyze --no-pub

test: ## Run every test
	$(FLUTTER) test --no-pub

goldens: ## Redraw the pictures the golden tests compare with (Linux only)
	$(FLUTTER) test --no-pub --update-goldens test/goldens

e2e: ## Sign up on a connected emulator, against a backend with an empty database
	adb reverse tcp:8080 tcp:8080
	$(FLUTTER) test --no-pub integration_test --flavor dev

secrets: ## Scan the git history for secrets
	$(GITLEAKS) git --no-banner --redact

secrets-staged: ## Scan staged changes for secrets (used by the git hook)
	$(GITLEAKS) git --staged --no-banner --redact

# The first two rewrite files the other checks read, so they run one at a time.
check: ## Run everything CI runs
	@$(MAKE) --no-print-directory api-check
	@$(MAKE) --no-print-directory gen-check
	@$(MAKE) --no-print-directory -j4 --output-sync=target fmt-check lint test secrets
