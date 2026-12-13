#!/usr/bin/env bash
# Metric functions return plain values so callers can test and format them independently.

cpu_usage_percent() {
  local user nice system idle iowait irq softirq steal
  local idle1 total1 idle2 total2 delta_idle delta_total

  # Read the aggregate CPU counters, wait briefly, then compare deltas.
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  idle1=$((idle + iowait))
  total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
  sleep 1
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  idle2=$((idle + iowait))
  total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

  delta_idle=$((idle2 - idle1))
  delta_total=$((total2 - total1))
  (( delta_total > 0 )) || { echo 0; return; }
  echo $(( (100 * (delta_total - delta_idle)) / delta_total ))
}

memory_usage_percent() {
  # MemAvailable is a better estimate of reclaimable memory than MemFree alone.
  awk '
    /^MemTotal:/ { total=$2 }
    /^MemAvailable:/ { available=$2 }
    END {
      if (total > 0) printf "%d\n", ((total-available)*100/total);
      else exit 1
    }' /proc/meminfo
}

disk_usage_percent() {
  local path="${1:-/}"
  df -P "$path" | awk 'NR==2 {gsub(/%/, "", $5); print $5}'
}

network_bytes() {
  local iface="$1"
  # Read counters from procfs; reject unknown interfaces rather than silently returning zero.
  awk -v wanted="$iface" '
    NR > 2 {
      gsub(/^[ \t]+|[ \t]+$/, "", $1)
      sub(/:$/, "", $1)
      if ($1 == wanted) { print $2, $10; found=1 }
    }
    END { if (!found) exit 1 }
  ' /proc/net/dev
}

top_processes() {
  # ps output is intended for human-readable diagnostics, not machine parsing.
  ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 8
}
