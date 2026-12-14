# syntax=docker/dockerfile:1

# Release of jlesage/docker-jdownloader-2 (JDownloader, Java and its window in the browser)
ARG JD_IMAGE_VERSION=latest
FROM jlesage/jdownloader-2:${JD_IMAGE_VERSION}

ARG JD_IMAGE_VERSION
ARG BUILD_REVISION=dev

LABEL org.opencontainers.image.title="JDownloader 2 Web" \
      org.opencontainers.image.description="JDownloader 2 with a phone-friendly web interface, built for Unraid" \
      org.opencontainers.image.source="https://github.com/riseitG/docker-jdownloader2" \
      org.opencontainers.image.licenses="MIT"

# VNC clients could connect without a login, so that port is off (-1)
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    VNC_LISTENING_PORT=-1 \
    WEB_USERNAME= \
    WEB_PASSWORD= \
    JDWEB_PORT=30500 \
    JDWEB_DATA=/config/webui \
    JDWEB_FOLDERS="Downloads=/output"

RUN add-pkg python3

COPY app /app
COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/enable-api.sh /etc/cont-init.d/60-enable-api.sh
COPY docker/webui.sh /etc/services.d/webui/run

# The base image starts /startapp.sh; ours goes in front of it
RUN mv /startapp.sh /startapp-jdownloader.sh
COPY docker/startapp.sh /startapp.sh

RUN chmod 755 /entrypoint.sh /startapp.sh /etc/cont-init.d/60-enable-api.sh /etc/services.d/webui/run \
 && touch /etc/services.d/webui/respawn /etc/services.d/default/webui.dep \
 && echo "$JD_IMAGE_VERSION" > /app/JD_IMAGE_VERSION \
 && echo "$BUILD_REVISION" > /app/BUILD_REVISION

EXPOSE 30500

HEALTHCHECK --interval=60s --timeout=5s --start-period=30s \
  CMD curl -fsS -o /dev/null "http://127.0.0.1:${JDWEB_PORT:-30500}/healthz" || exit 1

CMD ["/entrypoint.sh"]
