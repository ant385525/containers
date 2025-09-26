# syntax=docker/dockerfile:1

FROM docker.io/library/rust:1.89-bullseye AS builder

ARG VERSION
ARG PG_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl gnupg lsb-release make pkg-config software-properties-common \
        postgresql-common \
    # Add postgres apt repo to install postgres-server-dev
    && /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y \
    && apt-get update && apt-get install -y --no-install-recommends \
        postgresql-server-dev-${PG_VERSION} \
    && rm -rf /var/lib/apt/lists/*

# Install clang-16
RUN curl -fsSL https://apt.llvm.org/llvm.sh | bash -s -- 16 \
  && apt-get update && apt-get install -y --no-install-recommends \
      libclang-16-dev gcc \
  && rm -rf /var/lib/apt/lists/*

# Build and extract only the extension
ENV CC=/usr/bin/clang-16 \
    CXX=/usr/bin/clang++-16 \
    PG_CONFIG=/usr/lib/postgresql/${PG_VERSION}/bin/pg_config \
    PGRX_PG_CONFIG_PATH=/usr/lib/postgresql/${PG_VERSION}/bin/pg_config
RUN mkdir -p /tmp/build \
    && curl -fsSL "https://github.com/tensorchord/VectorChord/archive/refs/tags/${VERSION}.tar.gz" \
        | tar -xz -C /tmp/build --strip-components=1 \
    && cd /tmp/build \
    && make PG_CONFIG=${PG_CONFIG} CC=${CC} build \
    && make PG_CONFIG=${PG_CONFIG} CC=${CC} install \
    && mkdir -p /out/lib /out/share/extension \
    && cp -a /usr/lib/postgresql/${PG_VERSION}/lib/*vchord*.so /out/lib/ \
    && cp -a /usr/share/postgresql/${PG_VERSION}/extension/*vchord* /out/share/extension/ \
    # cleanup
    && cd / && rm -rf /tmp/*


FROM scratch

COPY --from=builder /out/lib/ /extensions/vchord/lib/
COPY --from=builder /out/share/extension/ /extensions/vchord/share/extension/
