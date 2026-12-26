# Linux System Monitoring Scripts

## Architecture

[![linux-monitoring-scripts architecture diagram](https://gitdiagram.com/mohamed-ashfak/linux-monitoring-scripts/diagram.png)](https://gitdiagram.com/mohamed-ashfak/linux-monitoring-scripts)

A personal learning/portfolio project by **Mohamed Ashfak** (Sharjah, UAE),
built with AI assistance to practise Linux administration and Bash scripting.
These are practice scripts, not tools from an employer production environment.

## What it does

Two read-only Bash scripts for checking a Linux server's health:

### `system-health.sh`

Prints a one-screen report: uptime/load average, memory, disk usage for every
filesystem (with a `WARNING` when usage passes a threshold, default 80%),
and the top 5 processes by CPU and by memory.

```bash
chmod +x system-health.sh
./system-health.sh        # warn when a disk is 80%+ full
./system-health.sh 90     # custom threshold: 90%
```

### `log-monitor.sh`

Summarises recent problems: error-level entries from the systemd journal and
failed SSH/password login attempts (from `/var/log/auth.log`,
`/var/log/secure`, or the journal), plus currently logged-in users.

```bash
chmod +x log-monitor.sh
./log-monitor.sh          # last 24 hours
./log-monitor.sh 6        # last 6 hours
sudo ./log-monitor.sh     # if auth logs need root to read
```

## Architecture / how it works

```
system-health.sh                     log-monitor.sh
  uptime  -> load average              journalctl -p err -> recent errors
  free -h -> memory                    grep "Failed password" -> brute-force signs
  df -P   -> disk % + threshold warn   who -> logged-in users
  ps aux  -> top CPU/memory procs
        |                                    |
        +------> plain-text report <---------+
                 (easy to log, email, or cron)
```

Both scripts use `set -euo pipefail` so errors surface instead of silently
producing wrong output, quote all variables, and never modify the system —
they only read and report. That makes them safe to schedule with cron:

```cron
0 * * * * /home/user/linux-monitoring-scripts/system-health.sh >> /var/log/system-health.log 2>&1
```

## Sample output (illustrative)

```
==================================================
System health report — myserver — 2026-12-20 21:30:00
==================================================

-- Disk usage (warning above 80%) --
/dev/sda1               18G used of    40G (45%) on / [OK]
/dev/sdb1              85G used of   100G (85%) on /data [WARNING: disk nearly full]
```

## What I learned

- The core admin commands behind every monitoring tool: `uptime`, `free`,
  `df`, `ps`, `journalctl`, `grep`, `who`.
- Defensive Bash: `set -euo pipefail`, quoting variables, handling commands
  that legitimately return non-zero (e.g. `grep` finding nothing).
- Threshold-based alerting: a report is more useful when it flags the one
  line that needs attention.
- Log files differ by distro (`auth.log` on Debian/Ubuntu, `secure` on
  RHEL-family), so scripts should detect rather than assume.

## Interview talking points

- "Before reaching for Prometheus/Grafana, I learned what they measure by
  scripting the checks myself."
- Explain load average vs CPU percentage, and why disk-full is a classic
  cause of "the server suddenly broke".
- Explain why failed-login monitoring matters (brute-force detection) and
  what the next step would be: alerting (email/Telegram) and tools like
  fail2ban.
- Next steps: add email alerts on WARNING, or export metrics for Prometheus.
