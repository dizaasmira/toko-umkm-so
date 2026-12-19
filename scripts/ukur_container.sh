#!/usr/bin/env bash
# Mengukur waktu start, memori, dan ukuran image/disk versi container.
# Jalankan dari folder toko-umkm (tempat docker-compose.yml):  bash scripts/ukur_container.sh
set -u
URL=http://localhost:8081/api/status
ULANG=${1:-3}
echo "=== 1. WAKTU START (compose up sampai API merespons), $ULANG kali ==="
total=0
for i in $(seq 1 "$ULANG"); do
  docker compose down >/dev/null 2>&1          # volume data dipertahankan
  s=$(date +%s.%N)
  docker compose up -d >/dev/null 2>&1
  until curl -sf "$URL" >/dev/null; do sleep 0.1; done
  d=$(echo "$(date +%s.%N) - $s" | bc)
  echo "Percobaan $i: $d detik"
  total=$(echo "$total + $d" | bc)
done
echo "Rata-rata: $(echo "scale=2; $total / $ULANG" | bc) detik"

echo; echo "=== 2. MEMORI (kondisi idle) ==="
sleep 3
docker stats --no-stream --format "table {{.Name}}\t{{.MemUsage}}\t{{.CPUPerc}}"

echo; echo "=== 3. UKURAN IMAGE ==="
docker images --format "table {{.Repository}}:{{.Tag}}\t{{.Size}}" | grep -E "REPOSITORY|toko-"

echo; echo "=== 4. UKURAN DISK ==="
docker system df
echo "Lapisan writable tiap container:"
docker ps -s --format "table {{.Names}}\t{{.Size}}"
