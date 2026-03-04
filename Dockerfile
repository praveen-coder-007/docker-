# 1. Base image
FROM ubuntu:22.04

# 2. Non-interactive install
ENV DEBIAN_FRONTEND=noninteractive

# 3. Install Apache, HAProxy, OpenSSL
RUN apt-get update && \
    apt-get install -y apache2 haproxy openssl && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 4. Copy web app
COPY index.html /var/www/html/index.html

# 5. Generate self-signed SSL certificate
RUN openssl req -x509 -nodes -days 365 \
    -subj "/CN=localhost" \
    -newkey rsa:2048 \
    -keyout /etc/ssl/private/server.key \
    -out /etc/ssl/certs/server.crt && \
    cat /etc/ssl/private/server.key /etc/ssl/certs/server.crt > /etc/ssl/private/server.pem

# 6. Copy HAProxy config
COPY haproxy.cfg /etc/haproxy/haproxy.cfg

# 7. Expose HTTP & HTTPS
EXPOSE 80
EXPOSE 443

# 8. Start Apache and HAProxy
CMD service apache2 start && haproxy -f /etc/haproxy/haproxy.cfg
