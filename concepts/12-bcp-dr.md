# Business continuity and disaster recovery (BCP / DR)

> **Business continuity (BCP)** is the plan to keep the business running during a disruption. **Disaster recovery (DR)** is the technical part of it: how IT systems and data are brought back after a major failure.

## Why it matters

[Fault tolerance](10-fault-tolerance.md) handles everyday failures automatically. But some events are bigger: a whole region goes down, a bad script deletes a database, ransomware encrypts everything. For those you need a plan *made in advance*: what to restore, where, in what order, and how long it may take. Without one, a disaster turns into days of guessing.

## The two numbers that drive everything

![RPO and RTO on a timeline](images/bcp-dr-rto-rpo.svg)

| | Question it answers | Measured | Example target |
|---|---|---|---|
| **RPO** — Recovery Point Objective | How much **data** can we afford to lose? | Backwards from the disaster to the last good copy | "At most 1 hour of orders" |
| **RTO** — Recovery Time Objective | How long can we be **down**? | Forwards from the disaster until service is back | "Back within 4 hours" |

**Worked example:** backups every 24 h, a restore takes 4 h. If disaster strikes at 23:00 and the last backup ran at 00:00, you lose 23 hours of changes (RPO up to 24 h) and you're down about 4 hours (RTO ≈ 4 h). To shrink RPO, copy more often (or replicate continuously); to shrink RTO, keep more already running in the second region.

The business sets the targets (how much loss and downtime it can survive); IT picks the strategy that meets them at the lowest cost.

## Four DR strategies

![Four DR strategies from backup and restore to active-active](images/bcp-dr-strategies.svg)

| Strategy | Running in the second region | RTO | Cost | Azure example |
|---|---|---|---|---|
| **Backup & restore** | Only backups | Hours – days | $ | Azure Backup with geo-redundant vault; GRS storage |
| **Cold standby** | Templates/scripts ready, VMs off or not created | Hours | $$ | Bicep / CLI scripts redeploy into East Asia |
| **Warm standby** | Data replicated, small VMs running | Minutes | $$$ | **Azure Site Recovery** replicating VMs; SQL geo-replication |
| **Active-active** | Full copy serving users all the time | Seconds | $$$$ | Two regions behind **Traffic Manager** / Front Door |

## The Azure tools

| Tool | Role in DR |
|---|---|
| **Azure Backup** | Scheduled backups of VMs, files, databases — mainly sets the **RPO** |
| **Azure Site Recovery (ASR)** | Replicates VMs to another region and runs the failover — lowers **RTO** |
| **Region pairs** | Microsoft's planned DR partner region (Southeast Asia ↔ East Asia), updated one at a time |
| **GRS / GZRS storage** | Data already copied to the paired region ([durability](11-durability.md)) |
| **Traffic Manager / Front Door** | Sends users to whichever region is healthy |
| **IaC (Bicep, CLI scripts)** | Rebuild the environment anywhere, quickly and identically |

## A DR plan isn't done until it's tested

A plan written once and never tried usually fails on the day. Good practice: run **DR drills** (ASR has a *test failover* that doesn't affect production), write a step-by-step runbook, and check that backups actually restore.

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Paired region = the DR target | Step 4: `explore-regions.sh` — Southeast Asia pairs with East Asia |
| Copies in the second region | Phase 4: GRS / GZRS storage |
| Rebuild from scripts (cold standby) | Every phase: CLI scripts recreate everything after `teardown.sh` — my own "DR drill" every session |
| Routing between regions | Phase 2: Traffic Manager |
| One-command deploy + destroy | Phase 7: IaC |

## Common confusions

- **RPO vs RTO.** RPO = **P**oint in time you go back to (data). RTO = **T**ime until you're back (downtime).
- **DR vs fault tolerance.** Fault tolerance is automatic and invisible; DR is for big events, usually with some downtime and some data loss.
- **DR vs backup.** A backup is one ingredient. DR is the whole plan: where to restore, in what order, who does it, how it's tested.
- **BCP is bigger than IT.** It also covers people, offices, suppliers and communication — DR is the IT chapter of it.
- **Region pair ≠ automatic DR.** Pairing tells you where Microsoft's copies (GRS) and staggered updates go; *your* VMs and apps still need their own DR setup.

## Related

[Fault tolerance](10-fault-tolerance.md) · [Durability](11-durability.md) · [High availability](07-high-availability.md) · [Evolution of compute](13-evolution-of-compute.md)