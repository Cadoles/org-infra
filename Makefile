PYTHON ?= python3
TOFU ?= tofu
MARKDOWNLINT ?= npx --yes markdownlint-cli2@0.24.2

.DEFAULT_GOAL := help

.PHONY: help fmt lint test build plan

help: ## List the available targets
	@grep -hE '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  %-8s %s\n", $$1, $$2}'

fmt: ## Format the OpenTofu files
	$(TOFU) fmt -recursive tofu

lint: ## Check formatting and lint YAML and Markdown
	$(TOFU) fmt -recursive -check -diff tofu
	$(PYTHON) -m yamllint .
	$(MARKDOWNLINT) "**/*.md"

test: ## Validate the OpenTofu configuration, without credentials
	cd tofu && $(TOFU) init -backend=false -input=false >/dev/null && $(TOFU) validate

build: ## Nothing to build
	@echo "Nothing to build."

plan: ## Plan against the organization (needs the variables listed in the README)
	cd tofu && $(TOFU) init -input=false && $(TOFU) plan
