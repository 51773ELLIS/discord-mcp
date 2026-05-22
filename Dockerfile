FROM maven:3.9.6-amazoncorretto-17 AS build

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn clean package -DskipTests

FROM amazoncorretto:17-alpine

WORKDIR /app

COPY --from=build /app/target/*.jar app.jar

ENV SPRING_PROFILES_ACTIVE=http
ENV DISCORD_TOKEN=""
ENV DISCORD_GUILD_ID=""
ENV PORT=8085

EXPOSE 8085

HEALTHCHECK --interval=30s --timeout=3s --start-period=30s --retries=3 \
  CMD sh -c 'wget -q -O - "http://127.0.0.1:${PORT:-8085}/actuator/health" | grep -q "\"status\":\"UP\""' || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
