#!/bin/bash
BASE="${1:-http://127.0.0.1:8081}"
echo "== Klien POS | $(hostname) | $(date)"
echo "-- 1. GET /api/status"
curl -s -w '\nHTTP %{http_code}\n' "$BASE/api/status"
echo "-- 2. GET /api/produk?id=P999"
curl -s -w '\nHTTP %{http_code}\n' "$BASE/api/produk?id=P999"
echo "-- 3. POST /api/checkout (C0001, P999, 1)"
KODE=$(curl -s -o /tmp/pos-out.json -w '%{http_code}' -X POST -H 'Content-Type: application/json' -d '{"id_pelanggan":"C0001","id_produk":"P999","jumlah":1}' "$BASE/api/checkout")
cat /tmp/pos-out.json; echo
case "$KODE" in
  201) echo "HTTP 201: pesanan berhasil dicatat" ;;
  409) echo "HTTP 409: stok habis, kasir menampilkan 'stok tidak mencukupi'" ;;
  404) echo "HTTP 404: pelanggan/produk tidak ditemukan" ;;
  400) echo "HTTP 400: body salah" ;;
  *)   echo "HTTP $KODE: tidak terduga" ;;
esac
echo "-- 4. GET /api/pelanggan lewat Nginx (jalur publik, diblokir)"
curl -s -o /dev/null -w 'HTTP %{http_code} (diblokir Nginx, by design)\n' "$BASE/api/pelanggan?id=C0001"
echo "-- 5. Uji autentikasi langsung ke API (jaringan internal Docker)"
TOKEN="$(sed -n 's/^TOKO_API_TOKEN=//p' ~/toko-umkm/.env)"
echo -n "tanpa token : "
docker exec toko-web wget -q -S -O /dev/null "http://api:5000/api/pelanggan?id=C0001" 2>&1 | grep -m1 "HTTP/" || true
echo -n "dengan token: "
docker exec -e T="$TOKEN" toko-web sh -c 'wget -q -S -O /dev/null --header="Authorization: Bearer $T" "http://api:5000/api/pelanggan?id=C0001" 2>&1 | grep -m1 "HTTP/"' || true
unset TOKEN
