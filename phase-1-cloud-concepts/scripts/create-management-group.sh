#!/usr/bin/env bash
# create-management-group.sh — build Tenant Root Group → mg-lab → current subscription.
# Safe to re-run: creates mg-lab only if missing; moving the subscription again is a no-op.
# Usage: bash phase-1-cloud-concepts/scripts/create-management-group.sh
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

MG_NAME="mg-lab"      # management group ID: permanent, unique in the tenant
MG_DISPLAY="Lab"      # display name: shown in the Portal, can be renamed

SUB_ID=$(az account show --query id -o tsv | tr -d '\r')
TENANT_ID=$(az account show --query tenantId -o tsv | tr -d '\r')   # = Tenant Root Group ID

# 1. Create mg-lab under the Tenant Root Group (skip if it already exists)
existing=$(az account management-group list --query "[?name=='${MG_NAME}'].name" -o tsv | tr -d '\r')
if [[ -n "$existing" ]]; then
  echo "[skip]   ${MG_NAME} already exists"
else
  echo "[create] ${MG_NAME} under Tenant Root Group"
  az account management-group create --name "$MG_NAME" --display-name "$MG_DISPLAY" \
    --parent "$TENANT_ID" -o none
fi

# 2. Move the subscription under mg-lab (a subscription has exactly one parent)
echo "[move]   subscription ${SUB_ID} -> ${MG_NAME}"
az account management-group subscription add --name "$MG_NAME" --subscription "$SUB_ID" -o none

# 3. Show the result
az account management-group show --name "$MG_NAME" --expand \
  --query "{id:name, displayName:displayName, parent:details.parent.displayName, children:children[].displayName}" \
  -o json