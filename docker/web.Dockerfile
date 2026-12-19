# Image web: Nginx + etalase toko
FROM nginx:alpine
COPY docker/nginx-container.conf /etc/nginx/conf.d/default.conf
COPY web/index.html /usr/share/nginx/html/index.html
EXPOSE 80
