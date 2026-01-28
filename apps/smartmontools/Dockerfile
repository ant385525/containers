# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.23.3@sha256:25109184c71bdad752c8312a8623239686a9a2071e8825f20acb8f2198c3f659

ARG VERSION

ENV UMASK="0002" \
    TZ="Etc/UTC"

USER root

RUN apk add --no-cache \
    smartmontools=${VERSION}

ENTRYPOINT ["sh", "-c"]
CMD ["sleep infinity"]
