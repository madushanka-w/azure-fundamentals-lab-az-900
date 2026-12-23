#!/usr/bin/env bash
# create-peerings.sh — Phase 2 Step 2: hub-spoke VNet peerings in rg-network (idempotent)
# Usage: bash phase-2-networking/scripts/create-peerings.sh
# Needs: create-vnets.sh run first (vnet-hub, vnet-spoke-app, vnet-spoke-data)


set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

RG="rg-network"

# Stop early (with Azure's own error message) if the resource group or a VNet is missing
az group show -n "$RG" --query name -o tsv > /dev/null
for v in vnet-hub vnet-spoke-app vnet-spoke-data; do
  az network vnet show -g "$RG" -n "$v" --query name -o tsv > /dev/null
done

peering_state() {    # $1 = local vnet, $2 = peering name -> Initiated | Connected | Disconnected | (empty = missing)
  az network vnet peering list -g "$RG" --vnet-name "$1" \
    --query "[?name=='$2'].peeringState | [0]" -o tsv | tr -d '\r'
}

create_peering() {   # $1 = local vnet, $2 = remote vnet, $3 = peering name
  local state
  state=$(peering_state "$1" "$3")

  if [[ "$state" == "Disconnected" ]]; then
    echo "[FIX]    $1/$3 is Disconnected (other half was deleted) -> delete + recreate"
    az network vnet peering delete -g "$RG" --vnet-name "$1" -n "$3" -o none
    state=""
  fi

  if [[ -n "$state" ]]; then
    echo "[SKIP]   $1/$3 already exists ($state)"
  else
    echo "[CREATE] $1/$3 -> $2"
    az network vnet peering create -g "$RG" --vnet-name "$1" -n "$3" \
      --remote-vnet "$2" \
      --allow-vnet-access true \
      --allow-forwarded-traffic false \
      --allow-gateway-transit false \
      --use-remote-gateways false -o none
    echo "         state now: $(peering_state "$1" "$3")"
  fi
}

#              local            remote           peering name
create_peering vnet-hub         vnet-spoke-app   peer-hub-to-spoke-app
create_peering vnet-spoke-app   vnet-hub         peer-spoke-app-to-hub

create_peering vnet-hub         vnet-spoke-data  peer-hub-to-spoke-data
create_peering vnet-spoke-data  vnet-hub         peer-spoke-data-to-hub

# What each VNet can reach through peering ("learns" = the remote VNet's address space)
for v in vnet-hub vnet-spoke-app vnet-spoke-data; do
  echo
  echo "== $v"
  az network vnet peering list -g "$RG" --vnet-name "$v" \
    --query "[].{peering:name, state:peeringState, sync:peeringSyncLevel, learns:join(', ', remoteVirtualNetworkAddressSpace.addressPrefixes)}" \
    -o table
done