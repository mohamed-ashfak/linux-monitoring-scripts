#!/usr/bin/env bash
# system-health.sh — quick health report for a Linux server.
# Shows uptime, load, CPU, memory, disk usage (with warnings over a
# threshold), and the top processes by CPU and memory.
#
# Usage:  ./system-health.sh [disk_warning_percent]   (default: 80)
# Cron example (every hour, append to a log):
#   0 * * * * /path/to/system-health.sh >> /var/log/system-health.log 2>&1

set -euo pipefail

DISK_WARN_PERCENT="${1:-80}"

echo "=================================================="
echo "System health report — $(hostname) — $(date '+%Y-%m-%d %H:%M:%S')"
echo "=================================================="

echo
echo "-- Uptime and load average --"
uptime

echo
echo "-- Memory --"
free -h

echo
echo "-- Disk usage (warning above ${DISK_WARN_PERCENT}%) --"
# df -P keeps one line per filesystem; skip the header with tail.
df -P -h | tail -n +2 | while read -r filesystem size used avail capacity mountpoint; do
    percent="${capacity%\%}"
    status="OK"
    if [ "$percent" -ge "$DISK_WARN_PERCENT" ]; then
        status="WARNING: disk nearly full"
    fi
    printf '%-20s %6s used of %6s (%s) on %s [%s]\n' \
        "$filesystem" "$used" "$size" "$capacity" "$mountpoint" "$status"
done

echo
echo "-- Top 5 processes by CPU --"
ps aux --sort=-%cpu | head -n 6

echo
echo "-- Top 5 processes by memory --"
ps aux --sort=-%mem | head -n 6

echo
echo "Report complete."
