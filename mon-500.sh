#!/bin/bash
echo "# $(hostname) | mulai $(date)"
while true; do
  S=$(docker stats --no-stream --format '{{.MemUsage}} {{.MemPerc}} pid={{.PIDs}} cpu={{.CPUPerc}}' toko-api)
  F=$(free -m | awk '/Mem:/{m=$3} /Swap:/{s=$3} END{print "ram_used_MiB="m" swap_used_MiB="s}')
  echo "$(date +%T) $S $F"
  sleep 1
done
