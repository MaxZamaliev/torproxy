FROM alpine AS downloader
RUN set -eu ; \
    apk add curl ;\
    wget $(curl -s https://api.github.com/repos/ValdikSS/tor-relay-scanner/releases/latest | grep 'browser_' | cut -d\" -f4 | grep 'pyz') --output-document /tmp/tor-relay-scanner.pyz


FROM debian:bookworm-slim
LABEL org.opencontainers.image.authors="zamal@inbox.ru"
ENV HOME="/app"

RUN set -eu ; \
    rm -f /etc/apt/sources.list.d/debian.sources ; \
    echo "deb http://mirror.yandex.ru/debian/ bookworm main" > /etc/apt/sources.list.d/yandex.list ; \
    echo "deb http://mirror.yandex.ru/debian-security bookworm-security main contrib" >> /etc/apt/sources.list.d/yandex.list ; \
    echo "deb http://mirror.yandex.ru/debian/ bookworm-updates main contrib" >> /etc/apt/sources.list.d/yandex.list ; \
    apt-get update ; \
    apt-get install -y --no-install-recommends \
        tor \
        tor-geoipdb \
        privoxy \
        obfs4proxy \
        python3 \
        curl \
        ca-certificates \
    ; \
    rm -rf /var/lib/apt/lists/* ; \
    echo "ExcludeNodes {ru}, {ua}, {by}\nSafeLogging 1\nClientTransportPlugin obfs4 exec /usr/bin/obfs4proxy\n%include /app/torrc.bridges" > /etc/tor/torrc ; \
    echo "listen-address 0.0.0.0:3128\nforward-socks5t / 127.0.0.1:9050 .\n" > /etc/privoxy/config ; \
    chmod -R -s /usr/bin/* /usr/sbin

COPY --from=downloader --chown=root:root --chmod=755 /tmp/tor-relay-scanner.pyz /opt/tor-relay-scanner.pyz
COPY --chown=root:root --chmod=755 docker_entrypoint.sh /docker_entrypoint.sh

USER nobody
WORKDIR /app
EXPOSE 3128
HEALTHCHECK --interval=60s --timeout=10s --start-period=60s --retries=3 CMD curl --proxy "http://localhost:3128" "https://ident.me" || exit 1
CMD ["/docker_entrypoint.sh"]
