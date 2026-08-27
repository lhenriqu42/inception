#!/bin/sh
set -e

PORTAINER_PORT="${PORTAINER_PORT:-9000}"

if [ ! -f /run/secrets/portainer_password ]; then
    echo "Portainer password secret file not found!"
    exit 1
fi

exec /usr/local/bin/portainer \
    -H unix:///var/run/docker.sock \
    --bind ":${PORTAINER_PORT}" \
    --admin-password-file /run/secrets/portainer_password