# ==============================================================================
# Campus LMS Backend — Multi-stage Production Dockerfile
# Base: Eclipse Temurin OpenJDK 21 (LTS)
# Target Environment: Render Web Service / Containerized Deployment
# ==============================================================================

# ------------------------------------------------------------------------------
# 1. BUILD STAGE
# ------------------------------------------------------------------------------
FROM eclipse-temurin:21-jdk-jammy AS builder
WORKDIR /app

# Copy Maven wrapper and POM first for efficient layer caching
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Ensure correct execution permissions and line endings for the wrapper
RUN sed -i 's/\r$//' mvnw || true && chmod +x mvnw

# Download dependencies to warm the Docker cache layer
RUN ./mvnw dependency:go-offline -B || true

# Copy source tree and compile/package the application
COPY src/ src/

# Verify test-compilation and package the production executable JAR
# (Unit/integration test execution is skipped during container image build
# because repository integration tests require an external PostgreSQL service)
RUN ./mvnw test-compile -B && ./mvnw clean package -DskipTests -B

# ------------------------------------------------------------------------------
# 2. RUNTIME STAGE
# ------------------------------------------------------------------------------
FROM eclipse-temurin:21-jre-jammy AS runtime
WORKDIR /app

# Create unprivileged system user and group for container security
RUN groupadd -r campuslms && useradd -r -g campuslms -s /bin/false campuslms

# Copy the packaged Spring Boot executable JAR from the builder stage
COPY --from=builder /app/target/*.jar app.jar

# Set ownership
RUN chown -R campuslms:campuslms /app

# Switch to non-root execution
USER campuslms

# Expose default port (Render dynamically overrides port binding via $PORT)
EXPOSE 8080

# Configure container-aware JVM memory settings
ENV JAVA_TOOL_OPTIONS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"

# Launch executable JAR; Spring Boot automatically reads ${PORT:8080}
ENTRYPOINT ["java", "-jar", "app.jar"]
