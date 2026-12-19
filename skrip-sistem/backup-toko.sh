#!/bin/bash
SRC=/mnt/toko-btrfs/uji-flash-sale-run
DST=/backup-lokal
TS=$(date +%Y%m%d-%H%M%S)
mkdir -p $DST
python3 - <<PY
import sqlite3
s=sqlite3.connect("file:$SRC/toko.db?mode=ro",uri=True)
d=sqlite3.connect("/tmp/toko-$TS.db"); s.backup(d); d.close(); s.close()
PY
tar -czf $DST/toko-$TS.tar.gz --exclude=toko.db -C $SRC . -C /tmp toko-$TS.db
rm -f /tmp/toko-$TS.db
sha256sum $DST/toko-$TS.tar.gz > $DST/toko-$TS.sha256
echo "$TS" >> $DST/backup.log
