#!/bin/bash
set -e

# Render sets PORT dynamically (default 10000). Reconfigure Apache to listen on $PORT.
LISTEN_PORT="${PORT:-80}"
sed -i "s/Listen 80/Listen ${LISTEN_PORT}/g" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${LISTEN_PORT}>/g" /etc/apache2/sites-available/000-default.conf

# Keep PHP + Apache within Render Free Tier (512 MB RAM)
cat > /usr/local/etc/php/conf.d/99-render-memory.ini <<'EOF'
opcache.memory_consumption=64
memory_limit=192M
EOF

if [ -f /etc/apache2/mods-available/mpm_prefork.conf ]; then
  cat > /etc/apache2/mods-available/mpm_prefork.conf <<'EOF'
<IfModule mpm_prefork_module>
    StartServers            2
    MinSpareServers         2
    MaxSpareServers         4
    MaxRequestWorkers       10
    MaxConnectionsPerChild  50
</IfModule>
EOF
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"
