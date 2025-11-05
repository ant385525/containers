ARG VERSION
FROM ghcr.io/dispatcharr/dispatcharr:${VERSION} AS upstream

FROM docker.io/library/ubuntu:24.04
ARG TARGETARCH
ARG VENDOR
ARG VERSION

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
    NVIDIA_DRIVER_CAPABILITIES="compute,video,utility" \
    NVIDIA_VISIBLE_DEVICES="all"

ENV DB_ENGINE='sqlite' \
    DISPATCHARR_PORT=9191 \
    DISPATCHARR_VERSION=${VERSION} \
    DISPATCHARR_TIMESTAMP="$(date -u +%Y%m%d%H%M%S)" \
    TZ="Etc/UTC"

USER root
COPY --from=upstream /app /tmp/app
WORKDIR /app
COPY . /app

RUN \
    # Clean up app
    mkdir -p /etc/comskip \
    && mv /tmp/app/docker/comskip.ini /etc/comskip/ \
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
        software-properties-common \
    && add-apt-repository ppa:deadsnakes/ppa \
    && VERSION_CODENAME=$(grep VERSION_CODENAME /etc/os-release | cut -d= -f2) \
    && curl -fsSL https://repo.jellyfin.org/jellyfin_team.gpg.key \
        | gpg --dearmor -o /etc/apt/trusted.gpg.d/jellyfin_team.gpg \
    && echo "deb [arch=${TARGETARCH}] https://repo.jellyfin.org/ubuntu ${VERSION_CODENAME} main" \
        > /etc/apt/sources.list.d/jellyfin.list \
    && apt-get update && apt-get install -y --no-install-recommends --no-install-suggests \
        catatonit \
        comskip \
        python3.13 \
        python3-pip \
        jellyfin-ffmpeg7 \
        tzdata \
    && ln -sf /usr/lib/jellyfin-ffmpeg/ffmpeg /usr/local/bin/ffmpeg \
    && ln -sf /usr/lib/jellyfin-ffmpeg/ffprobe /usr/local/bin/ffprobe \
    && ln -sf /usr/bin/python3.13 /usr/bin/python \
    && ln -sf /usr/bin/python3.13 /usr/bin/python3 \
    # replace uwsgi/nginx stack with starlette wrapper.py
    && sed -i '/^uwsgi/d' /app/requirements.txt \
    && echo starlette >> /app/requirements.txt \
    && python -m pip install uv \
    && python -m uv pip install --index-strategy unsafe-best-match --requirement /app/requirements.txt \
    && python -m pip uninstall --yes uv \
    && apt-get purge -y --auto-remove \
        curl \
        gnupg \
        software-properties-common \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /app/requirements.txt /tmp/* \
    && chown -R root:root /app \
    && chmod -R 0775 /app \
    # Setup env
    && python manage.py collectstatic --noinput \
    && sed -i "s|^__timestamp__ = .*|__timestamp__ = '${DISPATCHARR_TIMESTAMP}'|" /app/version.py \
    && mkdir -p \
        /data/db \
        /data/recordings \
        /data/uploads/m3us \
        /data/uploads/epgs \
        /data/m3us \
        /data/epgs \
        /data/plugins \
        /data/logos \
        /data/db \
    && chown -R nobody:nogroup /data \
    && chmod -R 755 /data \
    && chmod +x /app/entrypoint.sh

USER nobody:nogroup
VOLUME ["/data"]

ENTRYPOINT ["/usr/bin/catatonit", "--", "/app/entrypoint.sh"]
