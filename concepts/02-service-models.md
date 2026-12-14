# IaaS / PaaS / SaaS — cloud service models

> Three ways to rent from the cloud, differing in how much the provider runs for you: IaaS rents the infrastructure, PaaS rents a ready platform to run your code, SaaS rents finished software.

## Why it matters

"Using the cloud" can mean renting an empty virtual server, or a place to upload your app, or a finished product like email. The service model decides **what you still have to manage** — patching, scaling, backups — and therefore how much control you keep and how much work you give away. Choosing the model is usually the first architecture decision for any workload.

## The three models

| Model | You rent | You still manage | Azure examples |
|---|---|---|---|
| **IaaS** — Infrastructure as a Service | Virtual hardware: compute, storage, network | The operating system and everything above it: OS patches, runtime, app, data, access | Virtual Machines, Virtual Networks, Managed Disks, Load Balancer |
| **PaaS** — Platform as a Service | A managed platform that runs your code or data | Your application code, your data, who can access it | App Service, Azure SQL Database, Azure Functions, Cosmos DB |
| **SaaS** — Software as a Service | A finished application, used through a browser or app | Your data in it, your users and their settings | Microsoft 365 (Outlook, Teams), Dynamics 365 |

## Who manages which layer

![Who manages what: on-premises, IaaS, PaaS and SaaS](images/service-models.svg)

| Layer | On-premises | IaaS | PaaS | SaaS |
|---|---|---|---|---|
| Data and access | You | You | You | You |
| Application | You | You | You | Provider |
| Runtime and middleware | You | You | Provider | Provider |
| Operating system | You | You | Provider | Provider |
| Virtualisation | You | Provider | Provider | Provider |
| Servers, storage, networking | You | Provider | Provider | Provider |
| Physical datacenter | You | Provider | Provider | Provider |

Read it left to right: each step hands one more layer to the provider. Whatever the model, **your data and who can access it stay yours** — see [shared responsibility](03-shared-responsibility.md).

## Picture

![Service models from more control to less to manage, with the share of layers you manage](images/service-models-spectrum.svg)

**The trade-off:** moving right means less work and faster delivery, but fewer settings you can change. Moving left means full control, but you patch, scale and secure more yourself.

### The pizza comparison

| Model | Pizza version |
|---|---|
| On-premises | Make it at home: buy the oven, the ingredients, cook, clean up |
| IaaS | Rent a kitchen with an oven: bring ingredients, cook, clean up |
| PaaS | Order a take-and-bake pizza: it's prepared for you, you just bake and serve |
| SaaS | Eat at a restaurant: you only choose from the menu |

## Where I've seen it in this lab

| Model | In this lab |
|---|---|
| IaaS | Phase 3: a Linux VM (B1s) — I pick the size and image (`Canonical:ubuntu-24_04-lts:server`) and I must patch Ubuntu myself. Phase 2: VNets, subnets, NSGs |
| PaaS | Phase 3: App Service web app — I upload code, Azure runs and patches the servers. Phase 4: Azure SQL and Cosmos DB — databases without managing a database server |
| SaaS | Microsoft 365 apps such as Outlook and Teams; the Azure Portal itself is used like SaaS |
| Pricing link | Step 7: on IaaS the Windows licence is part of the VM price (43 % for D2s_v5) — something PaaS and SaaS customers never see as a separate line |

## Common confusions

- **"Serverless" still has servers.** Azure Functions (often grouped with PaaS) means *you* never see or manage them, and you pay per execution.
- **PaaS isn't "no security work".** The provider patches the platform; you still protect your code, data, keys and access.
- **A service can be IaaS or PaaS depending on how you use it.** SQL Server on a VM is IaaS; Azure SQL Database is PaaS — same database engine, different model.
- **Not always "PaaS is better".** IaaS fits apps that need a specific OS setting, custom software, or a lift-and-shift move from on-premises without code changes.

![SQL Server on a VM (IaaS) versus Azure SQL Database (PaaS): who manages each layer](images/service-models-sql-example.svg)

## Related

[Cloud computing](01-cloud-computing.md) · [Shared responsibility](03-shared-responsibility.md) · [Evolution of compute](13-evolution-of-compute.md) · [CapEx vs OpEx](05-capex-vs-opex.md)