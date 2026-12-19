# Image web (hardened): Nginx non-root (uid 101), mendengarkan di port 8080
FROM nginxinc/nginx-unprivileged:stable-alpine
COPY docker/nginx-container.hardened.conf /etc/nginx/conf.d/default.conf
COPY web/index.html /usr/share/nginx/html/index.html
USER 101
EXPOSE 8080
