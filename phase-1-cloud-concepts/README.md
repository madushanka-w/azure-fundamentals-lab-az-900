## Step 1 — Naming + tagging standard

> Defined one naming pattern and five required tags for the whole lab, plus a shared script that applies them and a checker that audits them.

![Phase 1 overview](diagrams/phase-1.excalidraw.svg)

Full standard: [docs/naming-and-tagging.md](../docs/naming-and-tagging.md)

| Item | Value |
|---|---|
| Name pattern | `<type>-<workload>[-<nn>]`, lowercase, CAF abbreviations |
| Global names | + 4-hex `LAB_SUFFIX`; storage `stlab<suffix>` |
| Required tags | `project=az900-lab`, `phase=phase-N`, `env=lab`, `owner=madushanka`, `managedBy=portal\|cli\|bicep\|terraform` |
| Shared script | `scripts/lab-standards.sh` (`lab_tags`) |
| Checker | `phase-1-cloud-concepts/scripts/check-tags.sh` |

**Verify:** test resource groups created in Portal (`managedBy=portal`) and CLI (`managedBy=cli`); checker flagged an untagged group and a bare `phase=1`, then passed after `az tag update --operation Merge`; all test groups deleted.

**Gotchas:** tags aren't inherited; `--tags` on `update` replaces all tags; tag values are case-sensitive; cost data shows tags only after they're applied.


## Step 2 — Management group hierarchy

> Created `mg-lab` under the Tenant Root Group and moved the subscription into it, so Policy and RBAC assigned once at `mg-lab` (Phases 5–6) are inherited by everything below.

<p align="center">
  <img src="diagrams/management-group-hierarchy.jpg" alt="Management group hierarchy" width="380">
</p>

```mermaid
flowchart TD
  T["Tenant Root Group<br/>ID = tenant ID"] --> MG["mg-lab<br/>display name: Lab"]
  MG --> SUB["Azure subscription 1"]
  SUB --> RG["Resource groups"]
  RG --> R["Resources"]
  MG -. "Policy + RBAC inherited downward" .-> R
```

| Setting | Value | Why |
|---|---|---|
| Management group ID | `mg-lab` | Permanent, unique in the tenant; used by the CLI and in scope paths |
| Display name | `Lab` | Shown in the Portal; can be renamed |
| Parent | Tenant Root Group | One level below the root keeps the lab simple |
| Child | Azure subscription 1 | A subscription has exactly one parent |
| Lifetime | Permanent | Free, holds no resources; not part of session teardown |
| Script | `phase-1-cloud-concepts/scripts/create-management-group.sh` | Idempotent: creates if missing, moves the subscription, prints the result |

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/create-management-group.sh     # second run prints [skip]
az account management-group list -o table
az account management-group entities list -o table
```

Portal → Management groups shows Tenant Root Group → Lab → Azure subscription 1.

**Gotchas**
- The first management group in a tenant can take up to 15 minutes to appear while the hierarchy is set up.
- The ID can't be changed after creation; only the display name can.
- A management group must be empty (no subscriptions or child groups) before it can be deleted.
- The Tenant Root Group can't be moved or deleted.
- Up to 6 levels of management groups below the root.
- Inheritance only flows downward: an assignment on `mg-lab` reaches the subscription, its resource groups and resources.


## Step 3 — Resource groups + teardown

> Four tagged resource groups, one per layer, created by an idempotent script and removed by a shared teardown script that finds everything tagged `project=az900-lab`.

```mermaid
flowchart TD
  MG["mg-lab"] --> SUB["Azure subscription 1"]
  SUB --> N["rg-network<br/>Phase 2"]
  SUB --> C["rg-compute<br/>Phase 3"]
  SUB --> D["rg-data<br/>Phase 4"]
  SUB --> M["rg-mgmt<br/>Phases 5–6"]
