# Bash Log Analyzer

## Project purpose


The included logs are fictional sample data created for this exercise. They do not come from a real application, customer, or production system. The test-runner entries are sample log records, not proof that the described tests were actually executed.

## Project contents

```text
.
├── analyze_logs.sh
├── README.md
└── sample_logs
    ├── application.log
    └── workers.log
```

## Requirements

- Bash
- Standard Linux command-line utilities: `find`, `sort`, `awk`, `basename`, and `date`


## Run the script

From the project directory:

```bash
chmod +x analyze_logs.sh
./analyze_logs.sh ./sample_logs
```

The script writes `summary_report.txt` in the current working directory. View it with:

```bash
cat summary_report.txt
```

Run it again after changing the input logs to see how the report changes.



## Expected behavior

- Exactly one directory argument is required.
- The directory must exist.
- At least one top-level regular file ending in `.log` must be present.
- Filenames containing spaces are handled safely.
- The report contains a section for each discovered log file and overall totals.
- Invalid input produces an error message and a non-zero exit status.

## Scope note

The task is a Bash log-summary script. The sample logs and practice steps provide material for meaningful manual inspection and testing; they do not add requirements such as a test framework, service setup, cron jobs, recursive scanning, or severity classification beyond what the script implements.
