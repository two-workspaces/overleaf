#!/bin/bash
# Railway: check the settings before anything starts. A missing secret, a weak admin
# password or a missing volume gets a page that says what to fix (nginx alone, answering
# 200 on /status for the healthcheck) instead of a crash loop or an open instance.
# Railway flattens image layers and drops deletions, which brings back the .patch files
# upstream's hotfix layers applied and removed. nginx loads everything in sites-enabled
# and refuses to start on them ("unknown directive ---").
rm -f /etc/nginx/sites-enabled/*.patch /etc/nginx/sites-enabled/*.orig

# PORT=80 tells Railway where nginx listens, but Overleaf's history-v1 service also reads
# PORT and would then try to take nginx's port instead of its own 3100. my_init hands
# every later init script and runit service the variables in /etc/container_environment.
rm -f /etc/container_environment/PORT

notice() {
	local title=$1 body=$2
	echo "railway: $title. $body" | sed 's/<[^>]*>//g'
	mkdir -p /tmp/notice
	cat >/tmp/notice/index.html <<PAGE
<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Overleaf: ${title}</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:40em;margin:4em auto;padding:0 1em">
<h1>${title}</h1>
<p>${body}</p>
<p>Overleaf was not started, and the data on the volume is untouched.</p>
</body>
PAGE
	# my_init waits on this script, so nothing after it runs; nginx serves the page.
	exec nginx -c /etc/nginx/railway-notice.conf -g 'daemon off;'
}

if [ -n "${RAILWAY_ENVIRONMENT:-}" ] && [ "${VOLUME_CHECK:-true}" != false ] \
	&& ! awk '$2 == "/var/lib/overleaf" { found = 1 } END { exit !found }' /proc/self/mounts; then
	notice "Attach a volume at /var/lib/overleaf" "Overleaf keeps uploaded files, project history and compile output under <code>/var/lib/overleaf</code>, and this service has no volume there, so they would be lost at the next redeploy. Right-click the service on the Railway canvas, choose <b>Attach volume</b>, set the mount path to <code>/var/lib/overleaf</code>, and redeploy. (<code>VOLUME_CHECK=false</code> skips this check.)"
fi

for v in OVERLEAF_SESSION_SECRET OVERLEAF_INVITE_TOKEN_SECRET; do
	val="${!v:-}"
	if [ ${#val} -lt 32 ]; then
		notice "Set $v" "The service variable <b>$v</b> is empty or shorter than 32 characters. Overleaf signs logins (session secret) and project invitations (invite token secret) with it, and it has to stay the same across redeploys. Set it to a long random value (the template generates one) and redeploy."
	fi
done

if [ -z "${OVERLEAF_MONGO_URL:-}" ] || [ -z "${OVERLEAF_REDIS_HOST:-}" ]; then
	notice "Connect the databases" "<b>OVERLEAF_MONGO_URL</b> or <b>OVERLEAF_REDIS_HOST</b> is empty. The template wires them to its MongoDB and Redis services. Set them back and redeploy."
fi

# Overleaf runs about a dozen Node.js services: ~1.2 GB in use at rest. Under ~1.5 GB they
# are killed and restarted in a loop and the site never comes up (tested at 1 GB).
mem=$(cat /sys/fs/cgroup/memory.max 2>/dev/null || echo max)
if [ "${MEMORY_CHECK:-true}" != false ] && [[ "$mem" =~ ^[0-9]+$ ]] && [ "$mem" -lt 1500000000 ]; then
	notice "Overleaf needs at least 2 GB of memory" "This service may use only $((mem / 1048576)) MB. Overleaf runs about a dozen services that use about 1.2 GB together before anyone compiles, so it can't start here. Raise the service's memory limit to 2 GB or more (Railway's Hobby plan or above; the Free and Trial plans stop at 0.5 and 1 GB), then redeploy. (<code>MEMORY_CHECK=false</code> skips this check.)"
fi

email="${OVERLEAF_ADMIN_EMAIL:-}"
pass="${OVERLEAF_ADMIN_PASSWORD:-}"
if ! [[ "$email" =~ ^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$ ]] || [ ${#pass} -lt 12 ]; then
	notice "Set the administrator's email and password" "<b>OVERLEAF_ADMIN_EMAIL</b> must be an email address and <b>OVERLEAF_ADMIN_PASSWORD</b> at least 12 characters. They become the first administrator's login when the instance starts for the first time (later changes have no effect: change the password in Overleaf). Fix them and redeploy."
fi
exit 0
