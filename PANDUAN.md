# Panduan Bagian Container (K-5)

## 0. Pasang Docker di VM (sekali saja)
```bash
sudo apt-get install -y docker.io docker-compose-v2 bc
sudo usermod -aG docker $USER && newgrp docker
docker --version && docker compose version
```

## 1. Salin berkas ini ke folder toko-umkm
Isi zip ini ditimpa/digabung ke folder `toko-umkm` (yang berisi `app/`, `web/`, `conf/`):
```bash
unzip docker-toko.zip -d ~ && cp -r ~/docker-toko/. ~/toko-umkm/ && cd ~/toko-umkm
```

## 2. Build dan jalankan
```bash
docker compose up -d --build
docker compose ps                      # api harus "healthy"
curl http://localhost:8081/api/status  # atau buka http://localhost:8081 dari browser
```
(Agar bisa dibuka dari laptop, tambah port forwarding VirtualBox host 8081 -> guest 8081.)

## 3. Uji fungsi (sama seperti di VM)
```bash
python3 scripts/flash_sale.py --pembeli 100 --url http://localhost:8081/api
ab -n 2000 -c 50 http://localhost:8081/api/produk
```

## 4. Pengukuran, cgroups, namespaces
```bash
bash scripts/ukur_container.sh        # tabel waktu start, memori, ukuran image/disk
bash scripts/cgroups_demo.sh          # batas CPU/memori + bukti OOM kill
sudo bash scripts/namespaces_demo.sh  # isolasi PID, UTS, net, mnt
```
Tangkap layar setiap output sebagai bukti, lalu isi tabel di bawah.

## 5. Tabel perbandingan (isi dengan data kelompok)
| Metrik | VM | Container | Keterangan |
|---|---|---|---|
| Waktu start (rata-rata 3x, detik) | | | |
| Memori idle | | | VM: `free -m`; container: `docker stats` |
| Ukuran image/disk | | | VM: file .vdi; container: `docker images` |
| Throughput (req/s, ab) | | | opsional |
| Isolasi | hypervisor (kernel sendiri) | namespaces (kernel bersama) | |
| Batas sumber daya | alokasi VirtualBox | cgroups | |
