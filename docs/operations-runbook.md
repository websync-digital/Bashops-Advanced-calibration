# Operations and incident response runbook

## Routine check

```bash
./bin/monitor.sh --once
./bin/diagnostics.sh
tail -n 30 logs/bashops.log
```

## Investigate high CPU

1. Run `./bin/diagnostics.sh`.
2. Inspect the top-process section.
3. Confirm whether the load is sustained with `./bin/monitor.sh --watch`.
4. Record the suspected process and relevant evidence before taking action.

## Investigate disk pressure

1. Inspect `df -h`.
2. Identify large directories with `du -xhd1 /var 2>/dev/null | sort -h`.
3. Do not delete files blindly. Identify ownership and service dependencies first.
4. Use the cleanup command only for generated reports after reviewing its target path.

## Scheduling

Use the cron example for a persistent host, or install the systemd timer on a systemd-enabled VM.
GitHub Codespaces may not provide a persistent systemd manager or long-lived cron daemon.

## Evidence

Capture actual command output and timestamps. Do not report an alert, test, timer, or recovery as
successful unless it was run and verified in the target environment.
