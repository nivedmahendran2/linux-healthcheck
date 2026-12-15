# linux-healthcheck

One-command Linux health report for fast troubleshooting (CPU, memory, disk, failed services, recent errors).

## What it does
- Prints a quick health snapshot and exits non-zero on critical issues (cron/alert friendly).
- Checks: load, memory, disk usage/inodes, failed systemd units, top CPU/mem processes, recent journald errors.

## Tech stack
- Bash (core), optional Python formatter
- Linux: systemd, journalctl, df, ps, top

## Key features
- `./healthcheck.sh` human-readable report; `--json` for machine use
- Warn/crit thresholds (disk, load)
- `systemctl --failed` + last 50 error lines (`journalctl -p err -n 50`)
- Cron-ready exit codes: 0 OK, 1 warn, 2 critical

## Quick start
```bash
chmod +x healthcheck.sh
./healthcheck.sh
./healthcheck.sh --json
```

## Cron example
```cron
*/10 * * * * /usr/local/bin/healthcheck.sh --json >> /var/log/healthcheck.log 2>&1
```

## README outline / next
- [ ] add `healthcheck.sh` with threshold flags
- [ ] sample output
- [ ] tested on Ubuntu/RHEL

## Resume bullet
Built a Bash Linux health-check tool that flags CPU/disk/service failures and parses journald errors, cutting manual triage time.
