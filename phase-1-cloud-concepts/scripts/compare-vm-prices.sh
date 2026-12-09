#!/usr/bin/env bash
# compare-vm-prices.sh — pay-as-you-go Linux list price of one VM size in several regions,
# from the public Azure Retail Prices API (no login needed, no cost).
# Usage: bash phase-1-cloud-concepts/scripts/compare-vm-prices.sh [vm-size] [region ...]
#   default: Standard_B1s in LAB_LOCATION, eastasia, centralindia
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

VM_SIZE="${1:-Standard_B1s}"
if (( $# > 0 )); then shift; fi          # drop the size; whatever is left are regions
REGIONS=("$@")
if (( ${#REGIONS[@]} == 0 )); then
  REGIONS=("$LAB_LOCATION" eastasia centralindia)
fi

API="https://prices.azure.com/api/retail/prices"
HOURS_PER_MONTH=730

printf '%-16s %-14s %10s %12s\n' "Region" "Size" "USD/hour" "USD/month"
for region in "${REGIONS[@]}"; do
  filter="serviceName eq 'Virtual Machines' and armRegionName eq '${region}' and armSkuName eq '${VM_SIZE}' and priceType eq 'Consumption'"
  url="${API}?\$filter=${filter// /%20}"

  price=$(az rest --method get --skip-authorization-header --url "$url" \
    --query "Items[?!contains(productName, 'Windows') && !contains(skuName, 'Spot') && !contains(skuName, 'Low Priority')] | [0].retailPrice" \
    -o tsv | tr -d '\r')

  if [[ -z "$price" ]]; then
    printf '%-16s %-14s %10s %12s\n' "$region" "$VM_SIZE" "n/a" "n/a"
  else
    monthly=$(awk -v p="$price" -v h="$HOURS_PER_MONTH" 'BEGIN { printf "%.2f", p * h }')
    printf '%-16s %-14s %10s %12s\n' "$region" "$VM_SIZE" "$price" "$monthly"
  fi
done
echo "List prices, pay-as-you-go, Linux. ${HOURS_PER_MONTH} h = a full month. Excludes disk, IP and data transfer."