---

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