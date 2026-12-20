#!/usr/bin/env bash
# create-vnets.sh — Phase 2 Step 1: hub-spoke VNets + subnets in rg-network (idempotent)
# Usage: bash phase-2-networking/scripts/create-vnets.sh
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

RG="rg-network"

tags=$(lab_tags phase-2 cli) || exit 1
mapfile -t TAGS <<< "$tags"

# Stop early (with Azure's own error message) if the resource group is missing
az group show -n "$RG" --query name -o tsv > /dev/null

vnet_exists() {      # $1 = vnet name
  local count
  count=$(az network vnet list -g "$RG" \
    --query "[?name=='$1'] | length(@)" -o tsv | tr -d '\r')
  [[ "$count" -gt 0 ]]
}

subnet_exists() {    # $1 = vnet name, $2 = subnet name
  local count
  count=$(az network vnet subnet list -g "$RG" --vnet-name "$1" \
    --query "[?name=='$2'] | length(@)" -o tsv | tr -d '\r')
  [[ "$count" -gt 0 ]]
}

create_vnet() {      # $1 = vnet name, $2 = address space
  if vnet_exists "$1"; then
    echo "[SKIP]   $1 already exists"
  else
    echo "[CREATE] $1 ($2)"
    az network vnet create -g "$RG" -n "$1" -l "$LAB_LOCATION" \
      --address-prefixes "$2" --tags "${TAGS[@]}" -o none
  fi
}

create_subnet() {    # $1 = vnet name, $2 = subnet name, $3 = subnet range
  if subnet_exists "$1" "$2"; then
    echo "[SKIP]   $1/$2 already exists"
  else
    echo "[CREATE] $1/$2 ($3)"
    az network vnet subnet create -g "$RG" --vnet-name "$1" -n "$2" \
      --address-prefixes "$3" --default-outbound-access false -o none
  fi
}

#            vnet             subnet       range
create_vnet   vnet-hub                     10.0.0.0/16
create_subnet vnet-hub        snet-shared  10.0.1.0/24

create_vnet   vnet-spoke-app               10.1.0.0/16
create_subnet vnet-spoke-app  snet-web     10.1.1.0/24
create_subnet vnet-spoke-app  snet-app     10.1.2.0/24

create_vnet   vnet-spoke-data              10.2.0.0/16
create_subnet vnet-spoke-data snet-data    10.2.1.0/24
create_subnet vnet-spoke-data snet-pe      10.2.2.0/24

echo
az network vnet list -g "$RG" \
  --query "[].{vnet:name, space:join(', ', addressSpace.addressPrefixes), subnets:join(', ', subnets[].name)}" \
  -o table