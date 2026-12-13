#!/usr/bin/env bash
# create-resource-groups.sh — create the four lab resource groups with the standard tags.
# Safe to re-run: groups that already exist are left unchanged.
# Usage: bash phase-1-cloud-concepts/scripts/create-resource-groups.sh [phase-N]   (default: phase-1)
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

PHASE="${1:-phase-1}"
RESOURCE_GROUPS=(rg-network rg-compute rg-data rg-mgmt)

tags=$(lab_tags "$PHASE" cli) || exit 1
mapfile -t TAGS <<< "$tags"

for rg in "${RESOURCE_GROUPS[@]}"; do
  if [[ "$(az group exists -n "$rg" | tr -d '\r')" == "true" ]]; then
    echo "[skip]   ${rg} already exists"
  else
    echo "[create] ${rg}"
    az group create -n "$rg" -l "$LAB_LOCATION" --tags "${TAGS[@]}" -o none
  fi
done

az group list --tag "project=${LAB_PROJECT}" \
  --query "[].{name:name, location:location, phase:tags.phase, managedBy:tags.managedBy}" -o table