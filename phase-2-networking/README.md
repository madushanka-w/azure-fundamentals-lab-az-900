## Step 0 — Region move: Southeast Asia → East Asia

> Phase 2 onwards runs in `eastasia` (Hong Kong), because Southeast Asia blocks every small VM size for this subscription. The region you want isn't always a region you can use.

**What happened**

| Check (2026-12-15) | Result |
|---|---|
| `southeastasia`: `B1s`, `B1ls`, `B2s`, `B2ats_v2`, `B2pts_v2` | ❌ `Location:NotAvailableForSubscription` + `Zone:NotAvailableForSubscription` |
| BS series (`B1s`) quota increase | ❌ "End of Life — use a current-generation series" (quota was never the problem) |
| `Standard_B2ats_v2` in `eastasia` | ✅ zones 1, 2, 3, no restrictions |
| `Standard_B2ats_v2` in `australiaeast` | ✅ zones 1, 2, 3 (fallback) |
| `centralindia`, `japaneast` | ❌ zones blocked |
| `southindia`, `koreacentral` | ❌ location blocked |

**Decision**

| Item | Before (Phase 0–1) | From Phase 2 |
|---|---|---|
| Region | `southeastasia` (Singapore) | `eastasia` (Hong Kong, Southeast Asia's pair) |
| Lab VM size | `Standard_B1s` (end of life) | `Standard_B2ats_v2` (Basv2, 2 vCPU · 1 GiB, AMD x64) |
| Price (Linux, PAYG) | — | $0.0131/h ≈ **$9.56/month** (australiaeast $0.0211/h ≈ $15.40) |

Phase 1 docs keep `southeastasia` as the region that was explored there; only new resources move.

**CLI**

```bash
az config set defaults.location=eastasia     # default for every az command
```

In `scripts/lab-standards.sh`:

```bash
LAB_LOCATION="eastasia"
```

Also updated: root `README.md`, `docs/naming-and-tagging.md`, the region line in `phase-0-setup/README.md`.

**Verify**

```bash
az config get defaults.location -o tsv        # eastasia
grep LAB_LOCATION scripts/lab-standards.sh    # LAB_LOCATION="eastasia"
```

| Check | Result |
|---|---|
| CLI default = `eastasia` | ✅ |
| `LAB_LOCATION="eastasia"`, scripts create there | ✅ |

**Gotchas**

- **The Portal ignores `az config` defaults.** Pick East Asia on every Portal create form.
- `az vm list-skus` **hides** blocked sizes unless you add `--all`, so a blocked size looks like it doesn't exist.
- A size can be blocked at **location** level (no VMs at all) or only at **zone** level (VMs without a zone work). Read the `reasonCode`.
- Restrictions are **per subscription**: another account may see the same region open.

<br>
<br>

## Step 1 — Hub-spoke VNets + subnets

> Three VNets in `eastasia`: a **hub** for shared services and two **spokes** for workloads, with address ranges that never overlap so they can be peered in Step 2.

**Key ideas**

| Term | Meaning |
|---|---|
| VNet | Private network in **one region** and one subscription; spans all availability zones |
| Address space | The VNet's IP range in CIDR form; `/16` = 65,536 addresses |
| Subnet | A slice of the address space; NSGs and route tables attach here |
| Reserved IPs | 5 per subnet (`.0` network, `.1` gateway, `.2`/`.3` Azure DNS, last = broadcast) → `/24` = 251 usable, first VM gets `.4` |
| Hub-spoke | Shared services once in the hub; each spoke peers only to the hub (n−1 peerings instead of a full mesh's n(n−1)/2) |

**Address plan** (resource group `rg-network`)

| VNet | Address space | Subnet | Range | Used for |
|---|---|---|---|---|
| `vnet-hub` | `10.0.0.0/16` | `snet-shared` | `10.0.1.0/24` | shared/test VM, DNS |
| | | *(reserved)* `GatewaySubnet` | `10.0.255.0/27` | VPN Gateway: concept-only, not created |
| `vnet-spoke-app` | `10.1.0.0/16` | `snet-web` | `10.1.1.0/24` | web tier |
| | | `snet-app` | `10.1.2.0/24` | app tier |
| `vnet-spoke-data` | `10.2.0.0/16` | `snet-data` | `10.2.1.0/24` | data tier |
| | | `snet-pe` | `10.2.2.0/24` | private endpoints |

Rule of thumb: 2nd number = VNet (0 hub, 1 app, 2 data), 3rd number = subnet.

<br>
<br>

<p align="center"><img src="images/step-1-hub-spoke.svg" alt="Step 1 — hub-spoke VNets and subnets in East Asia" width="800"></p>

<br>
<br>

**Portal settings** (`vnet-hub`, built once to learn the form)

| Tab | Setting | Value | Why |
|---|---|---|---|
| Basics | Region | East Asia | The Portal ignores the CLI default |
| Security | Bastion / Firewall / DDoS | Off | Paid 24/7 services; concept-only in this lab |
| IP addresses | Address space | `10.0.0.0/16` | From the plan; `default` subnet deleted |
| IP addresses | Subnet | `snet-shared` `10.0.1.0/24` | NSG/route table/NAT: none (later steps) |
| IP addresses | Private subnet | On (default) | No implicit internet outbound for VMs |
| Tags | 5 lab tags | `managedBy=portal` | Resource column left on "All resources selected" |

**CLI**

```bash
bash phase-1-cloud-concepts/scripts/create-resource-groups.sh phase-2   # RGs first
bash phase-2-networking/scripts/create-vnets.sh                         # [CREATE] ×8, then table
bash phase-2-networking/scripts/create-vnets.sh                         # [SKIP] ×8 → idempotent
```

`create-vnets.sh` checks every VNet and subnet by name before creating it, tags the VNets with `lab_tags phase-2 cli`, and makes every subnet private (`--default-outbound-access false`).

**Verify**

```bash
az network vnet list -g rg-network \
  --query "[].{vnet:name, location:location, subnets:subnets[].{n:name, p:addressPrefix || addressPrefixes[0], defaultOutbound:defaultOutboundAccess}}" -o jsonc
bash phase-1-cloud-concepts/scripts/check-tags.sh
```

| Check | Result |
|---|---|
| 3 VNets, `eastasia`, ranges as planned | ✅ |
| All 5 subnets `defaultOutbound: false` | ✅ |
| Tags `phase-2` / `cli`, `check-tags.sh` → `[OK]` | ✅ |
| Subnet `10.0.5.0/24` in `vnet-spoke-app` (outside its space) | ❌ `NetcfgSubnetRangeOutsideVnet` (expected) |
| Subnet `10.1.1.128/25` (overlaps `snet-web`) | ❌ `NetcfgSubnetRangesOverlap` (expected) |

**Gotchas**

- **Plan addresses first.** VNets that will be peered must not overlap, and you can't fix an overlap without rebuilding.
- **Subnets can't have tags.** Only the VNet is tagged, which is why `check-tags.sh` never lists subnets.
- `defaultOutboundAccess: false` means the subnet **is** private (no default internet outbound), not the opposite.
- The Portal stores the subnet range in `addressPrefixes` (a list), so `--query addressPrefix` returns `null`. Use `addressPrefix || addressPrefixes[0]`.
- The VNet form's Tags tab defaults each tag to **"All resources selected"**, so Review + create lists the tag set several times. A resource can't have duplicate tag names; check with `az network vnet show … --query tags`.
- The **Portal ignores `az config` defaults**: pick East Asia on every create form.
- **Never "Create new" a resource group in the Portal.** It gets no tags, so `teardown.sh` (deletes only RGs tagged `project=az900-lab`) skips it. Create RGs with `create-resource-groups.sh phase-N`, and end every session with plain `check-tags.sh`, which checks resource groups **and** resources (`--resources` alone missed an untagged `rg-network`).
- **`NetworkWatcherRG` appears automatically** with the first VNet in a region (a free Network Watcher). Both scripts skip it; Step 4 uses Network Watcher to test NSG rules.


<br>
<br>

## Step 2 — VNet peering

> Each spoke is peered with the hub (both directions), so the hub reaches both spokes over the Microsoft backbone. The spokes can't reach each other, because peering is not transitive.

**Key ideas**

| Term | Meaning |
|---|---|
| VNet peering | Joins two VNets directly. Private IPs, no gateway, no public IP, same latency as inside one VNet |
| Two halves | A peering lives in one VNet and points at the other. One half = `Initiated`, both halves = `Connected`, other half deleted = `Disconnected` |
| Non-transitive | app ↔ hub and hub ↔ data do **not** give app ↔ data. That needs a hub router (Firewall/NVA + route tables + forwarded traffic), a direct peering, or Virtual WAN |
| No overlap | Peered address spaces must not overlap, not even partly |
| Regional / global | Same region / different regions. Both are charged per GB on both ends; the peering itself is free |

**Peerings** (resource group `rg-network`, all settings: VNet access ✅, forwarded traffic ☐, gateway transit ☐, use remote gateways ☐)

| Local VNet | Peering | Remote VNet | Learns | Built with |
|---|---|---|---|---|
| `vnet-hub` | `peer-hub-to-spoke-app` | `vnet-spoke-app` | `10.1.0.0/16` | Portal |
| `vnet-spoke-app` | `peer-spoke-app-to-hub` | `vnet-hub` | `10.0.0.0/16` | Portal |
| `vnet-hub` | `peer-hub-to-spoke-data` | `vnet-spoke-data` | `10.2.0.0/16` | CLI |
| `vnet-spoke-data` | `peer-spoke-data-to-hub` | `vnet-hub` | `10.0.0.0/16` | CLI |

<br>
<br>

<p align="center"><img src="images/step-2-vnet-peering.svg" alt="Step 2 — hub peered with both spokes; spokes not connected; overlapping VNet refused" width="800"></p>

<br>
<br>

**Portal** (`vnet-hub` → Peerings → + Add): one form creates **both** halves. Remote link name `peer-spoke-app-to-hub` and local link name `peer-hub-to-spoke-app`, which must match the script's names. Only "Allow … to access …" is ticked on each side. No Tags tab, because peerings can't be tagged.

**CLI**

```bash
bash phase-2-networking/scripts/create-vnets.sh       # VNets first
bash phase-2-networking/scripts/create-peerings.sh    # [SKIP] ×2 (Portal), [CREATE] ×2: Initiated → Connected
bash phase-2-networking/scripts/create-peerings.sh    # [SKIP] ×4 → idempotent
```

`create-peerings.sh` checks the RG and VNets first, then for each half: missing → create, exists → skip, `Disconnected` → delete and recreate. It ends with a per-VNet table of state, sync level and the address space each VNet learns.

**Verify**

```bash
for v in vnet-hub vnet-spoke-app vnet-spoke-data; do
  az network vnet peering list -g rg-network --vnet-name "$v" \
    --query "[].{peering:name, state:peeringState, sync:peeringSyncLevel, learns:join(', ', remoteVirtualNetworkAddressSpace.addressPrefixes)}" -o table
done
```

| Check | Result |
|---|---|
| 4 halves `Connected` / `FullyInSync` | ✅ |
| Hub learns `10.1.0.0/16` + `10.2.0.0/16`; each spoke learns only `10.0.0.0/16` | ✅ (non-transitive) |
| Peer `vnet-hub` with `vnet-overlap-test` `10.0.128.0/17` | ❌ `VnetAddressSpacesOverlap` (expected) |
| Delete `peer-spoke-data-to-hub` | hub half → `Disconnected`; script re-run → `[FIX]` + `[CREATE]` → `Connected` |

**Gotchas**

- **One CLI command = one half.** A single `az network vnet peering create` leaves the peering `Initiated` with no traffic. Only the Portal form makes both halves at once.
- **Portal names must match the script.** If the names differ, the script sees "missing" and tries to add a second peering between the same VNets, which Azure refuses.
- **`Disconnected` doesn't heal itself.** Delete that half and recreate it.
- **Non-transitive is per peering, not per region.** Being in the same region and RG doesn't make spoke-app reach spoke-data.
- **Peerings can't have tags** (child resources, like subnets), so `check-tags.sh` never lists them. Teardown removes them with `rg-network`.
- **Changing a peered VNet's address space** sets `peeringSyncLevel` to `LocalNotInSync` / `RemoteNotInSync` until you run Sync (`az network vnet peering sync`).
- The packet-level proof that spoke-app can't ping spoke-data comes in **Step 4**, when the test VMs exist.