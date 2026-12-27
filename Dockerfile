# ---------- Build stage ----------
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build

# Сначала копируем только pom.xml — слой с зависимостями кэшируется
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Затем копируем исходники и собираем
COPY src ./src
RUN mvn clean package -DskipTests -B

# ---------- Runtime stage ----------
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Копируем только готовый JAR из build-stage
COPY --from=build /build/target/hello-ci.jar /app/hello-ci.jar

# Команда запуска приложения
ENTRYPOINT ["java", "-jar", "/app/hello-ci.jar"]