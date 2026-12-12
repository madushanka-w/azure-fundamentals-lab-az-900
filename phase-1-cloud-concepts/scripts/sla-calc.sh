#!/usr/bin/env bash
# sla-calc.sh — SLA maths: allowed downtime, and composite SLA for components in series or in parallel.
# No Azure calls, no cost.
# Usage:
#   bash phase-1-cloud-concepts/scripts/sla-calc.sh downtime 99.9
#   bash phase-1-cloud-concepts/scripts/sla-calc.sh serial   99.9 99.99      # every part must work
#   bash phase-1-cloud-concepts/scripts/sla-calc.sh parallel 99.9 99.9       # any one part is enough
set -euo pipefail

MINUTES_PER_MONTH=43800   # 730 h x 60 — the same month the pricing script uses

usage() {
  echo "Usage: $0 downtime <sla%> | serial <sla%> <sla%>... | parallel <sla%> <sla%>..." >&2
  exit 1
}

mode="${1:-}"
if (( $# < 2 )); then usage; fi
shift
slas=("$@")

for s in "${slas[@]}"; do
  if [[ ! "$s" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Not a percentage: $s" >&2
    exit 1
  fi
done

case "$mode" in
  downtime)        if (( ${#slas[@]} != 1 )); then usage; fi ;;
  serial|parallel) if (( ${#slas[@]} < 2 ));  then usage; fi ;;
  *)               usage ;;
esac

awk -v mode="$mode" -v m="$MINUTES_PER_MONTH" -v list="${slas[*]}" '
BEGIN {
  n = split(list, s, " ")
  if (mode == "downtime") {
    result = s[1] / 100
  } else if (mode == "serial") {
    result = 1
    for (i = 1; i <= n; i++) result *= s[i] / 100
  } else {
    fail = 1
    for (i = 1; i <= n; i++) fail *= 1 - s[i] / 100
    result = 1 - fail
  }
  down = (1 - result) * m
  printf "Mode:             %s (%s)\n", mode, list
  printf "Composite SLA:    %.4f%%\n", result * 100
  printf "Allowed downtime: %.1f min/month (= %.0f seconds)\n", down, down * 60
}'