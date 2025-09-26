# syntax=docker/dockerfile:1

FROM docker.io/library/debian:bullseye-slim AS extract

ARG VERSION
ARG TARGETARCH
ARG PG_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fL "https://github.com/tensorchord/VectorChord/releases/download/${VERSION}/postgresql-${PG_VERSION}-vchord_${VERSION}-1_${TARGETARCH}.deb" \
        -o /tmp/vchord.deb \
    && mkdir -p /tmp/vchord /out/lib /out/share/extension \
    && dpkg-deb -x /tmp/vchord.deb /tmp/vchord \
    && cp -av "/tmp/vchord/usr/lib/postgresql/${PG_VERSION}/lib/"*vchord*.so /out/lib/ \
    && cp -av "/tmp/vchord/usr/share/postgresql/${PG_VERSION}/extension/"*vchord* /out/share/extension/ \
    && rm -rf /tmp/*

FROM scratch
COPY --from=extract /out/ /
