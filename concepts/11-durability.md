# Durability

> The guarantee that data, once saved, stays saved and correct — it isn't lost even if disks, servers or whole datacenters fail.

## Why it matters

An app that's down for an hour is a bad day; data that's gone forever can end a business (orders, customer records, photos). [Availability](07-high-availability.md) is about *being reachable right now*; durability is about *never losing the data*, even if you can't reach it for a while.

## How Azure makes data durable: copies

![Where Azure Storage keeps its copies: LRS, ZRS, GRS, GZRS](images/durability.svg)

Every storage account keeps **at least 3 copies** of your data. The redundancy option decides **how far apart** they are:

| Option | Copies | Survives | Durability per year* |
|---|---|---|---|
| **LRS** — locally redundant | 3 in one datacenter | A disk or server failure | 11 nines (99.999999999%) |
| **ZRS** — zone redundant | 3, one in each availability zone | A whole datacenter failure | 12 nines |
| **GRS** — geo redundant | LRS + 3 more in the paired region | A whole region failure | 16 nines |
| **GZRS** — geo-zone redundant | ZRS + 3 more in the paired region | Datacenter *and* region failure | 16 nines |

\* Microsoft's documented design figures for Azure Storage. Add **RA-** (RA-GRS, RA-GZRS) to be able to *read* the secondary copy while the primary region is down.

**What 11 nines means in practice:** if you store 10,000 files, you'd expect to lose one every ~10 million years.

**Async to the second region:** the copy to the paired region happens a few seconds or minutes *after* the write — so if the primary region is lost, the very latest changes may not have arrived yet.

## Copies aren't the whole story

![Copies protect against hardware failure, not against deletes](images/durability-protects.svg)

| Threat | Protected by |
|---|---|
| Disk, server, datacenter, region fails | Redundancy: LRS / ZRS / GRS / GZRS |
| File deleted by mistake | **Soft delete** — deleted blobs kept for N days, restorable |
| File overwritten with bad content | **Versioning** — earlier versions kept automatically |
| Ransomware, bad script deletes everything | **Azure Backup** / immutable storage, kept separately |
| Someone deletes the whole storage account | **Resource lock** (Phase 6) |

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Zones and region pairs | Step 4: `explore-regions.sh` — Southeast Asia: 3 zones, paired with East Asia (that's where GRS copies go) |
| Redundancy options | Phase 4: storage account — choose LRS vs ZRS vs GRS and compare prices |
| Soft delete, versioning | Phase 4: Blob storage settings |
| Delete protection | Phase 6: resource locks |
| Durability vs cost | Step 5 idea: more copies further apart = higher price per GB |

## Common confusions

- **Durability ≠ availability.** With GRS but no RA-, if Southeast Asia goes down your data is *safe* (durable) in East Asia but you can't *read* it (not available) until Microsoft fails over or you start a failover.
- **Redundancy ≠ backup.** Redundancy copies every change instantly, including deletes and corruption. A backup is a separate copy *from earlier* that you can go back to.
- **Durability ≠ fault tolerance.** [Fault tolerance](10-fault-tolerance.md) keeps the *service* running; durability keeps the *data*. Storage needs both.
- **More copies cost more.** GZRS costs noticeably more than LRS. LRS is fine for lab data or data you can recreate; production data usually wants ZRS or GZRS.

## Related

[Fault tolerance](10-fault-tolerance.md) · [High availability](07-high-availability.md) · [BCP & DR](12-bcp-dr.md)