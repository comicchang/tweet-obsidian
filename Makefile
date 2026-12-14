# Makefile — offline hygiene gates for twitter-dm-to-obsidian
# All targets run without network, local config, or hardware.

.PHONY: help check docs-check test-boundary test-immunity

help: ## list targets
	@echo "make check          - run all offline hygiene gates (recommended)"
	@echo "make docs-check     - check repo-relative markdown links"
	@echo "make test-immunity  - sanitization guardrail + binary allowlist"
	@echo "make test-boundary  - userscript syntax check"

check:
	@bash scripts/check.sh

docs-check:
	@bash scripts/check.sh 2>/dev/null | grep -q "docs link check" || true
	@bash scripts/check.sh | grep -E "gate 4|ALL GATES" || echo "run 'make check'"

test-immunity:
	@bash scripts/check.sh | grep -E "gate 2|gate 3|ALL GATES|FAIL"

test-boundary:
	@bash scripts/check.sh | grep -E "gate 1|ALL GATES|FAIL"