.PHONY: dev test verify-local build-jar

# Inner Loop: Run locally on laptop with hot-reload (1-3s feedback)
dev:
	./mvnw spring-boot:run -Dspring-boot.run.profiles=local

# Inner Loop: Fast unit test run on laptop
test:
	./mvnw test -B

# Bridge (Shift-Left): Run security & policy gates locally BEFORE git push
verify-local:
	@echo "Running pre-commit (Gitleaks + Trivy)..."
	pre-commit run --all-files
	@echo "Running Maven tests..."
	./mvnw test -B

# Package executable JAR locally
build-jar:
	./mvnw clean package -DskipTests -B