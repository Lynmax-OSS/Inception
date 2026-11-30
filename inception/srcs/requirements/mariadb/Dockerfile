FROM debian:bookworm

#same as NGINX - apt install -> clean cache
RUN apt-get update && \
    apt-get install -y --no-install-recommends mariadb-server && \
    rm -rf /var/lib/apt/lists/* && \
    #create a folder MariaDB needs
    mkdir -p /var/run/mysqld && \
    #and make the user mysql own that folder
    chown -R mysql:mysql /var/run/mysqld

# Copy the setup script and make it readable.
COPY ./setup/setup.sh /usr/local/bin/setup.sh
# make the script executable without this, container can't run
RUN chmod +x /usr/local/bin/setup.sh

# Expose the default MariaDB port (documentation only; not required).
EXPOSE 3306

# Run setup.sh as PID 1. The script ends with
# `exec mariadbd --user=mysql --bind-address=0.0.0.0`,
# so mariadbd replaces the shell as PID 1 (correct PID 1 behavior).
CMD ["/usr/local/bin/setup.sh"]