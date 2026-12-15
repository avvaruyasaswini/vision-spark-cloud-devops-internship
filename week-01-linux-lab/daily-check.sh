
#!/bin/bash

# Find the lab directory
LAB_DIR="$(cd "$(dirname "$0")" && pwd)"
REPORT_DIR="$LAB_DIR/reports"

mkdir -p "$REPORT_DIR"

# Generate a UTC timestamped report
REPORT_FILE="$REPORT_DIR/daily-report-$(date -u +%Y%m%d-%H%M%S).txt"

# Input arguments
LOG_FILE="${1:-$LAB_DIR/sample.log}"
DISK_THRESHOLD="${2:-80}"

# Validate threshold
if ! [[ "$DISK_THRESHOLD" =~ ^[0-9]+$ ]] || (( DISK_THRESHOLD > 100 )); then
    echo "Error: Threshold must be a whole number between 0 and 100."
    exit 2
fi

EXIT_CODE=0

# Save output to screen and report
exec > >(tee "$REPORT_FILE")

echo "================================"
echo "       DAILY SERVER REPORT"
echo "================================"

echo ""
echo "Report Date: $(date -u)"

echo ""
echo "------ DISK INFORMATION ------"

df -h /

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: ${DISK_USAGE}%"
echo "Disk Threshold: ${DISK_THRESHOLD}%"

if (( DISK_USAGE > DISK_THRESHOLD )); then
    echo "WARNING: Disk usage exceeds threshold!"
    EXIT_CODE=1
else
    echo "Disk usage is within threshold."
fi

echo ""
echo "------ MEMORY INFORMATION ------"

free -h

echo ""
echo "------ APPLICATION LOG SUMMARY ------"

if [ -f "$LOG_FILE" ]; then

    ERROR_COUNT=$(grep -c "ERROR" "$LOG_FILE" || true)
    WARNING_COUNT=$(grep -c "WARN" "$LOG_FILE" || true)

    echo "Log File: $LOG_FILE"
    echo "Error Count: $ERROR_COUNT"
    echo "Warning Count: $WARNING_COUNT"

else
    echo "Error: Log file '$LOG_FILE' does not exist."
    EXIT_CODE=3
fi

echo ""
echo "Report saved to: $REPORT_FILE"
echo "Exit Status: $EXIT_CODE"

exit "$EXIT_CODE"
