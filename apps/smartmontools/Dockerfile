# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.22.2@sha256:4b7ce07002c69e8f3d704a9c5d6fd3053be500b7f1c69fc0d80990c2ad8dd412

ARG VERSION

ENV UMASK="0002" \
    TZ="Etc/UTC"

USER root

RUN apk add --no-cache \
    smartmontools=${VERSION}

ENTRYPOINT ["sh", "-c"]
CMD ["sleep infinity"]
