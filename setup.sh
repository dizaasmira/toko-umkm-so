#!/usr/bin/env bash
# =====================================================================
#  setup.sh - Pemasang otomatis Toko Online UMKM (Kelas D, Sistem Operasi)
#  Jalankan dari dalam folder toko-umkm:   sudo bash setup.sh
# =====================================================================
set -euo pipefail

TUJUAN=/opt/toko-umkm
ASAL="$(cd "$(dirname "$0")" && pwd)"

langkah() { echo; echo "==> $1"; }

if [[ $EUID -ne 0 ]]; then
  echo "Skrip harus dijalankan dengan sudo:  sudo bash setup.sh"; exit 1
fi
if ! grep -qi ubuntu /etc/os-release; then
  echo "Peringatan: skrip ini diuji untuk Ubuntu Server. Lanjutkan dengan risiko sendiri."
fi

langkah "1/6 Memperbarui daftar paket dan memasang perangkat lunak"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y nginx python3 sqlite3 curl unzip git build-essential \
                   strace htop sysstat apache2-utils

langkah "2/6 Membuat pengguna sistem 'toko' untuk menjalankan API"
id toko &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin toko

langkah "3/6 Menyalin aplikasi ke $TUJUAN"
mkdir -p "$TUJUAN"
cp -r "$ASAL/app" "$ASAL/web" "$ASAL/scripts" "$ASAL/conf" "$TUJUAN/"
mkdir -p "$TUJUAN/data"

langkah "4/6 Membuat data dummy (33 produk, 300 pelanggan, 800 pesanan)"
python3 "$TUJUAN/app/generate_data.py" "$TUJUAN/data/toko.db" 300
chown -R toko:toko "$TUJUAN/data"

langkah "5/6 Mengatur Nginx"
cp "$TUJUAN/conf/nginx-toko.conf" /etc/nginx/sites-available/toko
ln -sf /etc/nginx/sites-available/toko /etc/nginx/sites-enabled/toko
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl restart nginx

langkah "6/6 Memasang layanan API (systemd)"
cp "$TUJUAN/conf/toko-api.service" /etc/systemd/system/toko-api.service
systemctl daemon-reload
systemctl enable toko-api
systemctl restart toko-api
sleep 2

echo
echo "Pemasangan selesai. Menjalankan pengecekan kesiapan..."
bash "$TUJUAN/scripts/cek_kesiapan.sh"
