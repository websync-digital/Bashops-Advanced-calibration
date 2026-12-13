#!/usr/bin/env bash
# Centralized logging gives every command consistent timestamps and severity labels.

log_event() {
  local level="$1"; shift
  local message="$*"
  local timestamp
  timestamp="$(date --utc +%Y-%m-%dT%H:%M:%SZ)"
  printf '%s [%s] %s\n' "$timestamp" "$level" "$message" | tee -a "${LOG_DIR}/bashops.log"
}

log_alert() {
  log_event "ALERT" "$*"
}

log_error() {
  log_event "ERROR" "$*" >&2
}
