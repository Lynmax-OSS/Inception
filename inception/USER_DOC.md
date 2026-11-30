# User Documentation

## Services provided

| Service | Role |
|---|---|
| **NGINX** | Web server. Receives all HTTPS traffic on port 443 and passes PHP requests to WordPress. |
| **WordPress (php-fpm)** | The website and its administration panel. |
| **MariaDB** | The database where WordPress stores its content and users. |

## Start and stop

Run these from the root of the repository (adapt names to your Makefile):

| Action | Command |
|---|---|
| Build and start | `make` |
| Stop (keeps data) | `make down` |
| Remove containers and images | `make clean` |
| Remove everything, including data | `make fclean` |

## Access the website

1. Make sure `/etc/hosts` contains `127.0.0.1   <login>.42.fr`.
2. Website: `https://<login>.42.fr`
3. Administration panel: `https://<login>.42.fr/wp-admin`

The browser will warn about the certificate because it is self-signed. Accept it to continue.

## Credentials

Credentials are stored locally and are not committed to git:

- `secrets/`: database password, database root password and WordPress credentials.
- `srcs/.env`: non-sensitive settings such as the domain name, database name and usernames.

To change a password, edit the matching file, then run `make fclean` and `make` so the services are recreated with the new value. This erases the existing site data.

## Check that services are running

```
docker ps
```
All three containers (`nginx`, `wordpress`, `mariadb`) should show a status of `Up`.

```
curl -k https://<login>.42.fr
```
This should return the website's HTML.

If something is wrong, look at a service's logs:
```
docker logs nginx
docker logs wordpress
docker logs mariadb
```
