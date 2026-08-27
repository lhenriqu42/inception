# User Documentation

## What the Stack Provides

This project runs a small web platform made of several Docker services:

- **Nginx**: public web server, HTTPS termination, and reverse proxy.
- **WordPress**: website and content management system.
- **MariaDB**: database used by WordPress.
- **Redis**: object cache used by WordPress.
- **Adminer**: web interface for managing the MariaDB database.
- **Portainer**: web interface for managing the Docker environment.
- **FTP**: file transfer access to the WordPress files.

Nginx is the public entry point. Internal services communicate over the
private `inception_network` Docker bridge network.

## Start the Project

1. Open a terminal in the repository root.
2. Make sure Docker is running and the domain is mapped locally:

   ```text
   127.0.0.1 lhenriqu.42.fr
   ```

   Add this line to `/etc/hosts` if it is not already present.
3. Start the stack:

   ```bash
   make up
   ```

   The first start may take time because Docker images are built and WordPress
   and MariaDB initialize their data.

The website is available at:

```text
https://lhenriqu.42.fr
```

The Nginx certificate is self-signed, so a browser may show a security warning
on first access. This is expected for the local development setup.

## Administration Access

- WordPress administration: `https://lhenriqu.42.fr/wp-admin/`
- Database administration: `https://lhenriqu.42.fr/adminer/`
- Docker administration: `https://lhenriqu.42.fr/portainer/`

Use the WordPress administrator account for `/wp-admin/`. Adminer requires the
MariaDB database credentials. Portainer requires the password configured for
its administrator account.

The FTP server is available on port `21`. FTP passive connections use ports
`21000` through `21010`.

## Credentials

Credentials are stored as separate files in the repository's `secrets/`
directory:

| File | Used by |
| --- | --- |
| `db_root_password.txt` | MariaDB root account |
| `db_password.txt` | MariaDB application account and WordPress |
| `wp_admin_password.txt` | WordPress administrator |
| `wp_user_password.txt` | WordPress secondary user |
| `ftp_password.txt` | FTP user |
| `portainer_password.txt` | Portainer administrator |

Do not publish these files or place their contents in screenshots, logs, or
support requests. Docker makes the configured secrets available to services as
files under `/run/secrets/`. To change a credential, update the corresponding
file while the stack is stopped, then restart or rebuild the affected services
as appropriate. Existing WordPress and database accounts may need an explicit
password update because changing a secret file does not automatically change an
already-created account.

Non-sensitive settings such as usernames, ports, and the domain are in
`srcs/.env`.

## Check the Services

From the repository root, list the containers and their status:

```bash
docker compose -f srcs/docker-compose.yml ps
```

All expected services should be running: `mariadb`, `nginx`, `redis`,
`wordpress`, `adminer`, `ftp`, and `portainer`.

Follow the logs when investigating a problem:

```bash
make logs
```

Useful targeted checks include:

```bash
curl -kI https://lhenriqu.42.fr
docker exec wordpress wp redis status --allow-root
docker compose -f srcs/docker-compose.yml logs mariadb wordpress nginx
```

A successful HTTPS response confirms that Nginx is reachable. The WordPress
Redis command should report an active connection after WordPress initialization
has completed. Service logs show startup errors, missing secrets, and database
connection problems.

## Stop the Project

To stop and remove the containers while keeping persistent data:

```bash
make down
```

To stop the stack and remove Compose-managed containers, networks, and volumes:

```bash
make clean
```

To remove images and delete all project data under `/home/lhenriqu/data`, use
`make fclean`. This is destructive and should only be used when the stored
website and database data are no longer needed.
