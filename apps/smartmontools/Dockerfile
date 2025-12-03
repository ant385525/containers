# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.23.0@sha256:51183f2cfa6320055da30872f211093f9ff1d3cf06f39a0bdb212314c5dc7375

ARG VERSION

ENV UMASK="0002" \
    TZ="Etc/UTC"

USER root

RUN apk add --no-cache \
    smartmontools=${VERSION}

ENTRYPOINT ["sh", "-c"]
CMD ["sleep infinity"]
