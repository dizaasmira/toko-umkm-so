#!/usr/bin/env bash
# uji_beban.sh - mensimulasikan banyak pengunjung membuka katalog saat promo.
# Pemakaian:  bash uji_beban.sh [jumlah_permintaan] [jumlah_bersamaan]
N=${1:-2000}
C=${2:-50}
echo "Uji beban: $N permintaan, $C pengunjung bersamaan"
echo "Sambil menunggu, buka terminal lain dan amati: htop  atau  vmstat 1"
ab -n "$N" -c "$C" "http://localhost/api/produk" 2>/dev/null | \
  grep -E "Complete requests|Failed requests|Requests per second|Time per request|Transfer rate"
