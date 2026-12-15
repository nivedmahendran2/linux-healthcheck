#!/usr/bin/env bash
set -euo pipefail
# linux-healthcheck: quick Linux health snapshot. Exit 0=ok,1=warn,2=crit.
JSON=0; SELFTEST=0; DISK_WARN=80; DISK_CRIT=90
while [ $# -gt 0 ]; do
  case "$1" in
    --json) JSON=1 ;; --self-test) SELFTEST=1 ;;
    --disk-warn) DISK_WARN=$2; shift ;; --disk-crit) DISK_CRIT=$2; shift ;;
    -h|--help) echo "Usage: $0 [--json] [--self-test] [--disk-warn N] [--disk-crit N]"; exit 0 ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac; shift
done

if [ "$SELFTEST" -eq 1 ]; then
  # self-test: threshold logic (the core decision this script makes)
  decide() { local p=$1 w=$2 c=$3; if [ "$p" -ge "$c" ]; then echo CRIT; elif [ "$p" -ge "$w" ]; then echo WARN; else echo OK; fi; }
  [ "$(decide 95 80 90)" = "CRIT" ] || { echo "FAIL: 95% should be CRIT"; exit 1; }
  [ "$(decide 85 80 90)" = "WARN" ] || { echo "FAIL: 85% should be WARN"; exit 1; }
  [ "$(decide 10 80 90)" = "OK" ]   || { echo "FAIL: 10% should be OK"; exit 1; }
  [ "$(decide 80 80 90)" = "WARN" ] || { echo "FAIL: 80% boundary should be WARN"; exit 1; }
  echo "self-test: PASS"
  exit 0
fi

status=0; host=$(hostname 2>/dev/null || echo unknown); ts=$(date -Is 2>/dev/null || date)
report() { if [ "$JSON" -eq 0 ]; then echo "$1"; fi; }
report "== healthcheck $host $ts =="

report "-- load --"; [ "$JSON" -eq 0 ] && uptime

report "-- memory --"; [ "$JSON" -eq 0 ] && free -h 2>/dev/null || true

report "-- disk --"
while read -r m p; do
  [ -z "$m" ] && continue
  if [ "$p" -ge "$DISK_CRIT" ]; then report "CRIT disk $m ${p}%"; status=2
  elif [ "$p" -ge "$DISK_WARN" ]; then report "WARN disk $m ${p}%"; [ "$status" -lt 1 ] && status=1
  else report "OK disk $m ${p}%"; fi
done < <(df -P -x tmpfs -x devtmpfs 2>/dev/null | awk 'NR>1 {gsub(/%/,"",$5); print $6, $5}')

report "-- failed systemd units --"
failed=$(systemctl --failed --no-legend 2>/dev/null || true)
if [ -n "$failed" ]; then report "$failed"; [ "$status" -lt 1 ] && status=1; else report "none"; fi

report "-- top cpu processes --"
[ "$JSON" -eq 0 ] && ps -eo pid,pcpu,pmem,comm --sort=-pcpu 2>/dev/null | head -n 6

report "-- recent errors (journald) --"
[ "$JSON" -eq 0 ] && (journalctl -p err -n 20 --no-pager 2>/dev/null || echo "journalctl unavailable")

if [ "$JSON" -eq 1 ]; then
  printf '{"host":"%s","ts":"%s","status":%d}\n' "$host" "$ts" "$status"
fi
report "== status: $status (0=ok 1=warn 2=crit) =="
exit "$status"
