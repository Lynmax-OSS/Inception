# Developer Documentation

## Set up from scratch

**Prerequisites:** a Linux VM with Docker, Docker Compose and `make`.

1. Clone the repository.
2. Add the domain to `/etc/hosts`:
   ```
   127.0.0.1   <login>.42.fr
   ```
3. Create the secret files in `secrets/` (git-ignored):
   - `db_password.txt`
   - `db_root_password.txt`
   - `credentials.txt` (WordPress users and passwords)
4. Create `srcs/.env` (git-ignored) with the non-sensitive settings, for example:
   ```
   DOMAIN_NAME=<login>.42.fr
   MYSQL_DATABASE=<db name>
   MYSQL_USER=<db user>
   WP_ADMIN_USER=<admin name, must not contain "admin">
   WP_USER=<second user>
   ```
5. Create the host data directories:
   ```
   mkdir -p /home/<login>/data/mariadb /home/<login>/data/wordpress
   ```

## Build and launch

The Makefile calls Docker Compose, which builds each image from its Dockerfile in `srcs/requirements/<service>/`:

```
make          # build images and start the stack
make down     # stop the stack
make re       # rebuild from scratch
```

Equivalent Compose command: `docker compose -f srcs/docker-compose.yml up -d --build`

## Manage containers and volumes

```
docker ps                          # running containers
docker ps -a                       # all containers
docker logs <service>              # service logs
docker exec -it <service> sh       # shell inside a container
docker compose -f srcs/docker-compose.yml restart <service>
docker images                      # built images
docker volume ls                   # list volumes
docker volume inspect <volume>     # shows the volume's driver options and host path
docker network ls                  # list networks
```

## Where data is stored and how it persists

| Data | Volume | Host location |
|---|---|---|
| WordPress database | named volume (MariaDB) | `/home/<login>/data/mariadb` |
| WordPress files | named volume (WordPress) | `/home/<login>/data/wordpress` |

Both are Docker **named volumes** defined with the `local` driver and `driver_opts` (`type: none`, `o: bind`, `device: /home/<login>/data/...`), so the data lives on the host.

Because the data is on the host, it survives `make down`, container restarts and image rebuilds. It is only deleted if you remove the volumes or the host directories (for example with `make fclean`).
