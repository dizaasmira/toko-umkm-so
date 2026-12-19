#!/bin/sh
# Buat data dummy hanya jika basis data belum ada (volume masih kosong)
if [ ! -f "$TOKO_DB" ]; then
  python3 app/generate_data.py "$TOKO_DB" 300
fi
exec python3 app/api.py