```

| Setting | Value | Why |
|---|---|---|
| Groups | `rg-network`, `rg-compute`, `rg-data`, `rg-mgmt` | Grouped by layer and shared lifecycle; each later phase fills one |
| Region | `southeastasia` | Where the group's metadata is stored |
| Tags | `lab_tags <phase-N> cli` (5 required tags) | Tags are not inherited — groups and resources are each tagged |
| Create | `phase-1-cloud-concepts/scripts/create-resource-groups.sh [phase-N]` | Idempotent; skips existing groups instead of overwriting their tags |
| Teardown | `scripts/teardown.sh [--yes]` | Deletes every group tagged `project=az900-lab`; asks first; leaves `mg-lab` |
| Lifetime | Per session | Deleted at the end of every session; recreated in one command |

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/create-resource-groups.sh    # 4 × [create], then 4 × [skip] on re-run
bash phase-1-cloud-concepts/scripts/check-tags.sh                # [OK]
bash scripts/teardown.sh                                         # n = cancelled, y = deleted
bash scripts/teardown.sh                                         # [OK] Nothing to delete
```

**Gotchas**
- Deleting a resource group deletes everything inside it — no undo.
- `az group create` on an existing group replaces its tags; the script checks `az group exists` first.
- Tags are not inherited from the group to its resources.
- A group's region is only where its metadata lives; its resources can be in other regions.
- Teardown only finds groups tagged `project=az900-lab`; Azure-created groups like `NetworkWatcherRG` stay (free).


## Step 4 — Regions, region pairs, availability zones

> Mapped the lab region: Southeast Asia (Singapore), paired with East Asia (Hong Kong). The region offers `Standard_B1s` in zones 1–3, but this free-trial subscription is blocked from using it there.

```mermaid
flowchart TD
  G["Geography: Asia Pacific"] --> SEA["Southeast Asia<br/>Singapore"]
  G --> EA["East Asia<br/>Hong Kong"]
  SEA <-. "region pair" .-> EA
  SEA --> Z1["Zone 1"]
  SEA --> Z2["Zone 2"]
  SEA --> Z3["Zone 3"]
```

| Concept | Lab finding | Protects against |
|---|---|---|
| Region | `southeastasia` (Singapore) | — (choice drives latency, price, service availability, data residency) |
| Region count | _<your number>_ physical regions visible to this subscription | — |
| Availability zones | Southeast Asia offers `Standard_B1s` in zones 1, 2, 3 | Datacenter failure |
| Subscription access | `Standard_B1s` **blocked** here: `Location` + `Zone` → `NotAvailableForSubscription` (free-trial limit) | — |
| Region pair | `eastasia` (Hong Kong), same geography | Region-wide failure; updates roll out one region at a time |
| Script | `phase-1-cloud-concepts/scripts/explore-regions.sh [region]` | Read-only report, creates nothing |

| Service type | Meaning | Example |
|---|---|---|
| Zonal | Pinned to one zone | VM in zone 1 |
| Zone-redundant | Spread across zones by Azure | ZRS storage, Standard Load Balancer |
| Non-regional | Not tied to a region | Microsoft Entra ID, Azure DNS, Traffic Manager |

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/explore-regions.sh            # lab region, pair, zones
bash phase-1-cloud-concepts/scripts/explore-regions.sh eastasia   # the pair points back
```

Portal → Virtual machines → Create: Region list, and Availability options → Availability zone → zones 1, 2, 3 (closed without creating).

**Gotchas**
- Zones exist only in regions that support them; not every service or VM size is zonal everywhere.
- A VM size can be restricted for a subscription (`restrictions` in `az vm list-skus`) even when the region offers it.
- Some newer regions have no pair and rely on availability zones for resilience.
- Zone numbers are per subscription: "zone 1" in one subscription isn't necessarily the same building as "zone 1" in another.
- Prices differ between regions; check the pricing calculator per region (Step 5).
- `az vm list-skus` hides sizes your subscription can't use; add `--all` to see them with their `restrictions`. `az vm list-sizes` shows only the region catalogue, not what you're allowed to deploy.


## Step 5 — Pricing and TCO

> Estimated the lab's VM cost with the pricing calculator and the Retail Prices API, compared regions and commitment options, and listed what a TCO comparison includes.

| Item (B1s, Linux) | Southeast Asia | Central India | East Asia |
|---|---|---|---|
| Pay-as-you-go, 730 h | _$x.xx_ | _$x.xx_ | _$x.xx_ |
| Pay-as-you-go, 20 h (lab use) | _$x.xx_ | — | — |
| 1-year reserved (per month) | _$x.xx_ | — | — |

| Tool | Answers | Status |
|---|---|---|
| Pricing calculator | Monthly cost of planned Azure resources | Used |
| `compare-vm-prices.sh` | Same VM's list price across regions (Retail Prices API) | Built |
| TCO calculator | On-premises vs Azure over years | _<loaded / redirected — record what you saw>_ |
| Azure Migrate business case | Current Microsoft tool for TCO from a scanned estate | Concept only |
| Cost Management | Actual spend | Phase 6 |

**Price factors:** resource type and size · hours running · region · outbound data · OS licence · commitment (reserved / savings plan) · Spot.

**TCO categories:** hardware + refresh · electricity + cooling · datacenter space · network gear · licences · staff time — CapEx up front vs OpEx monthly.

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/compare-vm-prices.sh
bash phase-1-cloud-concepts/scripts/compare-vm-prices.sh Standard_B2s southeastasia centralindia
```

