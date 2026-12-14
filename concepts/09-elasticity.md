# Elasticity

> The ability of a system to add and remove resources **automatically**, as demand rises and falls, so capacity always roughly matches the load.

## Why it matters

Demand is rarely flat: a shop is quiet at 3 a.m. and busy at lunchtime, a ticket site explodes the minute sales open. If capacity is fixed, you either pay for the peak all day (waste) or size for the average and fall over at the peak (outage). Elasticity removes that trade-off: capacity grows for the rush and shrinks afterwards, and with pay-as-you-go pricing the bill shrinks with it.

## How it works: the autoscale loop

![The autoscale loop](images/elasticity.svg)

| Step | What happens | Example |
|---|---|---|
| 1. Measure | Azure Monitor collects a metric across all instances | Average CPU = 82% |
| 2. Compare | Autoscale checks your rules over a time window | "CPU > 70% for 10 minutes → add 1" |
| 3. Act | An instance is added or removed, within the limits | 2 → 3 VMs |
| Cool down | It waits a few minutes before deciding again | Gives the new VM time to take load |

**The limits keep it safe:**

| Setting | Meaning | Why |
|---|---|---|
| **Minimum** | Never fewer than this | Keeps the app available (and [highly available](07-high-availability.md)) even when quiet |
| **Maximum** | Never more than this | Caps the bill if something goes wrong |
| **Default** | Used when metrics are missing | A safe fallback |

**Scale-in rule too.** A good setup always has a matching rule to **remove** instances, e.g. "CPU < 30% for 10 min → remove 1". Without one, capacity only ever grows, and so does the bill.

## Why it saves money

![Fixed capacity versus elastic capacity over a day](images/elasticity-capacity.svg)

A worked example, with B1s at ~$0.0132/h in Southeast Asia (from Step 5):

| Approach | VMs running | VM-hours per day | Cost per day |
|---|---|---|---|
| Fixed for the peak | 5 VMs × 24 h | 120 | ≈ $1.58 |
| Elastic | 2 VMs × 24 h + 3 extra VMs × 6 busy hours | 48 + 18 = 66 | ≈ $0.87 |

Same peak handled, about 45% cheaper. (Illustrative: real savings depend on how spiky the demand is.)

## Two kinds of automatic scaling

| Kind | Trigger | Example |
|---|---|---|
| **Metric-based** | React to the load as it happens | CPU, memory, queue length, HTTP requests |
| **Schedule-based** | Scale at known times | 5 instances on weekdays 09:00–18:00, 2 otherwise |

Serverless services (Azure Functions on the Consumption plan, Azure Container Apps) are elastic **by design**. They can even scale to zero, and you pay per execution.

## In Azure

| Service | How it's elastic |
|---|---|
| VM Scale Sets | Autoscale rules on instance count (min / max / default) |
| App Service | Autoscale on the App Service plan (Standard tier and up) |
| Azure Functions | Consumption plan scales automatically, including to zero |
| Azure SQL Database | Serverless tier: compute scales automatically and pauses when idle |
| Cosmos DB | Autoscale throughput (RU/s) between a floor and a maximum |

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Price per hour × hours | Step 5: `compare-vm-prices.sh` — the numbers behind the worked example |
| Pay only for what runs | [CapEx vs OpEx](05-capex-vs-opex.md) — elasticity is where OpEx pays off |
| Autoscale rules | Phase 3: VM Scale Set + Load Balancer + autoscale + health probes |
| Serverless | Phase 3: Azure Function |
| Metrics behind the rules | Phase 6: Azure Monitor |

## Common confusions

- **Elasticity ≠ scalability.** [Scalability](08-scalability.md) is the *ability* to grow, even by hand. Elasticity is growing **and shrinking automatically** with demand. Every elastic system is scalable; not every scalable system is elastic.
- **Elasticity is usually horizontal.** Autoscale adds and removes *instances* (scale out / in), because resizing a VM (scale up) needs a restart.
- **It isn't instant.** A new VM takes minutes to start, so the rules need a buffer (for example, scale at 70%, not 95%) and a schedule for known peaks.
- **The maximum is a safety net.** Without it, a bug or an attack that spikes CPU can scale you into a big bill.
- **It needs a stateless app**, same as scale out: any instance can be removed at any time.

## Related

[Scalability](08-scalability.md) · [CapEx vs OpEx](05-capex-vs-opex.md) · [High availability](07-high-availability.md) · [Evolution of compute](13-evolution-of-compute.md)