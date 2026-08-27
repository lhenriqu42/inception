#!/bin/sh
set -e

FTP_USER="${FTP_USER:-ftpuser}"
FTP_PASSWORD=$(cat /run/secrets/ftp_password)

FTP_PORT="${FTP_PORT:-2121}"
FTP_PASV_MIN_PORT="${FTP_PASV_MIN_PORT:-21000}"
FTP_PASV_MAX_PORT="${FTP_PASV_MAX_PORT:-21010}"

envsubst '${FTP_PORT},${FTP_PASV_MIN_PORT},${FTP_PASV_MAX_PORT}' < /etc/vsftpd/vsftpd.conf.template > /etc/vsftpd/vsftpd.conf

if ! id "$FTP_USER" > /dev/null 2>&1; then
    adduser -D -h /var/www/html -s /bin/sh "$FTP_USER"
    echo "$FTP_USER:$FTP_PASSWORD" | chpasswd
fi

exec "$@"
