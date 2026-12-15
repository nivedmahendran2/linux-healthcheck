# linux-healthcheck

Small Bash script I use to grab a quick health snapshot on a Linux box when something feels off (or before/after a change).

## What it checks
- load / uptime
- memory (`free -h`)
- disk usage per filesystem (warn/crit thresholds)
- failed systemd units
- top CPU processes
- last errors from journald

## Usage
```bash
chmod +x healthcheck.sh
./healthcheck.sh

# machine-readable
./healthcheck.sh --json

# tweak disk thresholds (defaults: warn 80, crit 90)
./healthcheck.sh --disk-warn 75 --disk-crit 90
```

Exit codes: `0` ok, `1` warning, `2` critical (handy for cron/alerting).

## Self-test
The threshold logic has a tiny built-in check:
```bash
./healthcheck.sh --self-test
```

## Cron example
```cron
*/10 * * * * /usr/local/bin/healthcheck.sh --json >> /var/log/healthcheck.log 2>&1
```

## Notes / TODO
- tested on Ubuntu; should work on most systemd distros
- want to add inode check + a simple mail/webhook alert
