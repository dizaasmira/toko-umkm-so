#!/usr/bin/env bash
# cek_kesiapan.sh - memeriksa apakah VM Toko Online UMKM siap dipakai.
# Jalankan:  bash /opt/toko-umkm/scripts/cek_kesiapan.sh
LULUS=0; GAGAL=0
cek() {
  local ket="$1"; shift
  if "$@" &>/dev/null; then echo "  [OK]    $ket"; LULUS=$((LULUS+1))
  else echo "  [GAGAL] $ket"; GAGAL=$((GAGAL+1)); fi
}
http_ok() { [[ "$(curl -s -o /dev/null -w '%{http_code}' "$1")" == "200" ]]; }

echo "=============================================================="
echo " Cek kesiapan VM Toko Online UMKM (Kelas D)"
echo " Host   : $(hostname)"
echo " Waktu  : $(date '+%Y-%m-%d %H:%M:%S')"
echo " Kernel : $(uname -r)"
echo "=============================================================="
cek "Nama host diawali srv-toko-"               bash -c '[[ $(hostname) == srv-toko-* ]]'
cek "Nginx berjalan"                            systemctl is-active --quiet nginx
cek "Layanan toko-api berjalan"                 systemctl is-active --quiet toko-api
cek "Toko merespons (http://localhost/)"        http_ok http://localhost/
cek "API merespons (/api/status)"               http_ok http://localhost/api/status
cek "Basis data berisi 300 pelanggan"           bash -c '[[ $(sqlite3 /opt/toko-umkm/data/toko.db "SELECT COUNT(*) FROM pelanggan") -ge 300 ]]'
for alat in strace htop vmstat ab python3 sqlite3; do
  cek "Perintah '$alat' tersedia"               command -v "$alat"
done
echo "--------------------------------------------------------------"
echo " Hasil: $LULUS lulus, $GAGAL gagal"
if [[ $GAGAL -eq 0 ]]; then
  echo " VM SIAP DIPAKAI. Ambil tangkapan layar halaman ini sebagai bukti."
else
  echo " Masih ada yang gagal. Lihat bagian Pemecahan Masalah di modul."
fi
echo "=============================================================="
