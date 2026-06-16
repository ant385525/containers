# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.24.1@sha256:28bd5fe8b56d1bd048e5babf5b10710ebe0bae67db86916198a6eec434943f8b

ARG VERSION

ENV UMASK="0002" \
    TZ="Etc/UTC"

USER root

RUN apk add --no-cache \
    smartmontools=${VERSION}

ENTRYPOINT ["sh", "-c"]
CMD ["sleep infinity"]
