*This project has been created as part of the 42 curriculum by lhenriqu.*

# Inception

## Description

Inception is a Docker infrastructure project from the 42 curriculum. Its goal
is to build a small, reproducible web stack from custom Docker images and to
make the services communicate through a private Docker network.

The main application is a WordPress website served by Nginx over HTTPS. The
stack also includes MariaDB for persistent data, Redis for the WordPress
object cache, and the following bonus services:

- Adminer for database administration;
- Portainer for Docker management;
- an FTP server for transferring files to the WordPress volume.

The project sources are organized under `srcs/requirements`. Each service has
its own Dockerfile and, where needed, startup scripts and configuration files.
The Compose file assembles those sources into independent containers instead
of using preconfigured application images. Nginx is the public entry point:
it redirects HTTP to HTTPS, serves static content, forwards PHP requests to
WordPress, and proxies the Adminer and Portainer interfaces.

## Architecture and Design Choices

All services join the `inception_network` bridge network and use Docker's
internal DNS to reach one another by service name. Nginx exposes the web
application and the proxied tools, while MariaDB and WordPress share the
database and website data through persistent host directories. Docker Compose
secrets provide passwords to the services as files under `/run/secrets`.

### Virtual Machines vs Docker

Virtual machines emulate complete computers, including a guest operating
system, so they provide stronger isolation but require more memory, disk space,
and startup time. Docker containers share the host kernel and isolate the
application processes, making them lighter and faster to build and start.
This project uses Docker because each service can be packaged independently
while remaining easy to connect, rebuild, and reproduce with Compose.

### Secrets vs Environment Variables

Environment variables are convenient for non-sensitive configuration such as
ports, database names, usernames, and domain names, and this project loads
those values from `srcs/.env`. Passwords are kept in the repository's `secrets/`
files and are declared as Compose secrets, so applications read them from
`/run/secrets` instead of exposing them as ordinary environment variables.
Secrets are the appropriate choice for credentials, although these local
secret files must still be protected and must not be committed to a public
repository.

### Docker Network vs Host Network

With a Docker bridge network, containers receive private addresses and can
communicate through service names, while only explicitly published ports are
available from the host. Host networking removes that network isolation and
makes containers share the host network namespace, which can simplify some
cases but increases port-collision and exposure risks. This project uses a
bridge network to keep internal traffic private and expose only the required
endpoints.

### Docker Volumes vs Bind Mounts

Named Docker volumes are managed by Docker and are portable between Compose
deployments. Bind mounts map an explicit host path into a container, providing
direct access and easy inspection or backup from the host, but coupling the
deployment to that path and its permissions. This project uses docker volumes for
MariaDB, Portainer, Redis and WordPress data.

## Instructions

### Prerequisites

- Linux host with Docker Engine and the Docker Compose plugin;
- GNU Make;
- `sudo` access to create and remove the persistent data directories;
- a hosts-file entry resolving the configured domain to the local machine.

For the default configuration, add the following line to `/etc/hosts`:

```text
127.0.0.1 lhenriqu.42.fr
```

Before starting the project, review `srcs/.env` and make sure every password
file in `secrets/` contains the intended value. The supplied configuration
uses the login `lhenriqu` in its persistent volume paths.

### Build and run

From the repository root:

```bash
make build
make up
```

`make up` creates the persistent directories and starts the containers in the
foreground. To build and start in one command, use `make` (the default target
is `up`, and images are built by Compose when needed).

Useful commands:

```bash
make logs    # Follow service logs
make down    # Stop and remove containers and networks
make clean   # Remove containers, networks, and Compose volumes
make fclean  # Also remove images and the host data directories
make re      # Rebuild from a clean state and start again
```

`make fclean` deletes the persistent application data under
`/home/lhenriqu/data`, so use it only when that data can be discarded.

### Access points

- Website: `https://lhenriqu.42.fr` (the certificate is self-signed locally);
- Adminer: `https://lhenriqu.42.fr/adminer/`;
- Portainer: `https://lhenriqu.42.fr/portainer/`;
- static test page: `https://lhenriqu.42.fr/static/`;
- FTP: the configured FTP port (`21`) and passive ports `21000-21010`.

The browser will display a certificate warning until the self-signed Nginx
certificate is explicitly trusted.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Docker Compose file reference](https://docs.docker.com/reference/compose-file/)
- [Docker secrets](https://docs.docker.com/engine/swarm/secrets/)
- [Docker networking overview](https://docs.docker.com/engine/network/)
- [Docker storage overview](https://docs.docker.com/engine/storage/)
- [WordPress developer documentation](https://developer.wordpress.org/)
- [MariaDB documentation](https://mariadb.com/docs/)
- [Nginx documentation](https://nginx.org/en/docs/)
- [Redis documentation](https://redis.io/docs/)
- [vsftpd documentation](https://security.appspot.com/vsftpd.html)

### AI usage

AI was used to help structure and review this README, summarize the project's
Docker Compose architecture, and explain the requested comparisons between
virtual machines and Docker, secrets and environment variables, Docker and
host networking, and Docker volumes and bind mounts. The project source code,
Dockerfiles, service configurations, startup scripts, and final technical
choices were inspected and verified against the repository by the author (me).
