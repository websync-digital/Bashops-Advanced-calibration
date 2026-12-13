#!/usr/bin/env bash
# Main monitoring entry point. Use --once for a single auditable sample.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/common.sh
source "${ROOT}/lib/common.sh"
# shellcheck source=../lib/logging.sh
source "${ROOT}/lib/logging.sh"
# shellcheck source=../lib/metrics.sh
source "${ROOT}/lib/metrics.sh"
# shellcheck source=../lib/report.sh
source "${ROOT}/lib/report.sh"

MODE="${1:---once}"
[[ "$MODE" == "--once" || "$MODE" == "--watch" ]] || {
  echo "Usage: $0 [--once|--watch]" >&2; exit 2;
}

require_linux
load_config

collect_sample() {
  local cpu memory disk rx tx report
  cpu="$(cpu_usage_percent)"
  memory="$(memory_usage_percent)"
  disk="$(disk_usage_percent /)"
  read -r rx tx < <(network_bytes "$NETWORK_INTERFACE")

  log_event "INFO" "sample cpu=${cpu}% memory=${memory}% disk=${disk}% interface=${NETWORK_INTERFACE} rx=${rx} tx=${tx}"

  # Each threshold is checked separately so every breached condition is visible.
  (( cpu < CPU_THRESHOLD )) || log_alert "CPU utilization ${cpu}% reached threshold ${CPU_THRESHOLD}%"
  (( memory < MEMORY_THRESHOLD )) || log_alert "Memory utilization ${memory}% reached threshold ${MEMORY_THRESHOLD}%"
  (( disk < DISK_THRESHOLD )) || log_alert "Root filesystem utilization ${disk}% reached threshold ${DISK_THRESHOLD}%"

  report="$(write_report "$cpu" "$memory" "$disk" "$rx" "$tx")"
  printf 'Report: %s\n' "$report"
}

if [[ "$MODE" == "--once" ]]; then
  collect_sample
else
  # Continuous mode handles termination cleanly and pauses between samples.
  trap 'log_event INFO "monitor stopped"; exit 0' INT TERM
  while true; do
    collect_sample
    sleep "$SAMPLE_INTERVAL"
  done
fi
