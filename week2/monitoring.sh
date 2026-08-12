#!/bin/bash
set -euo pipefail

DISK_THRESHOLD=80

echo "========================================="
echo "  Server Health Report — $(date)"
echo "========================================="

# Disk check
DISK_USAGE=$(df / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    echo "⚠  DISK WARNING: ${DISK_USAGE}% used (limit: ${DISK_THRESHOLD}%)"
else
    echo "✓  Disk: ${DISK_USAGE}% used"
fi

# Memory check
TOTAL=$(free -m | awk 'NR==2{print $2}')
USED=$(free -m | awk 'NR==2{print $3}')
FREE=$(free -m | awk 'NR==2{print $4}')

echo "✓  Memory: ${USED}MB used / ${FREE}MB free / ${TOTAL}MB total"

# CPU load
LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d',' -f1 | xargs)

echo "✓  CPU Load (1min avg): ${LOAD}"

# Check if Nginx is running
if command -v nginx &>/dev/null; then
    if systemctl is-active --quiet nginx; then
        echo "✓  Nginx: running"
    else
        echo "⚠  Nginx: NOT running"
    fi
fi

echo "========================================="
