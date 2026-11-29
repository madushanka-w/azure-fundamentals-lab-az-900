#!/usr/bin/env bash
# teardown.sh — delete every resource group tagged project=az900-lab (run at the end of each session).
# Usage: bash scripts/teardown.sh          # lists the groups and asks before deleting
#        bash scripts/teardown.sh --yes    # no question (for use in other scripts)
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

names=$(az group list --tag "project=${LAB_PROJECT}" --query "[].name" -o tsv | tr -d '\r')

if [[ -z "$names" ]]; then
  echo "[OK] Nothing to delete: no resource groups tagged project=${LAB_PROJECT}."
  exit 0
fi

mapfile -t groups <<< "$names"
echo "Resource groups tagged project=${LAB_PROJECT}:"
printf '  %s\n' "${groups[@]}"

if [[ "${1:-}" != "--yes" ]]; then
  read -r -p "Delete these ${#groups[@]} group(s) and EVERYTHING inside them? [y/N] " answer
  if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
    echo "Cancelled."
    exit 1
  fi
fi

for rg in "${groups[@]}"; do
  echo "[delete] ${rg}"
  az group delete -n "$rg" --yes --no-wait
done
echo "Deletes started. Check in a minute: az group list --tag project=${LAB_PROJECT} -o table"