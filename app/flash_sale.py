#!/usr/bin/env python3
"""Simulasi flash sale dengan pengukuran performa dan overselling."""

import argparse
import concurrent.futures as cf
import json
import time
import urllib.error
import urllib.request
from collections import Counter

p = argparse.ArgumentParser(description="Simulasi flash sale")
p.add_argument("--url", default="http://localhost/api")
p.add_argument("--pembeli", type=int, default=100)
p.add_argument("--produk", default="P999")
arg = p.parse_args()


def get(path):
    with urllib.request.urlopen(arg.url + path, timeout=10) as r:
        return json.load(r)


def beli(i):
    body = json.dumps({
        "id_pelanggan": f"C{(i % 300) + 1:04d}",
        "id_produk": arg.produk,
        "jumlah": 1
    }).encode()

    req = urllib.request.Request(
        arg.url + "/checkout",
        data=body,
        method="POST",
        headers={"Content-Type": "application/json"}
    )

    mulai = time.perf_counter()
    try:
        with urllib.request.urlopen(req, timeout=30) as r:
            status = r.status
    except urllib.error.HTTPError as e:
        status = e.code
    except Exception as e:
        status = "gagal: " + type(e).__name__

    durasi = (time.perf_counter() - mulai) * 1000
    return status, durasi


awal = get(f"/produk?id={arg.produk}")["stok"]
print(f"Produk: {arg.produk}")
print(f"Stok awal: {awal}")
print(f"Jumlah pembeli: {arg.pembeli}")

t0 = time.perf_counter()
with cf.ThreadPoolExecutor(max_workers=arg.pembeli) as ex:
    hasil_detail = list(ex.map(beli, range(arg.pembeli)))
total_waktu = time.perf_counter() - t0

akhir = get(f"/produk?id={arg.produk}")["stok"]
hasil = Counter(status for status, _ in hasil_detail)
latensi = sorted(ms for _, ms in hasil_detail)

p95 = latensi[max(0, int(0.95 * len(latensi) + 0.999999) - 1)]
rata_rata = sum(latensi) / len(latensi)

berhasil = hasil.get(201, 0)
ditolak = hasil.get(409, 0)
gagal = len(hasil_detail) - berhasil - ditolak
print("Detail kegagalan:", {str(k): v for k, v in hasil.items() if k not in (201, 409)})
ekspektasi = min(arg.pembeli, awal)

print(f"\nDurasi total       : {total_waktu:.3f} detik")
print(f"Berhasil (201)     : {berhasil}")
print(f"Stok habis (409)   : {ditolak}")
print(f"Kegagalan lain     : {gagal}")
print(f"Stok akhir         : {akhir}")
print(f"Rata-rata respons  : {rata_rata:.2f} ms")
print(f"P95 respons        : {p95:.2f} ms")
print(f"Persentase gagal   : {gagal / len(hasil_detail) * 100:.2f}%")

if awal > 0 and berhasil == awal - akhir and akhir >= 0 and berhasil == ekspektasi and gagal == 0:
    print("\nHASIL: LULUS - tidak terjadi overselling.")
else:
    print("\nHASIL: TIDAK LULUS - periksa transaksi dan respons API.")
