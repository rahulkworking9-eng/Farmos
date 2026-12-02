#!/bin/bash
set -e

# Render sets PORT dynamically (default 10000). Reconfigure Apache to listen on $PORT.
LISTEN_PORT="${PORT:-80}"
sed -i "s/Listen 80/Listen ${LISTEN_PORT}/g" /etc/apache2/ports.conf
sed -i "s/<VirtualHost \*:80>/<VirtualHost *:${LISTEN_PORT}>/g" /etc/apache2/sites-available/000-default.conf

exec /usr/local/bin/docker-entrypoint.sh "$@"
