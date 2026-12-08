#!/usr/bin/env bash
# explore-regions.sh — read-only report: region count, the lab region, its pair, and availability zones.
# Creates nothing, costs nothing.
# Usage: bash phase-1-cloud-concepts/scripts/explore-regions.sh [region]   (default: LAB_LOCATION)
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

REGION="${1:-$LAB_LOCATION}"
VM_SIZE="Standard_B1s"

# 1. How many regions can this subscription see?
physical=$(az account list-locations --query "length([?metadata.regionType=='Physical'])" -o tsv | tr -d '\r')
echo "== Regions =="
echo "Physical regions visible to this subscription: ${physical}"

# 2. Details of the chosen region
echo
echo "== Region: ${REGION} =="
az account list-locations \
  --query "[?name=='${REGION}'].{name:name, displayName:displayName, geography:metadata.geographyGroup, city:metadata.physicalLocation, pairedRegion:metadata.pairedRegion[0].name}" \
  -o table

# 3. Its paired region (if it has one)
pair=$(az account list-locations --query "[?name=='${REGION}'].metadata.pairedRegion[0].name" -o tsv | tr -d '\r')
echo
if [[ -n "$pair" ]]; then
  echo "== Paired region: ${pair} =="
  az account list-locations \
    --query "[?name=='${pair}'].{name:name, displayName:displayName, city:metadata.physicalLocation, pairedRegion:metadata.pairedRegion[0].name}" \
    -o table
else
  echo "== ${REGION} has no paired region =="
fi

# 4. Availability zones for the lab VM size, and whether THIS subscription may use it
echo
echo "== ${VM_SIZE} in ${REGION} (this takes ~1-2 min) =="
sku=$(az vm list-skus --location "$REGION" --size "$VM_SIZE" --all --resource-type virtualMachines \
  --query "[?name=='${VM_SIZE}'] | [0].{zones:join(' ', locationInfo[0].zones || \`[]\`), restricted:join(', ', restrictions[].join(':', [type, reasonCode]))}" \
  -o tsv | tr -d '\r')

if [[ -z "$sku" ]]; then
  echo "Not offered in ${REGION} at all"
else
  zones=$(cut -f1 <<< "$sku")
  restricted=$(cut -f2 <<< "$sku")
  echo "Zones the region offers: ${zones:-none (not zonal here)}"
  if [[ -z "$restricted" ]]; then
    echo "This subscription:       can use it"
  else
    echo "This subscription:       BLOCKED (${restricted})"
  fi
fi