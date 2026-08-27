#!/bin/sh

# TEST IN WORDPRESS: docker exec -it wordpress wp redis status --allow-root

set -e

REDIS_PORT="${REDIS_PORT:-6379}"

envsubst '$REDIS_PORT' < /etc/redis/redis.conf.template > /etc/redis/redis.conf

exec "$@"
