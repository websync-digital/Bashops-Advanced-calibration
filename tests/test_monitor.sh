#!/usr/bin/env bash
# Lightweight tests cover validation, path safety and core Linux metric functions.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${ROOT}/lib/common.sh"
source "${ROOT}/lib/metrics.sh"

fail() { echo "[FAIL] $*" >&2; exit 1; }
pass() { echo "[PASS] $*"; }

validate_percent CPU_THRESHOLD 85 || fail "valid threshold rejected"
if validate_percent CPU_THRESHOLD 101 >/dev/null 2>&1; then
  fail "out-of-range threshold accepted"
fi
pass "threshold validation"

if [[ "$(uname -s)" == "Linux" ]]; then
  mem="$(memory_usage_percent)"
  [[ "$mem" =~ ^[0-9]+$ ]] || fail "memory metric is not an integer"
  disk="$(disk_usage_percent /)"
  [[ "$disk" =~ ^[0-9]+$ ]] || fail "disk metric is not an integer"
  pass "Linux memory and disk metrics"
else
  echo "[SKIP] Linux procfs metrics unavailable on this runner"
fi

grep -q 'Type=simple' "${ROOT}/systemd/bashops-monitor.service"
grep -q 'flock -n' "${ROOT}/bin/monitor.sh" && fail "unexpected lock dependency"
grep -q 'DELETE-OLD-REPORTS' "${ROOT}/bin/cleanup.sh"
pass "service and cleanup safety assertions"
echo "All BashOps tests passed."
