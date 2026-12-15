.PHONY: run-dev gen-test run-test ai-gen-test verify-local build-jar dev test

# ------------------------------------------------------------------------------
# Developer inner loop
#   1. make run-dev    run the app locally, check new endpoints in browser/curl
#   2. make gen-test   create baseline tests for endpoints that have none
#   3. make run-test   run every test in src/test (existing + newly generated)
# ------------------------------------------------------------------------------

# 1. Run locally with hot-reload (1-3s feedback)
run-dev:
	./mvnw spring-boot:run -Dspring-boot.run.profiles=local

# 2. Generate baseline tests for every GET endpoint without a test.
#    Never deletes or overwrites existing tests. Does not run tests.
gen-test:
	@bash scripts/gen-endpoint-tests.sh

# 3. Run all tests in src/test, shown as a pass/fail tree
run-test:
	./mvnw test -B

# Optional, AI-assisted: add business-logic tests for changed Java files (needs Claude Code, included in Claude Pro)
ai-gen-test:
	@CHANGED="$$(git diff --name-only HEAD -- src/main/java; git ls-files --others --exclude-standard src/main/java)"; \
	if [ -z "$$CHANGED" ]; then echo "No changed Java sources; nothing to do."; exit 0; fi; \
	echo "Generating tests for:"; echo "$$CHANGED"; \
	claude -p "Write or update JUnit 5 tests for every endpoint in these changed files: $$CHANGED. Follow .github/copilot-instructions.md exactly. Then run ./mvnw test -B -q. Only change files under src/test. Report which tests you added." \
	  --allowedTools "Read,Write,Edit,Bash(./mvnw test*)"

# Shift-left: security & policy gates locally BEFORE git push (same checks as CI)
verify-local:
	@echo "Running pre-commit (Gitleaks + Trivy)..."
	pre-commit run --all-files
	@echo "Checking every endpoint has a test..."
	@bash scripts/gen-endpoint-tests.sh --check
	@echo "Running tests..."
	./mvnw test -B

# Package executable JAR locally
build-jar:
	./mvnw clean package -DskipTests -B

# Short aliases for people used to the common names
dev: run-dev
test: run-test
