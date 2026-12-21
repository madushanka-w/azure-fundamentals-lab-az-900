#!/usr/bin/env bash
# check-tags.sh — report resource groups and resources missing the lab's required tags.
# Standard: docs/naming-and-tagging.md
# Usage:
#   bash check-tags.sh               # check resource groups AND resources (default)
#   bash check-tags.sh --groups      # resource groups only
#   bash check-tags.sh --resources   # individual resources only
# Exit code: 0 = all compliant, 1 = at least one problem
# An empty list (e.g. after teardown) passes with "No … found — nothing to check."

set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

usage() {
  echo "Usage: bash check-tags.sh [--groups | --resources]" >&2
  exit 1
}

case "${1:-}" in
  "")          modes=(groups resources) ;;
  --groups)    modes=(groups) ;;
  --resources) modes=(resources) ;;
  *)           usage ;;
esac

# JMESPath list of allowed managedBy values, e.g. ['portal','cli','bicep','terraform']
allowed=$(printf "'%s'," "${LAB_MANAGED_BY[@]}")
allowed="[${allowed%,}]"

problems=0

check() {   # $1 = groups | resources
  local -a list_cmd
  local label show skip key rule bad total found=0

  if [[ "$1" == "resources" ]]; then
    list_cmd=(az resource list)
    label="resources"
    show="[resourceGroup, name]"
    # Skip resources inside resource groups that Azure creates for itself
    skip="resourceGroup != 'NetworkWatcherRG' && !starts_with(resourceGroup, 'DefaultResourceGroup-')"
  else
    list_cmd=(az group list)
    label="resource groups"
    show="name"
    skip="name != 'NetworkWatcherRG' && !starts_with(name, 'DefaultResourceGroup-')"
  fi

    # Count the items this mode will check (Azure's own RGs excluded)
  total=$("${list_cmd[@]}" --query "[?${skip}] | length(@)" -o tsv | tr -d '\r')
  if (( total == 0 )); then
    echo "[OK] No ${label} found — nothing to check."
    return 0
  fi

  for key in "${LAB_REQUIRED_TAGS[@]}"; do
    # Each rule is TRUE for a broken item. "|| ''" turns a missing tag into an empty string.
    case "$key" in
      project)   rule="tags.project != '${LAB_PROJECT}'" ;;
      env)       rule="tags.env != '${LAB_ENV}'" ;;
      owner)     rule="tags.owner != '${LAB_OWNER}'" ;;
      phase)     rule="!starts_with(tags.phase || '', 'phase-')" ;;
      managedBy) rule="!contains(${allowed}, tags.managedBy || '')" ;;
    esac

    bad=$("${list_cmd[@]}" --query "[?(${rule}) && ${skip}].${show}" -o tsv | tr -d '\r')
    if [[ -n "$bad" ]]; then
      echo "[FAIL] '${key}' missing or wrong on ${label}:"
      sed 's/^/         /' <<< "$bad"
      found=1
    fi
  done

  if (( found == 0 )); then
    echo "[OK] ${total} ${label} checked — all have the required tags."
  else
    problems=1
  fi
}

for mode in "${modes[@]}"; do
  check "$mode"
done
exit "$problems"