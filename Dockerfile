# Ref -> https://github.com/nanotaboada/java.samples.spring.boot/blob/master/Dockerfile
# ------------------------------------------------------------------------------
# Stage 1: Builder
# This stage builds the application and its dependencies.
# ------------------------------------------------------------------------------
FROM maven:3.9-eclipse-temurin-25-alpine AS builder

WORKDIR /app

# Copy pom.xml and download dependencies. This will be cached until pom.xml
# changes, speeding up the build process.
COPY pom.xml    .
RUN mvn dependency:go-offline -B

# Copy source code and build the application, skipping tests for faster builds.
COPY src        ./src
RUN mvn clean package -DskipTests

# ------------------------------------------------------------------------------
# Stage 2: Runtime
# This stage creates the final, minimal image to run the application.
# ------------------------------------------------------------------------------
FROM eclipse-temurin:25-jre-alpine AS runtime

WORKDIR /app

# Copy application JAR file from the builder stage
COPY --from=builder     /app/target/*.jar           ./app.jar


EXPOSE 8080

ENTRYPOINT ["java", "-jar", "./app.jar"]
