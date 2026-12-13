#!/usr/bin/env bash
# Reports are both readable in a terminal and parseable by downstream tools.

write_report() {
  local cpu="$1" memory="$2" disk="$3" rx="$4" tx="$5"
  local stamp report
  stamp="$(date --utc +%Y%m%dT%H%M%SZ)"
  report="${REPORT_DIR}/host-${stamp}.json"

  # Values here are numeric or validated interface counters, so no user text is interpolated.
  cat > "$report" <<EOF
{
  "timestamp": "$(date --utc +%Y-%m-%dT%H:%M:%SZ)",
  "hostname": "$(hostname)",
  "cpu_percent": ${cpu},
  "memory_percent": ${memory},
  "root_disk_percent": ${disk},
  "network_rx_bytes": ${rx},
  "network_tx_bytes": ${tx}
}
EOF
  printf '%s\n' "$report"
}
