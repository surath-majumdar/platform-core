FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copy the pre-built Spring Boot executable JAR
COPY --chown=nobody:nobody target/*.jar /app/app.jar

USER nobody

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=15s --retries=3 \
  CMD wget -qO- http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]