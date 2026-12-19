#!/usr/bin/env bash
# Demonstrasi isolasi namespaces. Jalankan dari folder toko-umkm (butuh sudo):
#   sudo bash scripts/namespaces_demo.sh
set -u
PID=$(docker inspect -f '{{.State.Pid}}' toko-api)   # PID container, dilihat dari host

echo "### 1. PID namespace: PID di dalam vs di host"
echo "-- di dalam container:"; docker exec toko-api ps aux
echo "-- di host, proses yang sama punya PID $PID:"; ps -o pid,user,cmd -p "$PID"

echo; echo "### 2. UTS namespace: hostname terpisah"
echo "host      : $(hostname)"
echo "container : $(docker exec toko-api hostname)"

echo; echo "### 3. Network namespace: antarmuka jaringan terpisah"
echo "-- di dalam container:"; docker exec toko-api python3 -c "import socket;print(socket.gethostbyname(socket.gethostname()))"
echo "-- lihat dari host dengan nsenter:"; nsenter -t "$PID" -n ip -brief addr

echo; echo "### 4. Mount namespace: filesystem terpisah"
echo "-- isi / di container (bukan filesystem host):"; docker exec toko-api ls /
echo "-- ada /opt/toko-umkm di container, host:"; docker exec toko-api ls /opt/toko-umkm

echo; echo "### 5. Bukti: inode namespace berbeda antara host dan container"
for ns in pid net mnt uts ipc; do
  printf "%-4s host=%s  container=%s\n" "$ns" "$(readlink /proc/1/ns/$ns)" "$(readlink /proc/$PID/ns/$ns)"
done

echo; echo "### 6. Daftar namespace container"
lsns -p "$PID"
