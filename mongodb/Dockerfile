# MongoDB as a single-node replica set (Overleaf needs transactions and change streams).
FROM mongo:8.0.38
COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
COPY rs-setup.js /usr/local/share/rs-setup.js
ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
