# syntax=docker/dockerfile:1
#
# Albedo's auth runtime image: the pinned eXplosion release jar plus the Albedo configuration in
# ./config. Build from this directory: docker build -t albedo-auth .
# EXPLOSION_VERSION defaults to the release tag in the EXPLOSION_VERSION file.

FROM alpine:3.22 AS artifact

ARG EXPLOSION_VERSION=
ARG EXPLOSION_REPOSITORY=pulbhaba/eXplosion

COPY EXPLOSION_VERSION /tmp/EXPLOSION_VERSION

RUN set -eux; \
    apk add --no-cache ca-certificates curl; \
    version="${EXPLOSION_VERSION:-$(tr -d '[:space:]' < /tmp/EXPLOSION_VERSION)}"; \
    asset="explosion-${version}.jar"; \
    base_url="https://github.com/${EXPLOSION_REPOSITORY}/releases/download/${version}"; \
    curl -fsSL -o "/tmp/${asset}" "${base_url}/${asset}"; \
    curl -fsSL -o "/tmp/${asset}.sha256" "${base_url}/${asset}.sha256"; \
    expected="$(awk '{print $1}' "/tmp/${asset}.sha256")"; \
    cd /tmp; \
    printf '%s  %s\n' "${expected}" "${asset}" | sha256sum -c -; \
    cp "/tmp/${asset}" /app.jar

FROM eclipse-temurin:17-jre-alpine

# Apply Alpine security fixes published after the base image was built.
RUN apk upgrade --no-cache

WORKDIR /app

COPY --from=artifact /app.jar /app/app.jar
# Spring Boot reads ./config/ relative to the working directory, so application-albedo.properties
# applies whenever the albedo profile is active.
COPY config/ /app/config/

EXPOSE 8080

# BusyBox wget ships with the Alpine base image; it exits non-zero on any non-2xx response.
HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/actuator/health/liveness || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
