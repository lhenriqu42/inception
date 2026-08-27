# Developer Documentation

## Project Layout

- `Makefile`: shortcuts for building, starting, stopping, and cleaning the stack.
- `srcs/docker-compose.yml`: service definitions, networks, secrets, and volumes.
- `srcs/.env`: non-sensitive configuration such as domain names, usernames, and ports.
- `srcs/requirements/`: Dockerfiles, configuration files, and entrypoint scripts.
- `secrets/`: local credential files consumed by Docker Compose.

The Compose project contains these services:

- `nginx`
- `wordpress`
- `mariadb`
- `redis`
- `adminer`
- `ftp`
- `portainer`

## Prerequisites

Install and enable the following on a Linux host:

- Docker Engine;
- the Docker Compose plugin, providing `docker compose`;
- GNU Make;
- `sudo`, for creating and removing the persistent data directories.

The default domain is `lhenriqu.42.fr`. Add it to `/etc/hosts` for local use:

```text
127.0.0.1 lhenriqu.42.fr
```

Ensure the ports configured in `srcs/.env` are available. The default public
ports are `80` and `443`; the bonus services also use `6379`, `8080`, `9000`,
`21`, and FTP passive ports `21000-21010`.

## Configuration and Secrets

Review `srcs/.env` before launching. It defines values including:

- `DOMAIN_NAME`, `WEB_PORT`, and `WP_PORT`;
- MariaDB database name, username, and port;
- WordPress usernames;
- Redis, Adminer, FTP, and Portainer ports.

The password files expected by `srcs/docker-compose.yml` are:

```text
secrets/db_root_password.txt
secrets/db_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
secrets/ftp_password.txt
secrets/portainer_password.txt
```

Each file should contain one intended password. Compose mounts these values as
files under `/run/secrets/` inside the services that need them. Keep the files
private and never replace them with passwords committed to source code.

The current Makefile and Compose file use `/home/lhenriqu` as the host login
in their data paths. When using another account, update both the Makefile
variables and the `device` paths in `srcs/docker-compose.yml` consistently.

## Build and Launch

Run commands from the repository root. Create the host directories and build
all custom images with:

```bash
make build
```

Launch the stack in the foreground with:

```bash
make up
```

The default Make target is `up`, so `make` is also supported. `make up` creates
the data directories and runs `docker compose up`; Compose builds an image when
it is not already available.

To launch directly with Compose instead of the Makefile:

```bash
docker compose -f srcs/docker-compose.yml up --build
```

Use detached mode when the terminal should remain available:

```bash
docker compose -f srcs/docker-compose.yml up -d --build
```

## Container Management

The Makefile provides the common lifecycle commands:

```bash
make logs    # Follow logs for all services
make down    # Stop and remove containers and the project network
make clean   # Remove containers, networks, and Compose volumes
make fclean  # Also remove images and host data directories
make re      # Clean, rebuild, and start the stack
```

Equivalent Compose commands are useful for targeted operations:

```bash
docker compose -f srcs/docker-compose.yml ps
docker compose -f srcs/docker-compose.yml logs -f wordpress
docker compose -f srcs/docker-compose.yml restart nginx
docker compose -f srcs/docker-compose.yml exec wordpress sh
docker compose -f srcs/docker-compose.yml stop
docker compose -f srcs/docker-compose.yml down
```

Validate the fully interpolated Compose file without starting services:

```bash
docker compose -f srcs/docker-compose.yml config
```

The Portainer container receives `/var/run/docker.sock` so it can manage the
Docker daemon. Treat access to Portainer as privileged administration access.

## Data and Persistence

Compose declares four named volumes using the local driver with bind options:

| Compose volume | Host directory | Container path | Purpose |
| --- | --- | --- | --- |
| `mariadb_data` | `/home/lhenriqu/data/mariadb` | `/var/lib/mysql` | MariaDB database |
| `wordpress_data` | `/home/lhenriqu/data/wordpress` | `/var/www/html` | WordPress files |
| `redis_data` | `/home/lhenriqu/data/redis` | `/data` | Redis persistence |
| `portainer_data` | `/home/lhenriqu/data/portainer` | `/data` | Portainer data |

The WordPress volume is shared by Nginx, WordPress, and FTP. MariaDB keeps its
database files in its own volume, while Redis and Portainer persist their data
in their respective volumes. Stopping or recreating containers does not remove
these host directories.

Inspect the volume definitions with:

```bash
docker volume ls
docker volume inspect inception_mariadb_data
du -sh /home/lhenriqu/data/*
```

The exact Docker volume prefix can differ if the Compose project name changes;
`docker volume ls` shows the actual names. Back up the host directories before
running destructive cleanup.

`make clean` removes Compose-managed volumes but does not explicitly delete the
backing host directories. `make fclean` additionally removes the four host
data directories with `sudo`, so it permanently deletes the persisted project
data.

## Service Dependencies and Networking

All services use the `inception_network` bridge network. Containers resolve one
another using service names such as `mariadb`, `wordpress`, `redis`, `adminer`,
and `portainer`; internal ports do not need host publication for this traffic.
Nginx publishes HTTP and HTTPS and proxies the web tools. WordPress depends on
MariaDB and Redis, but the startup scripts also wait for required services to
be reachable before completing initialization.
