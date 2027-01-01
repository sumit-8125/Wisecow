#!/usr/bin/env bash
set -euo pipefail

CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-80}"
DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
PROCESS_THRESHOLD="${PROCESS_THRESHOLD:-300}"
LOG_FILE="${LOG_FILE:-./system-health.log}"

read_cpu() {
  awk '/^cpu / { idle=$5; total=0; for (i=2;i<=NF;i++) total+=$i; print total, idle }' /proc/stat
}

read -r total1 idle1 < <(read_cpu)
sleep 1
read -r total2 idle2 < <(read_cpu)
cpu_usage="$(awk -v t1="$total1" -v i1="$idle1" -v t2="$total2" -v i2="$idle2" \
  'BEGIN { dt=t2-t1; di=i2-i1; if (dt<=0) print 0; else printf "%.1f", (dt-di)*100/dt }')"

mem_usage="$(free | awk '/Mem:/ { if ($2>0) printf "%.1f", ($3/$2)*100; else print 0 }')"
disk_usage="$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')"
process_count="$(ps -e --no-headers | wc -l | tr -d ' ')"

alerts=()
awk -v v="$cpu_usage" -v t="$CPU_THRESHOLD" 'BEGIN{exit !(v>t)}' && alerts+=("CPU ${cpu_usage}% > ${CPU_THRESHOLD}%") || true
awk -v v="$mem_usage" -v t="$MEM_THRESHOLD" 'BEGIN{exit !(v>t)}' && alerts+=("Memory ${mem_usage}% > ${MEM_THRESHOLD}%") || true
if (( disk_usage > DISK_THRESHOLD )); then alerts+=("Disk ${disk_usage}% > ${DISK_THRESHOLD}%"); fi
if (( process_count > PROCESS_THRESHOLD )); then alerts+=("Processes ${process_count} > ${PROCESS_THRESHOLD}"); fi

status="HEALTHY"
((${#alerts[@]} == 0)) || status="WARNING"

{
  echo "========== SYSTEM HEALTH =========="
  echo "Timestamp       : $(date -Is)"
  echo "CPU Usage       : ${cpu_usage}%"
  echo "Memory Usage    : ${mem_usage}%"
  echo "Root Disk Usage : ${disk_usage}%"
  echo "Running Process : ${process_count}"
  echo "Status          : ${status}"
  for alert in "${alerts[@]}"; do echo "ALERT: ${alert}"; done
  echo
} | tee -a "$LOG_FILE"

[[ "$status" == "HEALTHY" ]]
