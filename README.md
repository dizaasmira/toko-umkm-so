# Toko Online UMKM — Starter Kit Praktikum Sistem Operasi (Kelas D)

Toko online sederhana untuk dipasang di VM Ubuntu Server yang berperan sebagai "VPS". Semua data **fiktif**.

## Isi paket

| Berkas | Fungsi |
| --- | --- |
| `setup.sh` | Memasang semua paket dan layanan (jalankan dengan `sudo bash setup.sh`) |
| `app/api.py` | API toko (Python, pustaka standar, multithread) di port 5000 |
| `app/generate_data.py` | Pembuat data dummy: 33 produk (1 flash sale), 300 pelanggan, 800 pesanan |
| `web/index.html` | Etalase toko yang dilayani Nginx |
| `app/flash_sale.py` | Simulasi banyak pembeli merebut produk flash sale |
| `app/uji_beban.sh` | Uji beban katalog dengan `ab` |
| `scripts/cek_kesiapan.sh` | Pemeriksaan kesiapan VM |
| `docker-compose*.yml`, `docker/`, `conf/` | Orkestrasi container, varian hardening dan batas sumber daya, konfigurasi Nginx |
| `pos-client.sh` | Klien kasir/POS (K-6) yang memanggil API toko |
| `mon-500.sh` | Pemantau docker stats dan memori VM selama uji |
| `skrip-sistem/` | Skrip snapshot Btrfs dan backup beserta unit systemd |
| `bukti-uji-19des/` | Data mentah hasil uji dan SHA256SUMS.txt |

## Arsitektur

```
Browser laptop ──(8080)──> VM: Nginx :80 ──/api/──> api.py :5000 ──> SQLite toko.db
flash_sale.py (banyak thread pembeli) ──POST /api/checkout──┘
```

Versi container (dipakai pada pengujian):

```
Klien di VM ──> 127.0.0.1:8081 ──> toko-web (Nginx :8080) ──proxy_pass──> toko-api :5000 ──> SQLite (volume di /data)
```

Port 5000 pada toko-api tidak dipublikasikan ke host; hanya terjangkau dari jaringan container.

Catatan: bagian "Perintah penting" dan "Mengembalikan stok flash sale" berlaku untuk mode non-container (layanan systemd toko-api, path /opt/toko-umkm) yang berasal dari starter kit. Untuk versi container yang dipakai pada pengujian, lihat "Cara Menjalankan" di bawah.

## Perintah penting

```bash
sudo bash setup.sh
bash /opt/toko-umkm/scripts/cek_kesiapan.sh
python3 /opt/toko-umkm/scripts/flash_sale.py --pembeli 100
bash /opt/toko-umkm/scripts/uji_beban.sh 2000 50
```

## Mengembalikan stok flash sale

```bash
sudo systemctl stop toko-api
sudo -u toko python3 /opt/toko-umkm/app/generate_data.py /opt/toko-umkm/data/toko.db 300
sudo systemctl start toko-api
```

## Cara Menjalankan

1. Salin `.env.example` menjadi `.env`, lalu isi `TOKO_API_TOKEN` dengan token acak buatan sendiri. Jangan memasukkan `.env` ke repositori.
2. Konfigurasi dasar: `docker compose -f docker-compose.yml up -d`
   Urutan yang dipakai pada uji (limit paling akhir): `docker-compose.yml`, `docker-compose.hardened.yml`, `docker-compose.limit.yml`, `docker-compose.flashsale-run.yml`, `docker-compose.limit-pid512.yml`
   Path volume pada `docker-compose.flashsale-run.yml` adalah path VM penulis; sesuaikan dengan lokasi data di mesin Anda.
3. Reset stok P999 menjadi 20 pada basis data uji (path berikut milik VM penulis, sesuaikan), lalu jalankan uji:
   ```
   sudo sqlite3 /mnt/toko-btrfs/uji-flash-sale-run/toko.db "UPDATE produk SET stok=20 WHERE id_produk='P999';"
   python3 app/flash_sale.py --url http://localhost:8081/api --pembeli 500 --produk P999
   ```
4. Pemantau sumber daya selama uji: `./mon-500.sh > mon.log`
5. Klien POS: `./pos-client.sh`
   Skrip membaca `TOKO_API_TOKEN` dari berkas `~/toko-umkm/.env` (jalur tetap pada baris 21). Jika repositori ditempatkan di lokasi lain, ubah jalur itu atau salin `.env` ke jalur tersebut. Skrip memanggil API lewat `docker exec` pada container toko-web, sehingga container harus berjalan dan pengguna harus berhak memakai Docker.
6. Snapshot Btrfs dan backup: lihat folder `skrip-sistem/` (`snap-toko.sh`, `snap-toko.sh.bak`, `backup-toko.sh`, `snap-toko.service`, `snap-toko.timer`).
7. Data mentah hasil uji: `bukti-uji-19des/` (hash pada `SHA256SUMS.txt`).

## Keterbatasan

- Kondisi VM berbeda antar set uji (VM sempat mati lalu boot lambat); tiap set hanya 3 run.
- Sampling memori sekitar 3 detik, sehingga puncak sampling dapat lebih rendah dari puncak cgroup.
- Variasi antar run besar. Hasil tidak boleh dibaca sebagai bukti bahwa batas sumber daya meningkatkan kinerja.
- Batas PID (512) dan memori (128 MiB) tidak pernah tercapai pada uji; penyebab timeout belum diketahui.
- Endpoint checkout tidak memakai autentikasi dan rate limit.
- UFW tidak mengendalikan port yang dipublikasikan Docker.
- Seluruh pengujian di satu laptop (VirtualBox); salinan backup di Windows bukan off-site.
- Mode non-container berasal dari starter kit; `flash_sale.py` dan `uji_beban.sh` kini berada di `app/`, dan `setup.sh` belum diuji ulang pada struktur repositori ini.
- `pos-client.sh` meneruskan token ke container lewat opsi `docker exec -e`, sehingga nilainya dapat terlihat pada daftar proses host selama skrip berjalan. Skrip ini ditujukan untuk demo pada VM praktik.
- Penggunaan AI generatif diungkapkan pada lampiran laporan.