The Southeast Asia 730 h figure matches the calculator within rounding.

**Gotchas**
- Calculator and API figures are list prices: no tax, no discounts, no free-tier hours.
- A VM's price excludes its disk, public IP and outbound data — add them separately.
- Stopped (deallocated) VMs don't pay compute, but their disks still cost money.
- Price and availability are separate: a region can list a price for a size your subscription can't deploy.
- In bash double quotes, `$filter` is read as a variable — write `\$filter` for the API parameter.


## Step 6 — SLA and composite SLA

> An SLA is Microsoft's monthly uptime promise for one service, with conditions and a service-credit remedy; combining services in series lowers the overall SLA, adding redundancy in parallel raises it.

```mermaid
flowchart LR
  subgraph Series["Series — multiply (goes down)"]
    U1["User"] --> W["Web VM 99.9%"] --> D["Database 99.99%"]
  end
  subgraph Parallel["Parallel — 1 − product of failures (goes up)"]
    U2["User"] --> V1["VM zone 1 99.9%"]
    U2 --> V2["VM zone 2 99.9%"]
  end
```

| SLA | Downtime / month (730 h) |
|---|---|
| 99% | 7.3 h |
| 99.9% | 43.8 min |
| 99.95% | 21.9 min |
| 99.99% | 4.4 min |

| VM deployment | SLA |
|---|---|
| Single VM, Standard HDD | 95% |
| Single VM, Standard SSD | 99.5% |
| Single VM, Premium SSD / Ultra | 99.9% |
| 2+ VMs, availability set | 99.95% |
| 2+ VMs, 2+ availability zones | 99.99% |

| Composite | Formula | Example | Result |
|---|---|---|---|
| Series | SLA₁ × SLA₂ × … | 99.9% × 99.99% | 99.89% |
| Parallel | 1 − (1−SLA₁) × (1−SLA₂) | 99.9% ‖ 99.9% | 99.9999% (theoretical) |

Script: `phase-1-cloud-concepts/scripts/sla-calc.sh downtime|serial|parallel <sla%>...`

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/sla-calc.sh serial 99.95 99.9 99.9    # 99.7502% — matches Microsoft's 99.75% example
bash phase-1-cloud-concepts/scripts/sla-calc.sh parallel 99.9 99.9        # 99.9999%
```

**Gotchas**
- The SLA covers the Azure service, not your application, code or configuration.
- Conditions matter: one VM in an availability set doesn't get 99.95%; disk type decides a single VM's SLA.
- The remedy is a service credit you claim, not compensation for business losses.
- Preview services and some free tiers have no SLA.
- The parallel formula assumes independent failures; Microsoft's published SLA (e.g. 99.99% for zones) is the actual promise.



## Step 6 — SLA and composite SLA

> An SLA is Microsoft's monthly uptime promise for one service, with conditions and a service-credit remedy; combining services in series lowers the overall SLA, adding redundancy in parallel raises it.

```mermaid
flowchart LR
  subgraph Series["Series — multiply (goes down)"]
    U1["User"] --> W["Web VM 99.9%"] --> D["Database 99.99%"]
  end
  subgraph Parallel["Parallel — 1 − product of failures (goes up)"]
    U2["User"] --> V1["VM zone 1 99.9%"]
    U2 --> V2["VM zone 2 99.9%"]
  end
