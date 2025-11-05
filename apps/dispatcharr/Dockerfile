ARG VERSION
FROM ghcr.io/dispatcharr/dispatcharr:${VERSION} AS upstream

FROM docker.io/library/ubuntu:24.04
ARG TARGETARCH
ARG VENDOR
ARG VERSION
ARG DISPATCHARR_TIMESTAMP

ENV DEBIAN_FRONTEND="noninteractive" \
    CRYPTOGRAPHY_DONT_BUILD_RUST=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_ROOT_USER_ACTION=ignore \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_NO_CACHE=true \
    UV_SYSTEM_PYTHON=true \
    UV_BREAK_SYSTEM_PACKAGES=true \
    NVIDIA_DRIVER_CAPABILITIES="compute,video,utility" \
    NVIDIA_VISIBLE_DEVICES="all"

# DB_ENGINE is postgres UNLESS set explicitly to 'sqlite'
ENV DB_ENGINE='sqlite' \
    DISPATCHARR_PORT=9191 \
    DISPATCHARR_VERSION=${VERSION} \
    DISPATCHARR_TIMESTAMP=${DISPATCHARR_TIMESTAMP} \
    TZ="Etc/UTC"

USER root
COPY --from=upstream /app /tmp/app
WORKDIR /app
COPY . /app

RUN \
    # Clean up app
    # comskip.ini hardcoded to /app/docker/comskip.ini in some places
    mkdir -p /app/docker \
    && mv /tmp/app/docker/comskip.ini /app/docker/ \
    && rm -rf \
        /tmp/app/.gitattributes \
        /tmp/app/.github \
        /tmp/app/.idea \
        /tmp/app/*.png \
        /tmp/app/*.md \
        /tmp/app/debian_install.sh \
        /tmp/app/docker \
    && mv /tmp/app/* /app \
    && apt-get update && apt-get install -y --no-install-recommends --no-install-suggests \
        # Can be uninstalled
        curl \
        gnupg \
        # Runtime
        ca-certificates \
        catatonit \
        comskip \
        python3 \
        python3-pip \
        tzdata \
    # Jellyfin-ffmpeg for ffmpeg, hw drivers
    && VERSION_CODENAME=$(grep VERSION_CODENAME /etc/os-release | cut -d= -f2) \
    && curl -fsSL https://repo.jellyfin.org/jellyfin_team.gpg.key \
        | gpg --dearmor -o /etc/apt/trusted.gpg.d/jellyfin_team.gpg \
    && echo "deb [arch=${TARGETARCH}] https://repo.jellyfin.org/ubuntu ${VERSION_CODENAME} main" \
        > /etc/apt/sources.list.d/jellyfin.list \
    && apt-get update && apt-get install -y --no-install-recommends --no-install-suggests \
        jellyfin-ffmpeg7 \
    && ln -sf /usr/lib/jellyfin-ffmpeg/ffmpeg /usr/local/bin/ffmpeg \
    && ln -sf /usr/lib/jellyfin-ffmpeg/ffprobe /usr/local/bin/ffprobe \
    # replace uwsgi/nginx stack with starlette wrapper.py
    && sed -i '/^uwsgi/d; /^daphne/d' /app/requirements.txt \
    && sed -i -E "/^[[:space:]]*['\"]daphne['\"],[[:space:]]*$/d" \
    && echo starlette >> /app/requirements.txt \
    && echo gunicorn >> /app/requirements.txt \
    && echo uvicorn >> /app/requirements.txt \
    && pip install uv \
    && uv pip install --index-strategy unsafe-best-match --requirement /app/requirements.txt \
    && pip uninstall --yes uv \
    && apt-get purge -y --auto-remove \
        curl \
        gnupg \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /app/requirements.txt /tmp/* \
    && chown -R root:root /app \
    && chmod -R 0775 /app \
    && sed -i "s|^__timestamp__ = .*|__timestamp__ = '${DISPATCHARR_TIMESTAMP}'|" /app/version.py \
    && mkdir /data \
    && chown -R nobody:nogroup /data \
    && chmod -R 755 /data \
    && chmod +x /app/entrypoint.sh

USER nobody:nogroup
ENTRYPOINT ["/usr/bin/catatonit", "--", "/app/entrypoint.sh"]
