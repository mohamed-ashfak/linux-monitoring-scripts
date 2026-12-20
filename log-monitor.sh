#!/usr/bin/env bash
# log-monitor.sh — summarise recent errors and failed logins from system logs.
# Looks at the systemd journal when available, otherwise falls back to
# common log files. Read-only: it never modifies any log.
#
# Usage:  ./log-monitor.sh [hours]   (default: last 24 hours)
# Note:   reading auth logs may require sudo on some systems.

set -euo pipefail

HOURS="${1:-24}"

echo "=================================================="
echo "Log summary — $(hostname) — last ${HOURS} hour(s) — $(date '+%Y-%m-%d %H:%M:%S')"
echo "=================================================="

echo
echo "-- Recent error-level journal entries (max 20) --"
if command -v journalctl >/dev/null 2>&1; then
    # '|| true' so an empty result does not fail the script under pipefail.
    journalctl --since "${HOURS} hours ago" -p err --no-pager -n 20 2>/dev/null \
        || echo "(no journal access or no error entries)"
else
    echo "(journalctl not available on this system)"
fi

echo
echo "-- Failed SSH/password login attempts --"
AUTH_LOG=""
for candidate in /var/log/auth.log /var/log/secure; do
    if [ -r "$candidate" ]; then
        AUTH_LOG="$candidate"
        break
    fi
done

if [ -n "$AUTH_LOG" ]; then
    count="$(grep -c "Failed password" "$AUTH_LOG" || true)"
    echo "Log file: ${AUTH_LOG}"
    echo "Total 'Failed password' lines in file: ${count}"
    echo "Most recent attempts:"
    grep "Failed password" "$AUTH_LOG" | tail -n 5 || echo "(none found)"
elif command -v journalctl >/dev/null 2>&1; then
    echo "Checking journal for failed logins:"
    journalctl --since "${HOURS} hours ago" --no-pager 2>/dev/null \
        | grep -i "failed password" | tail -n 5 \
        || echo "(none found, or journal not readable without sudo)"
else
    echo "(no readable auth log found; try running with sudo)"
fi

echo
echo "-- Currently logged-in users --"
who || true

echo
echo "Summary complete."
