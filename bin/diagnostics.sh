#!/usr/bin/env bash
# Collect a bounded diagnostic snapshot to help investigate an incident.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${ROOT}/lib/common.sh"
source "${ROOT}/lib/metrics.sh"
source "${ROOT}/lib/logging.sh"

require_linux
load_config
stamp="$(date --utc +%Y%m%dT%H%M%SZ)"
bundle="${REPORT_DIR}/diagnostics-${stamp}.txt"

{
  echo "BashOps diagnostic snapshot"
  echo "Timestamp: $(date --utc --iso-8601=seconds)"
  echo "Host: $(hostname)"
  echo
  echo "== Uptime =="; uptime
  echo
  echo "== Memory =="; free -h
  echo
  echo "== Filesystems =="; df -h
  echo
  echo "== Network interface =="; ip -brief address show "$NETWORK_INTERFACE" 2>&1 || true
  echo
  echo "== Top processes =="; top_processes
  echo
  echo "== Recent BashOps log =="; tail -n 50 "${LOG_DIR}/bashops.log" 2>/dev/null || true
} > "$bundle"

log_event INFO "diagnostics written to ${bundle}"
printf 'Diagnostic report: %s\n' "$bundle"
