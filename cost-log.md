# Cost log

> One row per session. Teardown = all lab resource groups deleted.
> Free credit ($200, 30 days) ended mid-Dec 2026; now Pay-As-You-Go. Actual spend: Cost Management → Cost analysis.


| Date | Phase | Session | Resources created | Est. cost (USD) | Credit left | Teardown |
|---|---|---|---|---|---|---|
| 2026-11-16 | 0 | Budget alert | none | 0.00 | 200.00 | n/a |
| 2026-11-18 | 0 | Phase 0 complete (CLI, providers, tooling) | none | 0.00 | 200.00 | ✅ nothing to delete |
| 2026-12-15 | 1 | Phase 1 complete (mg-lab, RGs, regions, pricing, SLA, images) | mg-lab (permanent, free), test RGs | 0.00 | n/a (PAYG) | ✅ nothing to delete |
| 2026-12-21 | 2 | Step 0–1: region switch, hub-spoke VNets | rg-network, 3 VNets, 5 subnets | 0.00 | n/a (PAYG) | ✅ nothing to delete (NetworkWatcherRG kept, free) |
| 2026-12-23 | 2 | Step 2: VNet peering + overlap and Disconnected tests | 3 VNets, 4 peering halves, vnet-overlap-test | 0.00 | n/a (PAYG) | ✅ nothing to delete |