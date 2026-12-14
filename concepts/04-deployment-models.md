# Deployment models — public, private, hybrid, multi-cloud

> Where your cloud runs and who shares it: on a provider's shared infrastructure (public), on infrastructure used by one organisation (private), on both connected together (hybrid), or across several providers (multi-cloud).

## Why it matters

[Service models](02-service-models.md) answer "how much does the provider run for me?". Deployment models answer a different question: "**whose** datacenter is it, and is it shared?". The answer is driven by cost, control, regulation and what a company already owns — a bank with strict data rules and a big existing datacenter makes a different choice from a start-up with nothing.

## The four models

![The four cloud deployment models](images/deployment-models.svg)

| Model | Runs on | Strengths | Trade-offs |
|---|---|---|---|
| **Public** | The provider's datacenters, shared by many customers (each isolated) | No hardware to buy; pay for use; scale fast; global regions | Less control over the physical environment; you follow the provider's options |
| **Private** | Infrastructure used by one organisation only — usually its own datacenter | Full control; can meet strict rules that require dedicated hardware | You buy, run, secure and refresh everything — the costs of [CapEx](05-capex-vs-opex.md) |
| **Hybrid** | Private and public, **connected** and used together | Keep sensitive or legacy systems where they are, use the cloud for the rest; move gradually | More complex: two environments to connect, secure and manage |
| **Multi-cloud** | Two or more **public** cloud providers | Use each provider's best services; avoid depending on one vendor | Different tools, skills and bills for each provider |

## Hybrid in practice

![Hybrid cloud: on-premises connected to Azure and managed with Azure Arc](images/deployment-models-hybrid.svg)

| Azure tool | What it does |
|---|---|
| **VPN Gateway** | An encrypted tunnel between your network and an Azure virtual network, over the public internet |
| **ExpressRoute** | A private, dedicated connection to Azure that doesn't travel over the public internet — more consistent speed and latency |
| **Azure Arc** | Manage, secure and govern servers and Kubernetes clusters **outside** Azure (on-premises or in other clouds) from the Azure Portal, with the same tags, policies and RBAC |
| **Azure VMware Solution** | Run existing VMware workloads in Azure without rebuilding them — a common first step out of an on-premises datacenter |

## Where I've seen it in this lab

| Model | In this lab |
|---|---|
| Public | Everything I build: my resources run on Microsoft's shared datacenters in Southeast Asia, isolated from other customers |
| Private | My own laptop is the only "private" infrastructure here — I run the CLI and scripts on it, but host nothing on it |
| Hybrid | Phase 2: VPN Gateway and ExpressRoute — **concept-only**, because they charge by the hour or month even when idle |
| Multi-cloud | Phase 7: Terraform — one tool that can deploy to Azure and other providers |
| Governance across all of them | Phase 6: Azure Policy and tags — the same rules Arc can extend to servers outside Azure |

## Common confusions

- **Deployment model ≠ service model.** "Public PaaS" and "private IaaS" are both valid: one answers *whose datacenter*, the other *how much is managed for me*.
- **Hybrid ≠ multi-cloud.** Hybrid mixes **private and public**; multi-cloud uses **several public** providers. A company can be both.
- **Public cloud doesn't mean your data is public.** "Public" means the infrastructure is shared by many customers; each customer's resources are isolated and private to them.
- **Private cloud isn't just "my own servers".** To count as cloud it still needs self-service, pooling, elasticity and metering — see [cloud computing](01-cloud-computing.md). A server room without those is just traditional on-premises IT.
- **There's also a "community cloud"** in the NIST definition: shared by a group of organisations with common needs (e.g. government agencies). AZ-900 focuses on the other four.

## Related

[Cloud computing](01-cloud-computing.md) · [Service models](02-service-models.md) · [Shared responsibility](03-shared-responsibility.md) · [CapEx vs OpEx](05-capex-vs-opex.md)