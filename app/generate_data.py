#!/usr/bin/env python3
"""Generator data dummy Toko Online UMKM (Kelas D).

Membuat basis data SQLite berisi produk UMKM, pelanggan, dan riwayat pesanan.
Satu produk ditandai sebagai FLASH SALE dengan stok sangat terbatas. SEMUA DATA FIKTIF.

Pemakaian:  python3 generate_data.py [path_db] [jumlah_pelanggan]
"""
import os
import random
import sqlite3
import sys

DB = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("TOKO_DB", "../data/toko.db")
JUMLAH_PELANGGAN = int(sys.argv[2]) if len(sys.argv) > 2 else 300
random.seed(2026)

NAMA_DEPAN = ["Adi", "Ayu", "Bayu", "Citra", "Dewi", "Dimas", "Eka", "Fajar", "Fitri", "Galih",
              "Hana", "Indra", "Intan", "Joko", "Kiki", "Lestari", "Maya", "Nanda", "Nur", "Putri"]
NAMA_BELAKANG = ["Pratama", "Saputra", "Lestari", "Hidayat", "Nugraha", "Permana", "Kurniawan",
                 "Rahmawati", "Setiawan", "Maulana"]
KOTA = ["Bandung", "Jakarta", "Surabaya", "Semarang", "Yogyakarta", "Medan", "Makassar", "Denpasar"]
KATALOG = {
    "Makanan": ["Keripik Singkong Pedas", "Rengginang Ketan", "Dodol Nanas", "Kerupuk Kulit",
                "Sambal Botol Bawang", "Kue Kering Nastar", "Abon Sapi", "Opak Bakar"],
    "Minuman": ["Kopi Arabika 250 g", "Teh Hijau Daun 100 g", "Wedang Jahe Instan", "Sirup Pala",
                "Bajigur Instan", "Kopi Robusta 500 g"],
    "Kerajinan": ["Tas Anyaman Pandan", "Batik Tulis Katun", "Kalung Manik Kayu", "Tikar Mendong",
                  "Topi Bambu", "Dompet Kulit", "Vas Gerabah", "Sandal Rajut"],
    "Fesyen": ["Kaos Sablon Lokal", "Kemeja Tenun", "Kerudung Motif", "Sarung Tenun", "Jaket Denim Lokal"],
    "Pertanian": ["Bibit Cabai 20 Polybag", "Pupuk Kompos 5 kg", "Madu Hutan 500 ml", "Gula Aren Cetak",
                  "Beras Organik 5 kg"],
}

os.makedirs(os.path.dirname(os.path.abspath(DB)), exist_ok=True)
if os.path.exists(DB):
    os.remove(DB)
con = sqlite3.connect(DB)
cur = con.cursor()
cur.executescript("""
CREATE TABLE produk (id_produk TEXT PRIMARY KEY, nama TEXT, kategori TEXT, harga INTEGER,
                     stok INTEGER, flash_sale INTEGER DEFAULT 0);
CREATE TABLE pelanggan (id_pelanggan TEXT PRIMARY KEY, nama TEXT, kota TEXT);
CREATE TABLE pesanan (id INTEGER PRIMARY KEY AUTOINCREMENT, id_pelanggan TEXT, id_produk TEXT,
                      jumlah INTEGER, total INTEGER, status TEXT DEFAULT 'dibayar',
                      waktu TEXT DEFAULT CURRENT_TIMESTAMP);
""")

produk = []
n = 1
for kategori, daftar in KATALOG.items():
    for nama in daftar:
        produk.append((f"P{n:03d}", nama, kategori, random.randrange(15000, 350000, 500),
                       random.randint(10, 120), 0))
        n += 1
# Produk flash sale: harga miring, stok sangat terbatas.
produk.append(("P999", "FLASH SALE - Paket Kopi dan Gula Aren", "Minuman", 9900, 20, 1))
cur.executemany("INSERT INTO produk VALUES (?,?,?,?,?,?)", produk)

pelanggan = [(f"C{i:04d}", f"{random.choice(NAMA_DEPAN)} {random.choice(NAMA_BELAKANG)}", random.choice(KOTA))
             for i in range(1, JUMLAH_PELANGGAN + 1)]
cur.executemany("INSERT INTO pelanggan VALUES (?,?,?)", pelanggan)

pesanan = []
for _ in range(800):
    idp, _, _, harga, _, fs = random.choice(produk[:-1])
    jumlah = random.randint(1, 3)
    pesanan.append((random.choice(pelanggan)[0], idp, jumlah, harga * jumlah,
                    random.choice(["dibayar", "dikirim", "selesai", "selesai"])))
cur.executemany("INSERT INTO pesanan (id_pelanggan, id_produk, jumlah, total, status) VALUES (?,?,?,?,?)", pesanan)
con.commit()
print(f"Basis data dibuat: {DB}")
print(f"  produk     : {len(produk)} (1 produk flash sale, stok 20)")
print(f"  pelanggan  : {len(pelanggan)}")
print(f"  pesanan    : {len(pesanan)}")
con.close()
