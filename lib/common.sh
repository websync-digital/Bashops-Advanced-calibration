#!/usr/bin/env bash
# Shared helpers keep validation and path handling consistent across commands.
set -Eeuo pipefail

BASHOPS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="${BASHOPS_CONFIG:-${BASHOPS_ROOT}/config/monitor.conf}"

load_config() {
  [[ -r "$CONFIG_FILE" ]] || {
    echo "Configuration not found: $CONFIG_FILE" >&2
    echo "Copy config/monitor.conf.example to config/monitor.conf first." >&2
    return 2
  }
  # The config file is shell syntax. Only source a file you control and have reviewed.
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"

  : "${CPU_THRESHOLD:=85}"
  : "${MEMORY_THRESHOLD:=90}"
  : "${DISK_THRESHOLD:=85}"
  : "${NETWORK_INTERFACE:=lo}"
  : "${LOG_DIR:=logs}"
  : "${REPORT_DIR:=reports}"
  : "${SAMPLE_INTERVAL:=10}"
  : "${REPORT_RETENTION_DAYS:=14}"

  validate_percent CPU_THRESHOLD "$CPU_THRESHOLD"
  validate_percent MEMORY_THRESHOLD "$MEMORY_THRESHOLD"
  validate_percent DISK_THRESHOLD "$DISK_THRESHOLD"
  [[ "$SAMPLE_INTERVAL" =~ ^[1-9][0-9]*$ ]] || {
    echo "SAMPLE_INTERVAL must be a positive integer." >&2; return 2;
  }
  [[ "$REPORT_RETENTION_DAYS" =~ ^[0-9]+$ ]] || {
    echo "REPORT_RETENTION_DAYS must be a non-negative integer." >&2; return 2;
  }
  [[ "$NETWORK_INTERFACE" =~ ^[a-zA-Z0-9_.:-]+$ ]] || {
    echo "Invalid network interface name." >&2; return 2;
  }

  # Resolve relative output paths against the repository root for predictable behavior.
  [[ "$LOG_DIR" = /* ]] || LOG_DIR="${BASHOPS_ROOT}/${LOG_DIR}"
  [[ "$REPORT_DIR" = /* ]] || REPORT_DIR="${BASHOPS_ROOT}/${REPORT_DIR}"
  mkdir -p "$LOG_DIR" "$REPORT_DIR"
}

validate_percent() {
  local name="$1" value="$2"
  [[ "$value" =~ ^[0-9]+$ ]] && (( value >= 1 && value <= 100 )) || {
    echo "$name must be an integer between 1 and 100." >&2
    return 2
  }
}

require_linux() {
  [[ "$(uname -s)" == "Linux" ]] || {
    echo "This command requires Linux procfs metrics." >&2
    return 2
  }
}
