FROM amazoncorretto:17-alpine-jdk AS build
WORKDIR /workspace
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
COPY src/ src/
RUN ./mvnw -B package -Dspring.docker.compose.enabled=false

RUN apk add --no-cache binutils && jlink \
    --add-modules java.base,java.desktop,java.instrument,java.management,java.naming,java.net.http,java.security.jgss,java.sql,jdk.crypto.ec,jdk.management,jdk.unsupported \
    --strip-debug --no-header-files --no-man-pages --compress=2 --output /opt/runtime

FROM alpine:3.23
RUN apk add --no-cache libstdc++
COPY --from=build /opt/runtime /opt/runtime
WORKDIR /app
COPY --from=build /workspace/target/*.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["/opt/runtime/bin/java", "-jar", "app.jar"]
