#!/bin/sh
set -e #if command fails, stop the script immediately before doing more damage.
#without it, a failed command would be ignored, and the script would continue...
#with a half-broken state-like creating a DB user but failing to set the password. 
# set -e makes failures loud and immediate

# --- Prepare runtime directories -------------------------------------------
# MariaDB needs /run/mysqld to exist and be owned by the mysql user
# before it starts, otherwise it refuses to launch.
mkdir -p /run/mysqld/
chown -R mysql:mysql /run/mysqld/
chmod 750 /run/mysqld/ #only owner can read/write/enter

# Make sure the data directory is owned by mysql.
# (At runtime, this is the Docker named volume mounted at /var/lib/mysql.)
chown -R mysql:mysql /var/lib/mysql
chmod -R 755 /var/lib/mysql #everyone can read, only owner write

# --- Validate required environment variables --------------------------------
# If WORDPRESS_DB_NAME is empty, print an error and exit..
: "${WORDPRESS_DB_NAME:?Need to set WORDPRESS_DB_NAME}"
: "${WORDPRESS_DB_USER:?Need to set WORDPRESS_DB_USER}"

# --- Read passwords from Docker secrets -------------------------------------
if [ -f /run/secrets/db_password ]; then
    WORDPRESS_DB_USER_PASSWORD=$(cat /run/secrets/db_password)
fi

if [ -f /run/secrets/db_root_password ]; then
    MARIADB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)
fi

# --- First-run initialization -----------------------------------------------
# We use the existence of the WordPress database directory as a marker
# for "has this been initialized before?". Because /var/lib/mysql is a
# persistent named volume, this only runs on the first boot.
if [ ! -d "/var/lib/mysql/${WORDPRESS_DB_NAME}" ]; then

    echo "Initializing MariaDB database..."

    # Populate the data directory with the system tables.
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql

    # Build an SQL script and feed it to mariadbd in bootstrap mode.
    # Notes:
    #   - 'wp_user'@'%'   => reachable from the Docker network (i.e. the
    #                        WordPress container), not just localhost.
    #   - root password is set for 'root'@'localhost', which is what
    #     the compose healthcheck uses (it connects via `-h localhost`).
    cat << EOF > init.sql
USE mysql;
FLUSH PRIVILEGES;
CREATE DATABASE IF NOT EXISTS \`${WORDPRESS_DB_NAME}\`;
CREATE USER IF NOT EXISTS '${WORDPRESS_DB_USER}'@'%' IDENTIFIED BY '${WORDPRESS_DB_USER_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${WORDPRESS_DB_NAME}\`.* TO '${WORDPRESS_DB_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MARIADB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

#FLUSH PRIVILEGES;	"Reload permissions"

    # Run the SQL script against the freshly initialized datadir.
    mariadbd --user=mysql --bootstrap < init.sql
    rm -f init.sql

    echo "MariaDB initialized."
else
    echo "MariaDB database already exists, skipping initialization."
fi

# --- Start MariaDB as PID 1 -------------------------------------------------
# `exec` replaces the shell with mariadbd, so mariadbd becomes PID 1
# and receives signals directly (correct PID 1 behavior).
# --bind-address=0.0.0.0 makes MariaDB listen on all interfaces so the
# WordPress container can reach it over the Docker network.
exec mariadbd --user=mysql --bind-address=0.0.0.0