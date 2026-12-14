# Cloud computing

> Renting computing services — servers, storage, networks, databases, software — over the internet from a provider, on demand, and paying only for what you use.

## Why it matters

Before the cloud, a company that needed a server had to buy one, wait for delivery, rack it, power it, cool it, patch it and replace it after a few years — and pay for all of it whether the server was busy or idle. Cloud computing turns that into a service: ask for a server, get it in minutes, delete it when done, pay for the minutes in between. The provider (Microsoft, for Azure) owns and runs the datacenters; you use what you need.

![Getting one server on-premises versus in the cloud](images/cloud-computing-before-after.svg)

## The five essential characteristics

The widely used NIST definition says a service is "cloud" when it has all five:

| Characteristic | Meaning | Everyday comparison |
|---|---|---|
| **On-demand self-service** | You create resources yourself, without asking a person | Withdrawing cash from an ATM instead of queuing at the counter |
| **Broad network access** | Reachable over the network from many kinds of devices | Streaming a film on a phone, laptop or TV |
| **Resource pooling** | The provider's hardware is shared by many customers, kept separate from each other | Flats in one building sharing the same foundations, plumbing and power |
| **Rapid elasticity** | Capacity grows and shrinks quickly, often automatically | Opening extra checkouts when the shop gets busy |
| **Measured service** | Usage is metered and billed | An electricity meter |

## What you get from it

| Benefit | Meaning |
|---|---|
| **Speed** | Resources in minutes instead of weeks |
| **Pay for use** | No large upfront purchase — see [CapEx vs OpEx](05-capex-vs-opex.md) |
| **Scale** | Grow and shrink with demand — see [scalability](08-scalability.md) and [elasticity](09-elasticity.md) |
| **Reliability** | Built-in redundancy across zones and regions — see [high availability](07-high-availability.md) |
| **Global reach** | Deploy close to users in dozens of regions |
| **Less to manage** | The provider runs the datacenter — see [shared responsibility](03-shared-responsibility.md) |

## Picture

![Cloud computing: you request resources over the internet from shared datacenters and pay for metered usage](images/cloud-computing.svg)

```mermaid
flowchart LR
  subgraph You["You"]
    P["Portal / CLI / IaC"]
  end
  subgraph Provider["Cloud provider (Azure)"]
    API["Azure Resource Manager"]
    DC["Datacenters in regions<br/>shared hardware"]
  end
  P -- "request over the internet<br/>(on-demand, self-service)" --> API --> DC
  DC -- "usage metered → monthly bill" --> P
```

## Where I've seen it in this lab

| Characteristic | In this lab |
|---|---|
| On-demand self-service | `create-resource-groups.sh` creates four resource groups in seconds — no ticket, no waiting |
| Broad network access | The same subscription works from the Portal in a browser, the CLI in Git Bash, and Cloud Shell |
| Resource pooling | `explore-regions.sh`: 65 regions of shared Microsoft hardware; my subscription only sees its share (and is even restricted from some sizes) |
| Rapid elasticity | Comes in Phase 3 with VM Scale Sets and autoscale |
| Measured service | `compare-vm-prices.sh`: B1s is billed per hour ($0.0132/h in Southeast Asia); the `$10` budget alert watches the meter; `teardown.sh` stops it |

## Common confusions

- **"The cloud" is not one place.** It is many datacenters in many regions; you choose where your resources run.
- **Cloud ≠ automatically cheaper.** It is cheaper when you only pay for what you use and delete what you don't — a VM left on all month costs 730 hours, not 20.
- **Cloud ≠ someone else does everything.** You still own your data, access and configuration — the split depends on the service model.
- **Not every hosted service is "cloud".** A rented server you must request by email and pay for yearly lacks self-service, elasticity and metering.

## Related

[Service models](02-service-models.md) · [Shared responsibility](03-shared-responsibility.md) · [Deployment models](04-deployment-models.md) · [CapEx vs OpEx](05-capex-vs-opex.md)