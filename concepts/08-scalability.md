# Scalability

> The ability of a system to handle more work — or less — by adding or removing resources: either by making a machine bigger (scaling up) or by adding more machines (scaling out).

## Why it matters

Demand changes: a shop gets busier before holidays, an app grows from 100 users to 100,000, a report runs once a month. A system that can't grow becomes slow or falls over; a system that can't shrink wastes money. In the cloud, more capacity is a setting, not a hardware purchase — so planning *how* a system will scale is part of designing it.

## Two directions

![Scale up versus scale out](images/scalability.svg)

| | **Vertical** — scale up / scale down | **Horizontal** — scale out / scale in |
|---|---|---|
| What changes | The **size** of one machine: more CPU, memory | The **number** of machines |
| Example | Resize a VM from B1s (1 vCPU, 1 GiB) to B2s (2 vCPU, 4 GiB) | Go from 2 to 4 identical VMs |
| Interruption | Usually a **restart** to resize | None — copies are added while others keep serving |
| Limit | The **largest size** available | Practically very high (up to quotas) |
| App changes needed | None — same app, bigger machine | The app must work as several copies, behind a **load balancer** |
| Also helps availability? | No — still one machine | Yes — more copies means no single point of failure (see [high availability](07-high-availability.md)) |

## How far each can go

![How far scaling up and scaling out can grow](images/scalability-limits.svg)

Scaling up is the quick fix: no code changes, but there's a ceiling and each step means a restart. Scaling out takes more design work, but it keeps growing and improves availability at the same time. Large cloud apps are usually built to scale **out**.

## In Azure

| Service | Scale up / down | Scale out / in |
|---|---|---|
| Virtual Machines | Change the VM size | Add VMs — usually with a VM Scale Set |
| VM Scale Sets | Change the size of all instances | Change the instance count, manually or by **autoscale** rules |
| App Service | Change the App Service plan tier (more CPU/memory per instance) | Increase the plan's instance count |
| Azure SQL Database | Choose more compute (vCores) | Read replicas, sharding |

When scaling happens **automatically** in response to load, that's [elasticity](09-elasticity.md).

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Sizes and their price | Step 5: `compare-vm-prices.sh Standard_B2s …` — a bigger size costs more per hour; scaling up has a price |
| Size availability | Step 4: `explore-regions.sh` — not every size can be used everywhere (B1s blocked in Southeast Asia for my subscription), which limits scaling up |
| Scale out | Phase 3: VM Scale Set + Load Balancer + health probes |
| Both on PaaS | Phase 3: App Service plan — scale up (tier) vs scale out (instances) |
| Quotas | Scaling out is capped by subscription quotas (`az vm list-usage`) |

## Common confusions

- **Scalability ≠ elasticity.** Scalability is the *ability* to grow or shrink (even by hand); elasticity is doing it *automatically* as demand changes.
- **Scale up ≠ scale out.** Up = bigger machine; out = more machines. "Down" and "in" are their reverses.
- **Scaling out needs the app's help.** If each copy keeps its own user sessions or files, users get lost when the load balancer sends them to another copy — the app must store that state somewhere shared (a database or cache).
- **More capacity costs more.** Scaling up or out raises the bill; scaling back down or in is what saves money.

## Related

[Elasticity](09-elasticity.md) · [High availability](07-high-availability.md) · [CapEx vs OpEx](05-capex-vs-opex.md) · [Evolution of compute](13-evolution-of-compute.md)