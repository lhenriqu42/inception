#!/bin/sh
set -e

DOMAIN_NAME="${DOMAIN_NAME:-lhenriqu.42.fr}"
WEB_PORT="${WEB_PORT:-443}"
WP_PORT="${WP_PORT:-5050}"

# BONUS PART
ADMINER_PORT="${ADMINER_PORT:-8080}"
PORTAINER_PORT="${PORTAINER_PORT:-9000}"

envsubst '${WEB_PORT} ${DOMAIN_NAME} ${WP_PORT} ${ADMINER_PORT} ${PORTAINER_PORT}' < /etc/nginx/nginx.conf.template > /etc/nginx/nginx.conf

if [ ! -f /etc/nginx/ssl/nginx-selfsigned.crt ]; then
    echo "Generating self-signed SSL certificate..."
    envsubst '${DOMAIN_NAME}' < /etc/nginx/ssl/openssl.conf.template > /etc/nginx/ssl/openssl.conf
    openssl req -config /etc/nginx/ssl/openssl.conf -new -x509 -sha256 -newkey rsa:2048 -nodes -batch \
        -keyout /etc/nginx/ssl/nginx-selfsigned.key -days 365 -out /etc/nginx/ssl/nginx-selfsigned.crt
fi
echo "Nginx is starting..."
exec "$@"
