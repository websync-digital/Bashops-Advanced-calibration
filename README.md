# BashOps: Server Monitoring and Incident Response Toolkit

A modular Bash operations toolkit for Linux hosts. It collects resource metrics,
detects threshold breaches, records structured events, generates diagnostics,
and provides safe maintenance utilities.

## Capabilities

- CPU utilization sampling from `/proc/stat`.
- Memory and filesystem utilization checks.
- Network interface byte counters and process inspection.
- Configurable thresholds and alert severity.
- Timestamped operational logs and machine-readable JSON reports.
- Diagnostics bundle for incident triage.
- Safe cleanup with explicit confirmation and path restrictions.
- Cron example, optional systemd oneshot service and timer.
- Unit-style tests, ShellCheck and GitHub Actions validation.

## Requirements

- Bash 4+
- Linux (procfs and standard GNU utilities)
- `flock`, `df`, `awk`, `sed`, `date`, `find`, `tar`
- ShellCheck for static analysis (optional but recommended)

GitHub Codespaces is suitable for development and test runs. Some host-level metrics
and systemd/cron behavior may differ from a persistent Linux VM. Demonstrate actual
systemd scheduling on a systemd-enabled Linux host.

## Quick start

```bash
cp config/monitor.conf.example config/monitor.conf
# Edit NETWORK_INTERFACE to match an interface shown by: ip -brief link
chmod +x bin/*.sh
make test
make lint
./bin/monitor.sh --once
./bin/diagnostics.sh
```

## Project structure

```text
bashops-advanced/
├── bin/                 # User-facing commands
├── lib/                 # Reusable metric, logging and validation functions
├── config/              # Runtime configuration template
├── tests/               # Automated checks
├── systemd/             # Optional systemd unit and timer
├── cron/                # Cron scheduling example
├── docs/                # Architecture, operations and incident runbook
├── .github/workflows/   # CI validation
└── Makefile
```

## Safety

The toolkit is read-only for monitoring. Cleanup only targets the configured report
and log directories, validates paths, and requires the exact confirmation phrase.
Review scripts and configuration before running with elevated privileges.
