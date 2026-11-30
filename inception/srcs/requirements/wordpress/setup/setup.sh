#!/bin/bash
set -e #if whole thing fails, error and exit safely

mkdir -p /var/www/wordpress
cd /var/www/wordpress

# Read passwords from Docker secrets
WP_DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

# --- Wait for MariaDB to be reachable (NEW) ---
# Requires: default-mysql-client installed in the Dockerfile
#keep trying to reach MariaDB every 2 sec until it responds
echo "Waiting for MariaDB at $WORDPRESS_DB_HOST..."
until mysqladmin ping -h "$WORDPRESS_DB_HOST" -u "$WORDPRESS_DB_USER" -p"$WP_DB_PASSWORD" --silent 2>/dev/null; do
    sleep 2
done
echo "MariaDB is ready."

if [ ! -f wp-config.php ]; then
    echo "Configuring WordPress..."

    wp core download --locale=en_US --allow-root
    echo "WordPress downloaded."

    #Creates wp-config.php the file that tells WordPress how to connect to MariaDB.
    wp config create \
        --dbname="$WORDPRESS_DB_NAME" \
        --dbuser="$WORDPRESS_DB_USER" \
        --dbpass="$WP_DB_PASSWORD" \
        --dbhost="$WORDPRESS_DB_HOST" \
        --allow-root
    echo "Database configuration created."

    #Sets up the admin account, site title, etc.
    wp core install \
        --url="$WORDPRESS_URL" \
        --title="$WORDPRESS_TITLE" \
        --admin_user="$WORDPRESS_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WORDPRESS_ADMIN_EMAIL" \
        --allow-root
    echo "WordPress installed."

    #Creates a second WordPress account with the author role.
    wp user create \
        "$WORDPRESS_USER" \
        "$WORDPRESS_USER_EMAIL" \
        --user_pass="$WP_USER_PASSWORD" \
        --role=author \
        --allow-root
    echo "WordPress user created."

    #Downloads and activates the OceanWP theme.
    wp theme install oceanwp --activate --allow-root
    echo "Theme installed and activated."

    echo "WordPress configured successfully."
else
    echo "WordPress is already configured."
fi

chown -R www-data:www-data /var/www/wordpress
chmod -R 755 /var/www/wordpress

echo "Starting PHP-FPM..."
exec php-fpm8.2 -F