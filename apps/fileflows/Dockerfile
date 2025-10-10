# syntax=docker/dockerfile:1

FROM docker.io/library/alpine:3.22.2 AS fileflows-download
ARG VERSION

USER root
WORKDIR /app

RUN \
    apk add --no-cache \
        ca-certificates \
        curl \
        unzip \
    && curl -fsSL "https://fileflows.com/downloads/Zip/${VERSION}" -o /tmp/fileflows.zip \
    && unzip /tmp/fileflows.zip -d /app \
    # Init directories
    && mkdir -p /app/Plugins /app/DockerMods /app/common \
        /app/Logs /app/ManuallyAdded /app/Templates /app/Data/Data \
    && chown -R nobody:nogroup /app \
    && chmod -R 755 /app \
    # Clean up image
    && rm -rf /tmp/* /app/{FlowRunner,Node,Server}/runtimes \
        /app/{FlowRunner,Node,Server}/*.exe /app/Server/Nodes /app/*.* \
    && apk del \
        ca-certificates \
        curl \
        unzip

FROM docker.io/library/ubuntu:24.04 AS runtime
ARG TARGETARCH
ARG VENDOR
ARG VERSION
ARG FFMPEG_VERSION

ENV DEBIAN_FRONTEND="noninteractive" \
    UMASK="0002" \
    TZ="Etc/UTC"

ENV NVIDIA_DRIVER_CAPABILITIES="compute,video,utility" \
    NVIDIA_VISIBLE_DEVICES="all" \
    DOTNET_CLI_TELEMETRY_OPTOUT=true \
    # Default run mode: server='0' node='1'
    FFNODE="0" \
    # Default port: 5000
    PORT="5000" \
    BASE_DIR="/app/Data"

USER root
WORKDIR /app

COPY --from=fileflows-download /app /app

# hadolint ignore=DL3008,DL3015,SC2039,SC2086
RUN \
    apt-get update && apt-get install -y --no-install-recommends --no-install-suggests \
        # Can uninstall before build
        curl \
        gnupg \
        jq \
        # Needed for FF to run
        aspnetcore-runtime-8.0 \
        ca-certificates \
        catatonit \
        libfontconfig1 \
        libfreetype6 \
        pciutils \
    # Install ffmpeg
    && VERSION_CODENAME=$(grep VERSION_CODENAME /etc/os-release | cut -d= -f2) \
    # Find correct url to download
    && re="${VERSION_CODENAME}.*${TARGETARCH}.*\\.deb$" \
    && url="$(curl -sSL https://api.github.com/repos/lawrencecurtis/ffmpeg-fileflows-edition/releases/tags/${FFMPEG_VERSION} \
        | jq -r --arg re "$re" '.assets[] | select(.name | test($re; "i")) | .browser_download_url' \
        | head -n1)" \
    && echo "\nComputed URL: $url\n" \
    && curl -L -o /tmp/fileflows-ffmpeg.deb "$url" \
    && apt-get install -y --no-install-recommends --no-install-suggests \
        /tmp/fileflows-ffmpeg.deb \
    # ffmpeg link
    && ln -s /usr/lib/ffmpeg-fileflows-edition/ffmpeg /usr/local/bin/ffmpeg \
    && ln -s /usr/lib/ffmpeg-fileflows-edition/ffmpeg /usr/local/bin/ffmpeg7 \
    && ln -s /usr/lib/ffmpeg-fileflows-edition/ffprobe /usr/local/bin/ffprobe \
    && ln -s /usr/lib/ffmpeg-fileflows-edition/dovi_tool /usr/local/bin/dovi_tool \
    # Clean up unnecessary packages
    && apt-get purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false \
        curl \
        gnupg \
        jq \
    && apt-get autoremove -y \
    && apt-get clean \
    # Clean up image
    && rm -rf /var/lib/apt/lists/* /tmp/* \
    # i18n hack
    && mkdir -p /var/tmp/i18n && mv /app/Server/wwwroot/i18n/* /var/tmp/i18n

COPY . /
RUN chmod +x /entrypoint.sh

USER nobody:nogroup
VOLUME ["/app/Data"]

ENTRYPOINT ["/usr/bin/catatonit", "--", "/entrypoint.sh"]
