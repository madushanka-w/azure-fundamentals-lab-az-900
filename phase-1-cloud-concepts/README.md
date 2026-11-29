## Step 1 — Naming + tagging standard

> Defined one naming pattern and five required tags for the whole lab, plus a shared script that applies them and a checker that audits them.

Full standard: [docs/naming-and-tagging.md](../docs/naming-and-tagging.md)

| Item | Value |
|---|---|
| Name pattern | `<type>-<workload>[-<nn>]`, lowercase, CAF abbreviations |
| Global names | + 4-hex `LAB_SUFFIX`; storage `stlab<suffix>` |
| Required tags | `project=az900-lab`, `phase=phase-N`, `env=lab`, `owner=madushanka`, `managedBy=portal\|cli\|bicep\|terraform` |
| Shared script | `scripts/lab-standards.sh` (`lab_tags`) |
| Checker | `phase-1-cloud-concepts/scripts/check-tags.sh` |

**Verify:** test resource groups created in Portal (`managedBy=portal`) and CLI (`managedBy=cli`); checker flagged an untagged group and a bare `phase=1`, then passed after `az tag update --operation Merge`; all test groups deleted.

**Gotchas:** tags aren't inherited; `--tags` on `update` replaces all tags; tag values are case-sensitive; cost data shows tags only after they're applied.


## Step 2 — Management group hierarchy

> Created `mg-lab` under the Tenant Root Group and moved the subscription into it, so Policy and RBAC assigned once at `mg-lab` (Phases 5–6) are inherited by everything below.

```mermaid
flowchart TD
  T["Tenant Root Group<br/>ID = tenant ID"] --> MG["mg-lab<br/>display name: Lab"]
  MG --> SUB["Azure subscription 1"]
  SUB --> RG["Resource groups"]
  RG --> R["Resources"]
  MG -. "Policy + RBAC inherited downward" .-> R
```

| Setting | Value | Why |
|---|---|---|
| Management group ID | `mg-lab` | Permanent, unique in the tenant; used by the CLI and in scope paths |
| Display name | `Lab` | Shown in the Portal; can be renamed |
| Parent | Tenant Root Group | One level below the root keeps the lab simple |
| Child | Azure subscription 1 | A subscription has exactly one parent |
| Lifetime | Permanent | Free, holds no resources; not part of session teardown |
| Script | `phase-1-cloud-concepts/scripts/create-management-group.sh` | Idempotent: creates if missing, moves the subscription, prints the result |

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/create-management-group.sh     # second run prints [skip]
az account management-group list -o table
az account management-group entities list -o table
```

Portal → Management groups shows Tenant Root Group → Lab → Azure subscription 1.

**Gotchas**
- The first management group in a tenant can take up to 15 minutes to appear while the hierarchy is set up.
- The ID can't be changed after creation; only the display name can.
- A management group must be empty (no subscriptions or child groups) before it can be deleted.
- The Tenant Root Group can't be moved or deleted.
- Up to 6 levels of management groups below the root.
- Inheritance only flows downward: an assignment on `mg-lab` reaches the subscription, its resource groups and resources.


## Step 3 — Resource groups + teardown

> Four tagged resource groups, one per layer, created by an idempotent script and removed by a shared teardown script that finds everything tagged `project=az900-lab`.

```mermaid
flowchart TD
  MG["mg-lab"] --> SUB["Azure subscription 1"]
  SUB --> N["rg-network<br/>Phase 2"]
  SUB --> C["rg-compute<br/>Phase 3"]
  SUB --> D["rg-data<br/>Phase 4"]
  SUB --> M["rg-mgmt<br/>Phases 5–6"]
```

| Setting | Value | Why |
|---|---|---|
| Groups | `rg-network`, `rg-compute`, `rg-data`, `rg-mgmt` | Grouped by layer and shared lifecycle; each later phase fills one |
| Region | `southeastasia` | Where the group's metadata is stored |
| Tags | `lab_tags <phase-N> cli` (5 required tags) | Tags are not inherited — groups and resources are each tagged |
| Create | `phase-1-cloud-concepts/scripts/create-resource-groups.sh [phase-N]` | Idempotent; skips existing groups instead of overwriting their tags |
| Teardown | `scripts/teardown.sh [--yes]` | Deletes every group tagged `project=az900-lab`; asks first; leaves `mg-lab` |
| Lifetime | Per session | Deleted at the end of every session; recreated in one command |

**Verify**

```bash
bash phase-1-cloud-concepts/scripts/create-resource-groups.sh    # 4 × [create], then 4 × [skip] on re-run
bash phase-1-cloud-concepts/scripts/check-tags.sh                # [OK]
bash scripts/teardown.sh                                         # n = cancelled, y = deleted
bash scripts/teardown.sh                                         # [OK] Nothing to delete
```

**Gotchas**
- Deleting a resource group deletes everything inside it — no undo.
- `az group create` on an existing group replaces its tags; the script checks `az group exists` first.
- Tags are not inherited from the group to its resources.
- A group's region is only where its metadata lives; its resources can be in other regions.
- Teardown only finds groups tagged `project=az900-lab`; Azure-created groups like `NetworkWatcherRG` stay (free).