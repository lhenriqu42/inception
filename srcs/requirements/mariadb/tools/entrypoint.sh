#!/bin/sh
set -e

SQL_DATABASE="${SQL_DATABASE:-wpdb}"
SQL_USER="${SQL_USER:-lhenriqu}"
DB_PORT="${DB_PORT:-3306}"

SQL_PASSWORD="$(cat /run/secrets/db_password)"
SQL_ROOT_PASSWORD="$(cat /run/secrets/db_root_password)"

DATA_DIR="/var/lib/mysql"

if [ ! -d "$DATA_DIR/mysql" ]; then
    echo "Initializing MariaDB data directory..."

    mariadb-install-db \
        --user=mysql \
        --datadir="$DATA_DIR"

    cat << EOF > /tmp/init.sql
FLUSH PRIVILEGES;

ALTER USER 'root'@'localhost'
IDENTIFIED BY '${SQL_ROOT_PASSWORD}';

CREATE USER IF NOT EXISTS 'root'@'127.0.0.1'
IDENTIFIED BY '${SQL_ROOT_PASSWORD}';

GRANT ALL PRIVILEGES ON *.*
TO 'root'@'127.0.0.1'
WITH GRANT OPTION;

CREATE USER IF NOT EXISTS 'root'@'%'
IDENTIFIED BY '${SQL_ROOT_PASSWORD}';

GRANT ALL PRIVILEGES ON *.*
TO 'root'@'%'
WITH GRANT OPTION;

CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;

CREATE USER IF NOT EXISTS '${SQL_USER}'@'%'
IDENTIFIED BY '${SQL_PASSWORD}';

GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.*
TO '${SQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF

    echo "Executing bootstrap configuration..."

    mariadbd \
        --user=mysql \
        --datadir="$DATA_DIR" \
        --bootstrap < /tmp/init.sql

    rm -f /tmp/init.sql

    echo "MariaDB configuration bootstrap completed successfully."
else
    echo "MariaDB storage directory already initialized. Skipping bootstrap."
fi

echo "Starting MariaDB engine..."

exec mariadbd \
    --user=mysql \
    --datadir="$DATA_DIR" \
    --port="$DB_PORT" \
    --console