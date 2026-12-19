#!/bin/bash
SRC=/mnt/toko-btrfs
DST=/mnt/toko-btrfs/snapshots
TS=$(date +%Y%m%d-%H%M%S)
btrfs subvolume snapshot -r $SRC $DST/auto-$TS && echo "$TS" >> /var/log/snap-toko.log
btrfs subvolume list -s $SRC | grep 'path snapshots/auto-' | sort -n -k2 | head -n -8 | awk -v s="$SRC" '{print s "/" $NF}' | xargs -r btrfs subvolume delete
