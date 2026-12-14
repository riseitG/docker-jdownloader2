#!/bin/sh
# JDownloader writes all environment variables to its log files: keep the password out.
unset WEB_PASSWORD WEB_AUTHENTICATION_PASSWORD VNC_PASSWORD
exec /startapp-jdownloader.sh "$@"
