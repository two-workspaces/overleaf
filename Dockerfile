# Overleaf Community Edition's official image (all of Overleaf's services, TeX Live and
# nginx in one container), pinned to a release. The wrapper adds the LaTeX packages most
# documents need (upstream ships TeX Live's basic scheme), creates the first administrator
# from Railway variables before the web server starts, closes /launchpad, and shows a page
# that says what to fix instead of a crash loop.
FROM sharelatex/sharelatex:6.3.4

# Extra TeX Live packages and collections, installed at build. Setting the service variable
# TEXLIVE_PACKAGES replaces the list (scheme-full installs everything, about 4 GB more);
# "none" skips it. A mirror failure is logged and leaves the basic scheme in place.
ARG TEXLIVE_PACKAGES="collection-latexrecommended collection-latexextra collection-fontsrecommended collection-mathscience collection-pictures collection-bibtexextra"
ARG TEXLIVE_MIRROR=https://mirror.ctan.org/systems/texlive/tlnet
RUN set -u; \
	if [ "$TEXLIVE_PACKAGES" != none ] && [ -n "$TEXLIVE_PACKAGES" ]; then \
		tlmgr option docfiles 0 >/dev/null; tlmgr option srcfiles 0 >/dev/null; \
		if tlmgr --repository "$TEXLIVE_MIRROR" update --self >/tmp/tlmgr.log 2>&1 \
			&& tlmgr --repository "$TEXLIVE_MIRROR" install $TEXLIVE_PACKAGES >>/tmp/tlmgr.log 2>&1; then \
			echo "TeX Live: installed $TEXLIVE_PACKAGES"; tail -n 3 /tmp/tlmgr.log; \
		else \
			echo "WARNING: tlmgr could not install the extra packages; keeping TeX Live's basic scheme"; tail -n 20 /tmp/tlmgr.log; \
		fi; \
		rm -f /tmp/tlmgr.log; \
	fi; \
	tlmgr path add >/dev/null 2>&1 || true; \
	command -v latexmk && pdflatex --version | head -n 1

COPY railway-admin.mjs /overleaf/services/web/modules/server-ce-scripts/scripts/railway-admin.mjs
COPY --chmod=0755 050_railway_check.sh 950_railway_admin.sh /etc/my_init.d/
COPY railway-notice.conf /etc/nginx/railway-notice.conf

# nginx: also listen on IPv6 (Railway's private network and healthcheck use it), and never
# serve /launchpad, the page that lets the first visitor make themselves administrator.
RUN set -eux; \
	conf=/etc/nginx/sites-enabled/overleaf.conf; \
	sed -i 's/^\([[:space:]]*\)listen[[:space:]]\+80;/\1listen 80;\n\1listen [::]:80;/' "$conf"; \
	sed -i '0,/^[[:space:]]*location \/metrics {/s//\tlocation ^~ \/launchpad {\n\t\treturn 404;\n\t}\n\n&/' "$conf"; \
	grep -q 'listen \[::\]:80;' "$conf"; grep -q 'location ^~ /launchpad' "$conf"; \
	nginx -t -c /etc/nginx/railway-notice.conf

ENV OVERLEAF_BEHIND_PROXY=true \
	OVERLEAF_SECURE_COOKIE=true \
	NGINX_WORKER_PROCESSES=2 \
	OVERLEAF_TRUSTED_PROXY_IPS=loopback,100.64.0.0/10
