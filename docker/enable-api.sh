#!/bin/sh
# Runs at every start, after the base image has put JDownloader's default settings in
# place and before JDownloader starts: switches on the local API the web interface uses.
set -u

mkdir -p /config/webui
marker=/config/webui/.autoconfirm-set

# The shorter wait before "Start right away" links start is only set once, so it can
# be changed in JDownloader afterwards.
if [ -f "$marker" ]; then
  python3 /app/setup_jd.py /config --no-autoconfirm
else
  python3 /app/setup_jd.py /config && touch "$marker"
fi || echo "WARNING: could not switch on JDownloader's local API, the web interface will not work."

chown -R "$USER_ID:$GROUP_ID" /config/webui || true
