FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
        nginx \
        openssl \
        curl \
    && rm -rf /var/lib/apt/lists/*

COPY ./setup/nginx.conf /etc/nginx/nginx.conf
#copy it into a file so its readable

RUN mkdir -p /etc/nginx/ssl && openssl req -x509 -nodes -days 365 \
#make a directory and then make a certificate request, dont ask the certificate authority, don't password protect, valid for 365 days
	-newkey rsa:2048 -keyout /etc/nginx/ssl/nginx.key \
#generate a new RSA key, 2048 bits, save the private key here - kept secret, only nginx sees it
	-out /etc/nginx/ssl/nginx.crt \
#save public cert here - sent to every browser that connects
	-subj "/CN=qrajendr.42.fr"
#cert is for this domain

EXPOSE 443
#can be deleted, but just here cuz like note to remind this Dockerfile gonna receive browser traffic through port 443 eventually


CMD ["nginx", "-g", "daemon off;"]
#run when container starts
#when container starts, run nginx in the foreground as PID 1 and not in the background