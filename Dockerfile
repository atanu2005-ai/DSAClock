# syntax=docker/dockerfile:1

# Build with Maven and the JDK version required by pom.xml.
FROM maven:3.10.0-eclipse-temurin-25 AS build

# Keep the application files in a predictable directory.
WORKDIR /build

# Copy Maven metadata first so dependency downloads can be reused when only
# application source files change.
COPY pom.xml mvnw ./
COPY .mvn/ .mvn/

# Make the Unix Maven wrapper executable and warm the dependency cache.
RUN --mount=type=cache,target=/root/.m2 \
    chmod +x mvnw \
    && ./mvnw -B -DskipTests dependency:go-offline

# Add sources only after dependency resolution to preserve the cached layer.
COPY src/ src/

# Build the Spring Boot executable JAR; tests are omitted from the image build.
RUN --mount=type=cache,target=/root/.m2 ./mvnw -B -DskipTests clean package

# Use a Java 25 JRE for a smaller runtime image without build tools.
FROM eclipse-temurin:25.0.5_8-jre-alpine-3.24 AS runtime

# Run from an application-specific directory.
WORKDIR /app

# Create an unprivileged account and give it ownership of the app directory.
RUN addgroup -S -g 10001 app \
    && adduser -S -D -H -u 10001 -G app app \
    && chown app:app /app

# Copy only the executable artifact from the build stage.
COPY --from=build --chown=app:app /build/target/DSAClock.jar /app/app.jar

# Document the HTTP port used by Spring Boot.
EXPOSE 8080

# Drop root privileges for the application process.
USER 10001:10001

# Launch the Spring Boot application.
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
