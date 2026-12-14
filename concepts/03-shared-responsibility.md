# Shared responsibility

> In the cloud, security and operations are split between you and the provider: Microsoft always secures the physical datacenter, you always own your data, devices and accounts, and everything in between depends on the service model.

## Why it matters

A common mistake is to think "it's in the cloud, so Microsoft keeps it safe". Microsoft keeps **its** part safe — buildings, hardware, the platform. If you leave a password weak, a port open or a storage container public, that is **your** part, and no SLA or provider will fix it for you. Knowing the split tells you exactly what you must still do after moving to the cloud.

## The model

![Shared responsibility: who secures what across on-premises, IaaS, PaaS and SaaS](images/shared-responsibility.svg)

| Band | Areas | Rule |
|---|---|---|
| **Always yours** | Information and data · devices (phones, PCs) · accounts and identities | No service model ever moves these to Microsoft |
| **Depends on the model** | Identity and directory infrastructure · applications · network controls · operating system | The further you move from IaaS towards SaaS, the more Microsoft takes over (some areas are shared) |
| **Microsoft's in the cloud** | Physical hosts · physical network · physical datacenter | As soon as you use any Azure service, these are Microsoft's job |

This is the [service models](02-service-models.md) "who manages which layer" picture, seen from a **security** angle.

### Reading the middle band

| Area | IaaS (e.g. a VM) | PaaS (e.g. App Service) | SaaS (e.g. Microsoft 365) |
|---|---|---|---|
| Operating system | **You** patch it | Microsoft | Microsoft |
| Network controls | **You** set NSGs and firewall rules | Shared | Microsoft |
| Applications | **You** | Shared — your code, their platform | Microsoft |
| Identity and directory infrastructure | **You** | Shared | Shared |

## Who has to fix it?

![Six situations and who is responsible for each](images/shared-responsibility-who-fixes.svg)

The pattern: anything about **your data, your accounts, your settings** is yours in every model. Microsoft fixes what you cannot even touch — the hardware and, in PaaS/SaaS, the platform software.

## Where I've seen it in this lab

| Responsibility | Who | In this lab |
|---|---|---|
| Accounts and identities | Me | MFA is required on my Azure sign-in (`az login --tenant …`); I'm Owner at subscription and `mg-lab` scope — a powerful account I must protect |
| Information and data | Me | Tags, naming and teardown are my job — `check-tags.sh` and `teardown.sh` exist because nobody else will clean up |
| Operating system (IaaS) | Me | Phase 3: Ubuntu on the B1s VM is mine to update |
| Network controls (IaaS) | Me | Phase 2: NSG rules decide what can reach my VMs |
| Platform (PaaS) | Microsoft | Phase 3–4: App Service and Azure SQL are patched by Microsoft |
| Physical datacenter | Microsoft | Step 4: the Southeast Asia datacenters, zones and region pair are Microsoft's to run |

## Common confusions

- **"Moving to the cloud makes security Microsoft's problem."** Only the physical and platform parts move. Data, accounts and access stay with you in every model.
- **"SaaS means I have nothing to secure."** You still own the data in it, who can sign in, and their devices.
- **"Shared" doesn't mean "half each".** It means both sides have duties in that area — e.g. in PaaS, Microsoft secures the platform's network, you choose who may reach your app.
- **Compliance is shared too.** Azure can be certified for a standard, but your configuration must also meet it.

## Related

[Service models](02-service-models.md) · [Cloud computing](01-cloud-computing.md) · [Deployment models](04-deployment-models.md)

Source: [Microsoft — Shared responsibility in the cloud](https://learn.microsoft.com/azure/security/fundamentals/shared-responsibility)