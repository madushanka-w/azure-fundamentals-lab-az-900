# TCO — total cost of ownership

> The full cost of owning and running a system over its whole life — not just its purchase price, but power, space, licences, people, repairs, replacements and downtime. Comparing TCO, not price tags, is how you decide whether the cloud is cheaper.

## Why it matters

Ask "is Azure cheaper than our own server?" and most people compare a VM's monthly bill with a server's price. That comparison is misleading: the server also needs electricity, cooling, a rack, a network, licences, staff to patch it, repairs, and a replacement in a few years. Most of the cost of owning IT is hidden below the surface. TCO puts all of it on the table so on-premises and cloud can be compared fairly.

## What goes into TCO

![The TCO iceberg](images/tco-iceberg.svg)

| Cost | On-premises | In Azure |
|---|---|---|
| Hardware purchase | Servers, storage, network gear — bought up front | Included in the hourly price |
| Electricity and cooling | Paid by you, 24/7 | Included |
| Datacenter space | Rent or own the room and racks | Included |
| Hardware refresh | Replace every ~3–5 years | Not your problem — Microsoft refreshes |
| Maintenance and repairs | Spare parts, support contracts | Included |
| Software licences | Bought or subscribed | Included in the price, or bring your own with [Azure Hybrid Benefit](../phase-1-cloud-concepts/README.md) |
| Staff time | Hardware, patching, failures, upgrades | Less hardware work; still configuration, security and cost management — see [shared responsibility](03-shared-responsibility.md) |
| Data transfer | Your internet line | Outbound data is charged |
| Downtime | Lost sales and productivity when something breaks | Reduced by SLAs, zones and redundancy — see [high availability](07-high-availability.md) |

TCO is usually calculated over **3–5 years**, the life of a server.

## A comparison, same workload

![A TCO comparison between on-premises and Azure](images/tco-compare.svg)

The shape is what matters: on-premises carries many separate cost lines, most of them fixed; in Azure, hardware, power, cooling, space and repairs disappear into one consumption-based bill — see [CapEx vs OpEx](05-capex-vs-opex.md).

## How the cloud lowers TCO

| Lever | Effect |
|---|---|
| No hardware to buy or refresh | Removes the biggest up-front cost |
| Pay for use | Stop or delete what you don't need — no idle capacity |
| Right-sizing | Pick the smallest size that does the job; change it later |
| Azure Hybrid Benefit | Reuse existing Windows Server / SQL Server licences |
| Reservations and savings plans | Lower rates for steady, predictable workloads |
| Autoscale | Add capacity only during busy periods — see [elasticity](09-elasticity.md) |

## Tools

| Tool | Status (Dec 2026) |
|---|---|
| Azure TCO calculator | Retired — its link now redirects to the Azure home page |
| Azure Migrate business case | Current Microsoft tool: scans an on-premises estate and compares on-premises and Azure TCO |
| Azure pricing calculator | Estimates the Azure side of the comparison |

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Azure side of TCO | Step 5: `compare-vm-prices.sh` — B1s Linux $9.64/month in Southeast Asia, $8.18 in Central India |
| Licences inside the price | Step 7: `explore-images-and-licensing.sh` — the Windows licence is 43 % of a D2s_v5's price ($67.16 of $154.76/month); Hybrid Benefit removes it |
| Pay for use | 20 lab hours ≈ $0.26 instead of a full month; `teardown.sh` after every session |
| Tool retired | Step 5: the TCO calculator link redirected to the Azure home page |

## Common confusions

- **TCO ≠ price.** A cheap server with expensive power, staff and downtime can cost more than a higher cloud bill.
- **The cloud isn't always cheaper.** Steady 24/7 workloads on hardware that's already paid for can cost less on-premises; TCO is how you find out — case by case.
- **Staff costs don't disappear.** They shift from racking and repairing hardware to configuring, securing and watching costs in the cloud.
- **Leaving resources running ruins cloud TCO.** The savings only happen if unused resources are stopped or deleted.

## Related

[CapEx vs OpEx](05-capex-vs-opex.md) · [Cloud computing](01-cloud-computing.md) · [Shared responsibility](03-shared-responsibility.md) · [Elasticity](09-elasticity.md)