FROM alpine:3.22.4

RUN apk update && apk add --no-cache php82 php82-mysqli php82-session curl tini

WORKDIR /var/www/adminer

RUN curl -fLo index.php https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php

COPY ./tools/entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/entrypoint.sh"]