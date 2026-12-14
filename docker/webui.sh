#!/bin/sh
# Service "webui": runs as USER_ID/GROUP_ID, restarted by the init system if it ends
exec python3 /app/server.py
