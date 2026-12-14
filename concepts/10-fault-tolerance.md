# Fault tolerance

> The ability of a system to keep working when one of its parts fails — because there is a spare copy ready, and something automatically switches to it.

## Why it matters

Hardware fails all the time: disks die, servers reboot, power and network links drop. At cloud scale, *something* is always broken somewhere. Fault tolerance means designing so that a broken part is a non-event for users, instead of an outage that waits for someone to fix it.

## The two ingredients

![One copy versus redundant copies behind a load balancer](images/fault-tolerance.svg)

| Ingredient | What it means | Example |
|---|---|---|
| **Redundancy** | More than one copy of each important part — no single point of failure | 3 VMs instead of 1; storage keeps 3 copies of your data |
| **Automatic failover** | Something detects the failure and routes around it without a human | Load balancer **health probe** stops sending traffic to the failed VM |

Redundancy without failover isn't enough: a spare VM that nobody switches to doesn't help.

## How big a failure can you survive?

![Failure scope and the Azure feature that survives it](images/fault-tolerance-levels.svg)

| What fails | Put copies in… | Azure feature | VM SLA (2+ VMs) |
|---|---|---|---|
| A server or rack | Different racks | **Availability set** — VMs spread over *fault domains* (separate power and network) and *update domains* (not rebooted together for maintenance) | 99.95% |
| A whole datacenter | Different datacenters in the region | **Availability zones** | 99.99% |
| A whole region | Two regions | **Region pairs** / multi-region design (e.g. Southeast Asia + East Asia) | You design it |

Each step up survives a bigger failure, and costs more: more copies, cross-zone/region traffic, and more complexity.

## Built in vs your job

| Built into the service | You have to design it |
|---|---|
| Storage keeps 3+ copies of data (LRS and up) | Running 2+ VMs instead of 1 |
| PaaS services (App Service, Azure SQL) replace failed hardware for you | Putting VMs in an availability set or across zones |
| Zone-redundant options on many services | A load balancer with health probes |
| | A second region for regional disasters |

This follows [shared responsibility](03-shared-responsibility.md): the more you use PaaS/SaaS, the more fault tolerance comes built in.

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Zones and region pairs | Step 4: `explore-regions.sh` — Southeast Asia has 3 zones and pairs with East Asia |
| Composite SLA in parallel | Step 6: `sla-calc.sh parallel 99.9 99.9` → 99.9999% — two copies tolerate one failing |
| Availability set vs zones | Phase 3: fault domains / update domains vs zones |
| Load balancer + health probe | Phase 3: VM Scale Set + Load Balancer |
| Data copies | Phase 4: storage redundancy (LRS / ZRS / GRS / GZRS) |

## Common confusions

- **Fault tolerance vs high availability.** [High availability](07-high-availability.md) is the *goal* (a target uptime, like 99.99%). Fault tolerance is one of the main *ways* to reach it: surviving failures with redundancy.
- **Fault tolerance vs disaster recovery.** Fault tolerance handles everyday failures *automatically*, with no downtime. [Disaster recovery](12-bcp-dr.md) is the plan for big events (a region lost, data deleted), usually with *some* downtime and data loss.
- **Redundancy doesn't protect against mistakes.** If you delete a table, all 3 copies delete it. That's what backups and [durability](11-durability.md) are for.
- **Copies in the same place fail together.** Two VMs on the same rack both go down with it — that's why fault domains and zones exist.

## Related

[High availability](07-high-availability.md) · [Durability](11-durability.md) · [BCP & DR](12-bcp-dr.md) · [Scalability](08-scalability.md)