ARG VERSION

FROM ghcr.io/cloudnative-pg/postgresql:$VERSION-bookworm

ARG VERSION
ARG TARGETARCH

# drop to root to install packages
USER root
ADD https://github.com/tensorchord/VectorChord/releases/download/0.5.3/postgresql-${VERSION}-vchord_0.5.3-1_$TARGETARCH.deb /tmp/vchord.deb
RUN apt-get install -y /tmp/vchord.deb && rm -f /tmp/vchord.deb

USER postgres
