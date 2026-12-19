# Image API Toko UMKM (Python + SQLite)
FROM python:3.12-slim
RUN useradd --system --no-create-home --shell /usr/sbin/nologin toko \
 && mkdir -p /data /opt/toko-umkm \
 && chown toko:toko /data
WORKDIR /opt/toko-umkm
COPY app/ ./app/
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENV TOKO_DB=/data/toko.db TOKO_HOST=0.0.0.0 TOKO_PORT=5000 TOKO_DELAY_MS=20
VOLUME /data
USER toko
EXPOSE 5000
HEALTHCHECK --interval=5s --timeout=3s --start-period=3s --retries=5 \
  CMD python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:5000/api/status',timeout=2)"
ENTRYPOINT ["/entrypoint.sh"]
