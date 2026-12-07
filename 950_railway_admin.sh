#!/bin/bash
# Railway: create the first administrator after the migrations (900) and before runit
# starts the web server and nginx. If it fails, only a notice page is served (nginx alone),
# never an instance whose first visitor could claim it.
cd /overleaf/services/web
if ! /sbin/setuser www-data node modules/server-ce-scripts/scripts/railway-admin.mjs; then
	mkdir -p /tmp/notice
	cat >/tmp/notice/index.html <<'PAGE'
<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Overleaf: the administrator could not be created</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:40em;margin:4em auto;padding:0 1em">
<h1>The administrator could not be created</h1>
<p>Overleaf refused <b>OVERLEAF_ADMIN_EMAIL</b> or <b>OVERLEAF_ADMIN_PASSWORD</b>; the deploy logs (lines starting with <code>railway:</code>) say why. Fix the variable and redeploy.</p>
<p>Overleaf was not started, and the data on the volume is untouched.</p>
</body>
PAGE
	exec nginx -c /etc/nginx/railway-notice.conf -g 'daemon off;'
fi
