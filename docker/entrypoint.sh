#!/bin/sh
# Turns WEB_USERNAME / WEB_PASSWORD into one login for both pages (the web interface
# and JDownloader's own window), then hands over to the init system of the base image.
set -eu

if [ -n "${WEB_PASSWORD:-}" ]; then
  if [ "${#WEB_PASSWORD}" -lt 8 ]; then
    echo "ERROR: WEB_PASSWORD must be at least 8 characters long." >&2
    exit 1
  fi
  export WEB_USERNAME="${WEB_USERNAME:-admin}"
  export WEB_AUTHENTICATION=1
  export WEB_AUTHENTICATION_ALLOW_INSECURE=1
  export WEB_AUTHENTICATION_USERNAME="$WEB_USERNAME"
  export WEB_AUTHENTICATION_PASSWORD="$WEB_PASSWORD"
  # The base image only ever adds logins to this file: start fresh, so that a
  # former user name or password stops working.
  rm -f /config/webauth-htpasswd
else
  echo "WEB_PASSWORD is not set: the web interface asks for the setup code from this log"
  echo "on the first visit, and the JDownloader window (port 5800) is not reachable."
  export WEB_LOCALHOST_ONLY=1
fi

echo "Web build $(cat /app/BUILD_REVISION 2>/dev/null || echo dev), base image $(cat /app/JD_IMAGE_VERSION 2>/dev/null || echo unknown)"
exec /init
