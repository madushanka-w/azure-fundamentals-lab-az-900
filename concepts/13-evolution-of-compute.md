# Evolution of compute

> How the way we run code has changed: from **physical servers**, to **virtual machines**, to **containers**, to **serverless** — each step hiding more of the machine, starting faster, and billing in smaller units.

## Why it matters

Every Azure compute service sits somewhere on this path. Knowing *why* each step happened tells you which one to pick: a VM when you need full control of the OS, a container when you want to ship the same app everywhere, a function when you just want code to run on an event and cost nothing when idle.

## The four steps

![Four compute stacks: physical server, VMs, containers, serverless](images/evolution-of-compute.svg)

| Step | The idea | Problem it solved | New trade-off |
|---|---|---|---|
| **Physical server** | One app on one machine you own | — | Weeks to buy, mostly idle, you fix everything ([CapEx](05-capex-vs-opex.md)) |
| **Virtual machines** | A **hypervisor** splits one host into many VMs, each with its own OS | Wasted, idle hardware; slow to get a server | Every VM carries a full OS to patch; boots in minutes |
| **Containers** | Apps share the host's OS kernel; each container carries only the app + its libraries | Heavy VMs; "works on my machine" | Need orchestration (AKS) at scale; less isolation than a VM |
| **Serverless** | You upload a function; the platform runs it on an event and scales it, even to zero | Paying for servers that wait | Cold starts, time limits, less control; best for short, event-driven work |

## Faster to get, finer to pay for

![Comparison: time to get one, billing, density, Azure service](images/evolution-of-compute-compare.svg)

A simple example: a script that resizes an uploaded photo, run 1,000 times a day, 1 second each.

| Run it on… | What you pay for |
|---|---|
| A physical server | The whole server, bought up front, mostly idle |
| A B1s VM 24/7 | ~$9.64/month (Step 5 price), busy ~1% of the time |
| Azure Functions (Consumption) | ~1,000 s of execution a day — typically inside the monthly free grant |

## In Azure

| Step | Azure services | Service model |
|---|---|---|
| VMs | Virtual Machines, VM Scale Sets, Azure Virtual Desktop | [IaaS](02-service-models.md) |
| Containers | Azure Container Instances (ACI), Azure Container Apps, AKS, App Service custom containers | IaaS / PaaS |
| Serverless | Azure Functions, Logic Apps | PaaS (serverless) |

The same direction as [shared responsibility](03-shared-responsibility.md): further right = Azure manages more layers, you manage fewer.

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| VM sizes and images | Steps 4–7: `explore-regions.sh`, `compare-vm-prices.sh`, `explore-images-and-licensing.sh` (Ubuntu image URN) |
| Per-hour VM billing | Step 5: B1s ≈ $0.0132/h in Southeast Asia |
| VMs | Phase 3: Linux VM (B1s), VM Scale Set |
| Containers | Phase 3: ACI (restart policy, env vars, Azure Files mount), App Service custom container |
| Serverless | Phase 3: Azure Function |

## Common confusions

- **Container ≠ small VM.** A VM has its own full OS; containers share the host's OS kernel. That's why containers start in seconds and pack more densely.
- **Serverless still has servers.** You just never see, size or patch them — and you pay per execution, not per hour.
- **Newer isn't always better.** Old apps that need a specific OS, long-running jobs, or full control still belong on VMs. Pick the step that fits the workload.
- **Containers aren't only Kubernetes.** AKS is for many containers at scale; ACI runs a single container with no cluster at all.

## Related

[Service models](02-service-models.md) · [Shared responsibility](03-shared-responsibility.md) · [Scalability](08-scalability.md) · [Elasticity](09-elasticity.md) · [CapEx vs OpEx](05-capex-vs-opex.md)