```

| SLA | Downtime / month (730 h) |
|---|---|
| 99% | 7.3 h |
| 99.9% | 43.8 min |
| 99.95% | 21.9 min |
| 99.99% | 4.4 min |

| VM deployment | SLA |
|---|---|
| Single VM, Standard HDD | 95% |
| Single VM, Standard SSD | 99.5% |
| Single VM, Premium SSD / Ultra | 99.9% |
| 2+ VMs, availability set | 99.95% |
| 2+ VMs, 2+ availability zones | 99.99% |

| Composite | Formula | Example | Result |
|---|---|---|---|
| Series | SLA₁ × SLA₂ × … | 99.9% × 99.99% | 99.89% |
| Parallel | 1 − (1−SLA₁) × (1−SLA₂) | 99.9% ‖ 99.9% | 99.9999% (theoretical) |

Script: `phase-1-cloud-concepts/scripts/sla-calc.sh downtime|serial|parallel <sla%>...`

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/sla-calc.sh serial 99.95 99.9 99.9    # 99.7502% — matches Microsoft's 99.75% example
bash phase-1-cloud-concepts/scripts/sla-calc.sh parallel 99.9 99.9        # 99.9999%
```

**Gotchas**
- The SLA covers the Azure service, not your application, code or configuration.
- Conditions matter: one VM in an availability set doesn't get 99.95%; disk type decides a single VM's SLA.
- The remedy is a service credit you claim, not compensation for business losses.
- Preview services and some free tiers have no SLA.
- The parallel formula assumes independent failures; Microsoft's published SLA (e.g. 99.99% for zones) is the actual promise.



## Step 7 — Azure Marketplace and Azure Hybrid Benefit

> Explored how Marketplace VM images are addressed (publisher → offer → SKU → version) and priced, and calculated what Azure Hybrid Benefit removes from a Windows VM's price.

```mermaid
flowchart LR
  P["Publisher<br/>Canonical"] --> O["Offer<br/>ubuntu-24_04-lts"] --> S["SKU<br/>server"] --> V["Version<br/>latest"]
```

| Marketplace pricing model | Meaning |
|---|---|
| Free | Pay only for the Azure resources it runs on |
| BYOL | Bring your own licence; pay for infrastructure |
| Pay-as-you-go | Software charge added to the Azure bill per hour |
| Subscription | Monthly/annual (typical for SaaS) |
| Free trial | Try before being charged |

| Hybrid Benefit (`Standard_D2s_v5`, Southeast Asia, 730 h) | USD/month |
|---|---|
| Windows, licence included | $154.76 |
| Compute only (Linux price ≈ Windows with AHB) | $87.60 |
| Licence part removed by AHB | $67.16 (43 %) |

Script: `phase-1-cloud-concepts/scripts/explore-images-and-licensing.sh [region] [vm-size]`

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/explore-images-and-licensing.sh
```

Image URN `Canonical:ubuntu-24_04-lts:server:latest` resolves to a version; AHB figures match the pricing calculator's "License included" vs "Azure Hybrid Benefit" within rounding.

**Gotchas**
- Marketplace items are billed on the Azure invoice; some third-party images require accepting publisher terms first.
- Hybrid Benefit needs eligible licences (Windows Server with Software Assurance or a Windows Server subscription; also SQL Server, RHEL, SUSE) — never enable it without one.
- AHB removes the licence part only; compute, disks, IPs and data transfer are still charged.
- `az vm image list` shows an offline list of popular aliases; add `--all` for the live Marketplace (slow).
- An offer holds many SKUs: `-arm64` = ARM CPUs, `-gen1` = older BIOS-boot VMs, `ubuntu-pro` = paid extended support, `cvm` = confidential VMs.
- `plan: null` on an image means no extra publisher terms or software charge.