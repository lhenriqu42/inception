#!/bin/sh
set -e

ADMINER_PORT="${ADMINER_PORT:-8080}"

exec "php82" "-S" "0.0.0.0:${ADMINER_PORT}" "-t" "/var/www/adminer"