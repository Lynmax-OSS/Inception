*This project has been created as part of the 42 curriculum by keteo.*

# Inception

## Description

Inception is a system administration project built around Docker. The goal is to set up a small web infrastructure in a virtual machine, where each service runs in its own container, built from our own Dockerfiles and orchestrated with Docker Compose.

The stack contains three services:

- **NGINX**: the only entrypoint, reachable on port 443 over TLSv1.2/TLSv1.3.
- **WordPress + php-fpm**: serves the website (php-fpm listens on port 9000, no web server inside).
- **MariaDB**: stores the WordPress database (port 3306).

The containers communicate over a dedicated Docker network. Two named volumes persist the database and the WordPress files on the host under `/home/<login>/data`. The site is available at `https://<login>.42.fr`.

## Instructions

**Prerequisites:** a Linux virtual machine with Docker, Docker Compose and `make`.

1. Point the domain to your local IP by adding this line to `/etc/hosts`:
   ```
   127.0.0.1   <login>.42.fr
   ```
2. Create the secret files in `secrets/` and the configuration in `srcs/.env` (see `DEV_DOC.md`). These files are git-ignored.
3. Build and start everything:
   ```
   make
   ```
4. Open `https://<login>.42.fr` (accept the self-signed certificate warning).

Other targets (adapt to your Makefile): `make down` stops the stack, `make clean` removes containers and images, `make fclean` also removes volumes and data, `make re` rebuilds from scratch.

More details: [USER_DOC.md](USER_DOC.md) and [DEV_DOC.md](DEV_DOC.md).

## Project description

### Docker and project sources

Docker packages a service and its dependencies into an **image**, and runs that image as an isolated **container** that shares the host's kernel. Each service has its own Dockerfile in `srcs/requirements/<service>/`, with its configuration in `conf/` and startup scripts in `tools/`. `srcs/docker-compose.yml` defines the services, network, volumes and secrets, and the `Makefile` at the root builds and launches it. Images are built from Debian/Alpine (penultimate stable version) with pinned tags, never `latest`.

### Main design choices

- One service per container, each running in the foreground as PID 1 (no `tail -f` or infinite-loop hacks).
- Containers restart automatically after a crash.
- NGINX is the single entrypoint (port 443, TLS only). WordPress and MariaDB are only reachable inside the Docker network.
- Passwords are never in Dockerfiles or git: sensitive values are Docker secrets, other configuration is in `.env`.

### Virtual Machines vs Docker

A VM virtualizes hardware and runs a full guest OS with its own kernel: strong isolation, but heavy (GBs) and slow to boot. A Docker container is an isolated process sharing the host kernel: much lighter and faster to start, with weaker isolation. Here Docker runs inside a VM, as the subject requires.

### Secrets vs Environment Variables

Environment variables are easy to use but can leak through `docker inspect`, logs or child processes. Docker secrets are mounted as files in `/run/secrets/` and are not exposed in the environment. We use `.env` for non-sensitive configuration (domain, database name, usernames) and secrets for passwords.

### Docker Network vs Host Network

A user-defined Docker network isolates the containers from the host, lets them reach each other by service name, and exposes only the ports we publish. The host network removes this isolation by sharing the host's network stack, and is forbidden by the subject.

### Docker Volumes vs Bind Mounts

Named volumes are created and managed by Docker. Bind mounts map a specific host path into a container and depend on the host's layout. The subject requires named volumes, so ours use the `local` driver with `driver_opts` to store their data in `/home/<login>/data`.

## Resources

- [Inception guide by alejiri](https://dev.to/alejiri/docker-nginx-wordpress-mariadb-tutorial-inception42-1eok)
- [Docker documentation](https://docs.docker.com/)
- [Dockerfile best practices](https://docs.docker.com/build/building/best-practices/)
- [Docker Compose file reference](https://docs.docker.com/compose/compose-file/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress documentation](https://wordpress.org/documentation/) and [WP-CLI](https://wp-cli.org/)
- [MariaDB documentation](https://mariadb.com/kb/en/documentation/)

**Use of AI:**  AI was used to explain Docker concepts (containers, images, daemons, PID 1) and to draft the README, debug dockerfile/scripts and documentation files, which were then reviewed and rewritten by me. All configuration and Dockerfiles were written, tested and understood by me.
