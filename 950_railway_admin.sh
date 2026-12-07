#!/bin/bash
# Railway: create the first administrator after the migrations (900) and before runit
# starts the web server and nginx. If it fails, the container stops instead of serving an
# instance anyone could claim.
set -e
cd /overleaf/services/web
/sbin/setuser www-data node modules/server-ce-scripts/scripts/railway-admin.mjs
