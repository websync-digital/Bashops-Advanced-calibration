#!/usr/bin/env bash
#
# analyze_logs.sh
#
# Create a summary report for all .log files in a folder.
#
# Usage:
#   ./analyze_logs.sh PATH_TO_LOG_FOLDER
#
# The report is written to summary_report.txt in the current directory.

set -o pipefail

# Show the correct usage when the user does not provide exactly one argument.
if [[ "$#" -ne 1 ]]; then
    echo "Usage: $0 PATH_TO_LOG_FOLDER" >&2
    exit 1
fi

log_dir=$1
report_file="summary_report.txt"

# Make sure the supplied path is an existing directory.
if [[ ! -d "$log_dir" ]]; then
    echo "Error: '$log_dir' is not a directory or does not exist." >&2
    exit 1
fi

# Collect .log files safely, including filenames that contain spaces.
mapfile -d '' log_files < <(find "$log_dir" -maxdepth 1 -type f -name '*.log' -print0 | sort -z)

if [[ "${#log_files[@]}" -eq 0 ]]; then
    echo "Error: no .log files found in '$log_dir'." >&2
    exit 1
fi

# Start a fresh report.
{
    echo "LOG SUMMARY REPORT"
    echo "=================="
    echo "Source folder: $log_dir"
    echo "Generated:     $(date)"
    echo
    echo "FILES PROCESSED"
    echo "---------------"
} > "$report_file"

total_files=0
total_lines=0
total_errors=0
total_warnings=0
total_info=0

# Process each log file and add its statistics to the report.
for log_file in "${log_files[@]}"; do
    # Count lines and common severity labels without changing the source log.
    read -r lines errors warnings info < <(
        awk '
            BEGIN {
                lines = errors = warnings = info = 0
            }
            {
                lines++
                text = toupper($0)

                if (text ~ /ERROR/)   errors++
                if (text ~ /WARNING/) warnings++
                if (text ~ /INFO/)    info++
            }
            END {
                printf "%d %d %d %d\n", lines, errors, warnings, info
            }
        ' "$log_file"
    )

    printf '%s\n' "File: $(basename "$log_file")" >> "$report_file"
    printf '  Lines: %d | ERROR: %d | WARNING: %d | INFO: %d\n\n' \
        "$lines" "$errors" "$warnings" "$info" >> "$report_file"

    total_files=$((total_files + 1))
    total_lines=$((total_lines + lines))
    total_errors=$((total_errors + errors))
    total_warnings=$((total_warnings + warnings))
    total_info=$((total_info + info))
done

# Add overall totals after all files have been processed.
{
    echo "OVERALL TOTALS"
    echo "--------------"
    printf 'Files processed: %d\n' "$total_files"
    printf 'Total lines:     %d\n' "$total_lines"
    printf 'ERROR entries:   %d\n' "$total_errors"
    printf 'WARNING entries: %d\n' "$total_warnings"
    printf 'INFO entries:    %d\n' "$total_info"
} >> "$report_file"

echo "Report created successfully: $report_file"
