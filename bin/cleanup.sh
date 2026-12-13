#!/usr/bin/env bash
# Cleanup is intentionally constrained to the configured report directory.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${ROOT}/lib/common.sh"
source "${ROOT}/lib/logging.sh"

load_config
[[ "$REPORT_DIR" == "${ROOT}/reports" || "$REPORT_DIR" == "${ROOT}/reports/"* ]] || {
  echo "Refusing cleanup: REPORT_DIR must remain inside the repository reports directory." >&2
  exit 3
}
cutoff="$REPORT_RETENTION_DAYS"
echo "This will delete report files older than ${cutoff} days from: ${REPORT_DIR}"
read -r -p "Type DELETE-OLD-REPORTS to continue: " answer
[[ "$answer" == "DELETE-OLD-REPORTS" ]] || { echo "Cancelled."; exit 1; }

find "$REPORT_DIR" -maxdepth 1 -type f -mtime "+${cutoff}" -print -delete
log_event INFO "old report cleanup completed"
