# High availability

> Designing a service so it stays up and reachable as much of the time as possible — usually by running more than one copy and automatically routing users away from any copy that fails. It is measured as uptime, such as 99.99 %.

## Why it matters

Everything fails eventually: hardware breaks, software updates need restarts, a whole datacenter can lose power. If your app runs on **one** machine, any of those takes it offline — that machine is a **single point of failure**. High availability removes single points of failure so a failure becomes a non-event for users. For a shop, a bank or a hospital system, minutes of downtime mean lost money or worse.

## How it works

![High availability: one VM versus two VMs across zones behind a load balancer](images/high-availability.svg)

| Ingredient | What it does | Azure examples |
|---|---|---|
| **Redundancy** | Run two or more copies, so one can fail | Several VMs, scale sets, zone-redundant services |
| **Separation** | Put the copies where one problem can't hit them all | Availability sets (different racks), availability zones (different datacenters), regions |
| **Routing around failure** | Send users only to healthy copies | Load Balancer and Application Gateway with **health probes**; Traffic Manager across regions |
| **Monitoring** | Notice failures and react automatically | Health probes, Azure Monitor alerts (Phase 6) |

## How available? The nines

![Azure VM SLA by deployment and the downtime each allows](images/high-availability-nines.svg)

Availability is written as a percentage of uptime — the more nines, the less downtime is allowed. Each step up needs more redundancy, and usually costs more. The promise Microsoft makes for each option is its **SLA** (Phase 1, Step 6).

| Protects against | Deploy across |
|---|---|
| A single server or rack failing | An **availability set** (fault and update domains) |
| A whole datacenter failing | **Availability zones** in one region |
| A whole region failing | **Two regions**, e.g. a region pair — see [BCP / DR](12-bcp-dr.md) |

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Zones exist | Step 4: `explore-regions.sh` — Southeast Asia has zones 1, 2, 3; paired with East Asia |
| Measuring availability | Step 6: `sla-calc.sh` — `downtime 99.99` → 4.4 min/month; `parallel 99.9 99.9` → 99.9999 % (two copies) |
| Single point of failure | Phase 3: one B1s lab VM — fine for learning, not highly available |
| Building HA | Phase 3: availability set vs zones, VM Scale Set + Load Balancer + health probes |
| HA for websites | Phase 3: App Service with deployment slots; Phase 2: Application Gateway and Traffic Manager (briefly) |

## Common confusions

- **HA ≠ backup.** HA keeps the service running; a backup lets you restore data after it's lost or corrupted. A deleted table is deleted on every redundant copy at once.
- **HA ≠ fault tolerance.** HA aims for *very little* downtime (a failover may cause a short blip); [fault tolerance](10-fault-tolerance.md) aims for *no* interruption at all.
- **HA ≠ disaster recovery.** HA handles everyday failures automatically; [DR](12-bcp-dr.md) is the plan for big events like losing a whole region.
- **One VM in an availability set isn't highly available.** You need at least two copies — and something to route between them.
- **HA isn't free.** Two VMs cost twice as much as one; choose the level the business actually needs.

## Related

[Fault tolerance](10-fault-tolerance.md) · [Scalability](08-scalability.md) · [Durability](11-durability.md) · [BCP / DR](12-bcp-dr.md) · [TCO](06-tco.md)