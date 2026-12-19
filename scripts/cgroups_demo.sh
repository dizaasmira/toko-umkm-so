#!/usr/bin/env bash
# Demonstrasi cgroups: batas ada, lalu dibuktikan bekerja.
# Jalankan dari folder toko-umkm:  bash scripts/cgroups_demo.sh
set -u
echo "### Menjalankan ulang dengan batas sumber daya"
docker compose -f docker-compose.yml -f docker-compose.limit.yml up -d >/dev/null 2>&1
sleep 3
ID=$(docker inspect -f '{{.Id}}' toko-api)
CG=/sys/fs/cgroup/system.slice/docker-$ID.scope

echo; echo "### 1. Batas yang tercatat di Docker"
docker inspect -f 'Memori={{.HostConfig.Memory}} byte | NanoCpus={{.HostConfig.NanoCpus}} | PidsLimit={{.HostConfig.PidsLimit}}' toko-api

echo; echo "### 2. Batas yang tercatat di cgroup kernel ($CG)"
echo -n "memory.max : "; cat $CG/memory.max
echo -n "cpu.max    : "; cat $CG/cpu.max      # \"50000 100000\" = 0,5 CPU
echo -n "pids.max   : "; cat $CG/pids.max

echo; echo "### 3. Uji CPU: 2 loop sibuk, tapi dibatasi 0,5 CPU"
docker exec -d toko-api timeout 12 python3 -c "while True: pass"
docker exec -d toko-api timeout 12 python3 -c "while True: pass"
sleep 6
docker stats --no-stream --format "{{.Name}}  CPU={{.CPUPerc}}  MEM={{.MemUsage}}" toko-api
echo "(CPU harus mendekati 50%, bukan 200%)"
sleep 7

echo; echo "### 4. Uji memori: alokasi 300 MB padahal batas 128 MB"
docker exec toko-api python3 -c "x = b'x' * (300*1024*1024); print('berhasil')"
echo "Kode keluar: $? (137 = dimatikan SIGKILL oleh OOM killer)"
echo -n "memory.events : "; tr '\n' ' ' < $CG/memory.events; echo
echo "(oom_kill > 0 membuktikan batas memori ditegakkan)"
