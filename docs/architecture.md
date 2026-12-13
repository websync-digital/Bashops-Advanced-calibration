# Architecture

The CLI scripts in `bin/` compose small functions from `lib/`. Configuration is loaded once
and validated before metrics are collected. Metric functions return values; presentation,
alerting and report generation remain in the calling layer.

## Operational flow

1. Load and validate configuration.
2. Confirm Linux/procfs support.
3. Sample CPU, memory, disk and network counters.
4. Write a timestamped event to the operational log.
5. Compare metrics with configured thresholds and emit alerts.
6. Generate a JSON report for later inspection.

## Design choices

- Bash strict mode (`set -Eeuo pipefail`) surfaces common scripting failures.
- Functions are separated by responsibility for easier testing.
- Config values are validated before arithmetic or path use.
- Reports use timestamps to avoid accidental overwrites.
- Cleanup is scoped to the project reports directory and requires explicit confirmation.
- systemd examples use a dedicated unprivileged account and filesystem hardening.

## Limitations

Network counters are snapshots, not throughput rates. CPU sampling takes approximately one second.
Threshold alerts are written to logs; email, PagerDuty or webhook delivery is intentionally outside
this baseline. systemd examples need path and ownership adjustments before installation.
