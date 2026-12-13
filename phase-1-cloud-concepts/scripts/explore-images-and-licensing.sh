#!/usr/bin/env bash
# explore-images-and-licensing.sh — read-only: Marketplace VM images (publisher → offer → SKU → version)
# and what Azure Hybrid Benefit would save on a Windows VM (Retail Prices API). Creates nothing, costs nothing.
# Usage: bash phase-1-cloud-concepts/scripts/explore-images-and-licensing.sh [region] [vm-size]
#   default: LAB_LOCATION, Standard_D2s_v5
set -euo pipefail
source "$(git rev-parse --show-toplevel)/scripts/lab-standards.sh"

REGION="${1:-$LAB_LOCATION}"
VM_SIZE="${2:-Standard_D2s_v5}"
PUBLISHER="Canonical"
OFFER="ubuntu-24_04-lts"
SKU="server"
API="https://prices.azure.com/api/retail/prices"
HOURS_PER_MONTH=730

# 1a. Popular images: short aliases you can pass to az vm create --image
echo "== Popular image aliases =="
az vm image list --query "[].{alias:urnAlias, publisher:publisher, offer:offer, sku:sku}" -o table

# 1b. Walk the Marketplace hierarchy for Ubuntu 24.04
echo
echo "== ${PUBLISHER} offers for Ubuntu 24.04 in ${REGION} =="
az vm image list-offers --location "$REGION" --publisher "$PUBLISHER" \
  --query "[?contains(name, 'ubuntu-24_04')].name" -o tsv | tr -d '\r'

echo
echo "== SKUs in ${PUBLISHER}:${OFFER} =="
az vm image list-skus --location "$REGION" --publisher "$PUBLISHER" --offer "$OFFER" \
  --query "[].name" -o tsv | tr -d '\r'

echo
echo "== Latest image ${PUBLISHER}:${OFFER}:${SKU}:latest =="
az vm image show --location "$REGION" --urn "${PUBLISHER}:${OFFER}:${SKU}:latest" \
  --query "{version:name, os:osDiskImage.operatingSystem, plan:plan}" -o table

# 2. Azure Hybrid Benefit: Windows (licence included) vs Linux (compute only) list price
echo
echo "== Azure Hybrid Benefit estimate: ${VM_SIZE} in ${REGION} (pay-as-you-go list prices) =="
filter="serviceName eq 'Virtual Machines' and armRegionName eq '${REGION}' and armSkuName eq '${VM_SIZE}' and priceType eq 'Consumption'"
url="${API}?\$filter=${filter// /%20}"
standard="!contains(skuName, 'Spot') && !contains(skuName, 'Low Priority')"

linux=$(az rest --method get --skip-authorization-header --url "$url" \
  --query "Items[?!contains(productName, 'Windows') && ${standard}] | [0].retailPrice" -o tsv | tr -d '\r')
windows=$(az rest --method get --skip-authorization-header --url "$url" \
  --query "Items[?contains(productName, 'Windows') && ${standard}] | [0].retailPrice" -o tsv | tr -d '\r')

if [[ -z "$linux" || -z "$windows" ]]; then
  echo "No Linux/Windows price pair found for ${VM_SIZE} in ${REGION}"
else
  awk -v l="$linux" -v w="$windows" -v h="$HOURS_PER_MONTH" 'BEGIN {
    printf "Compute only (Linux / with AHB): %.4f USD/h  = %7.2f USD/month\n", l, l * h
    printf "Windows, licence included:       %.4f USD/h  = %7.2f USD/month\n", w, w * h
    printf "Licence part (what AHB removes): %.4f USD/h  = %7.2f USD/month  (%.0f%% of the Windows price)\n", w - l, (w - l) * h, (w - l) / w * 100
  }'
fi