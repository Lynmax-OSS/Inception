FROM debian:bookworm

WORKDIR /var/www/wordpress

# Install PHP-FPM, required PHP extensions for WordPress,
# wp-cli dependencies (curl), and the MySQL client (for the
# wait-loop in setup.sh).
# --no-install-recommends keeps the image lean.
# rm -rf /var/lib/apt/lists/* removes apt cache to shrink the image.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        default-mysql-client \
        php-fpm \
        php-mysql \
        php-cli \
        php-gd \
        php-curl \
        php-mbstring \
        php-xml \
        php-zip \
        php-opcache \
    && rm -rf /var/lib/apt/lists/*

#php-fpm	    The PHP runtime itself
#php-mysql	    Ability to talk to MariaDB
#php-cli	    PHP for the command line (wp-cli needs this)
#php-gd	        Image manipulation (resizing uploads)
#php-curl	    Make HTTP requests from PHP
#php-mbstring	Unicode string handling
#php-xml	    Parse XML (used by plugins, feeds)
#php-zip	    Handle .zip files (plugin/theme uploads)
#php-opcache	Speeds up PHP by caching compiled code

# Copy the setup script into the image and make it executable.
COPY ./setup/setup.sh /usr/local/bin/setup.sh
RUN chmod +x /usr/local/bin/setup.sh

# Configure PHP-FPM to listen on TCP port 9000 instead of a Unix socket,
# so NGINX (in another container) can reach it.
RUN sed -i 's|listen = /run/php/php8.2-fpm.sock|listen = 0.0.0.0:9000|' \
    /etc/php/8.2/fpm/pool.d/www.conf
#find a specific line in a config file and replace it by using this folder.. its like an automated ctrl + F

# Install wp-cli into the PATH.
RUN curl -L --fail -o /usr/local/bin/wp \
        https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

# Expose the FastCGI port (documentation only; not required).
EXPOSE 9000

# Run setup.sh as PID 1. The script ends with `exec php-fpm8.2 -F`,
# so php-fpm replaces the shell as PID 1 (correct PID 1 behavior).
CMD ["/usr/local/bin/setup.sh"]