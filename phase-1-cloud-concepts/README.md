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