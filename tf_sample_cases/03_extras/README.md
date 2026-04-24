# 03 — Extras

A collection of **patterns and snippets** that don't fit a single end-to-end scenario. Unlike cases 01 and 02, this folder is **not meant to be applied as-is**: it contains independent examples to copy, adapt and run on demand.

There is no `terraform.tfvars(.example)` and no `variables.tf`, since each snippet is self-contained or relies on placeholders.

## What this case illustrates

Two independent topics, both useful when integrating Terraform with an existing Fabric tenant:

1. **Adopting existing resources** — see [`import_existing.tf`](import_existing.tf).
2. **Reading existing resources** — see [`retrieve_data.tf`](retrieve_data.tf).

## 1. Importing existing resources

Use case: a Fabric resource was created outside Terraform (portal, REST API, another tool) and you want Terraform to **adopt and govern it** going forward.

The snippet in [`import_existing.tf`](import_existing.tf) uses the **declarative `import` block** introduced in Terraform 1.5, which is the approach recommended over the legacy `terraform import` CLI command:

- The import intent lives in code, so it is **versionable and reviewable** in a PR.
- It is executed as part of the normal `plan`/`apply` cycle, which means **`-target` is honored** (useful here to avoid refreshing the data sources in [`retrieve_data.tf`](retrieve_data.tf)).
- It supports `for_each` for **bulk imports**.

The block has two pieces: an `import { ... }` that tells Terraform "bind this ID to that address", and a regular `resource` block with placeholder attributes that will be reconciled on the first apply. Workflow:

```bash
# 1. Edit import_existing.tf and replace <workspace-id> with the real ID.

# 2. Plan and apply, scoped to the workspace only (skips the data sources
#    in retrieve_data.tf, which would otherwise be refreshed).
terraform plan  -target="fabric_workspace.import_existing"
terraform apply -target="fabric_workspace.import_existing"

# 3. Inspect the attributes now stored in state and copy them into
#    import_existing.tf, so the next plan reports "no changes".
terraform state show fabric_workspace.import_existing

# 4. (Optional) remove the import block. It becomes a no-op after the first
#    successful apply, but dropping it keeps the configuration clean.
```

This pattern is also handy as a **diagnostic tool**: importing a resource is a quick way to discover the real shape of attributes that the provider documentation does not always describe in full detail (especially for nested blocks).

> 💡 The legacy imperative form `terraform import <address> <id>` still works, but it mutates the state outside the code, does not accept `-target`, and forces a full refresh of every data source in the configuration (which is precisely what would fail here against the `fabric_connections` data source — see the caveat in section 2).

### Caveats

- Not every Fabric resource supports import. For example, `fabric_connection` does **not** in provider `1.9`. When import is unavailable, fall back to data sources (next section).

## 2. Reading existing resources via data sources

Use case: you want to **read** Fabric metadata without managing it — typically for chaining (feed an existing connection ID into a new resource) or for **periodic audits** (access control on connections, tenant settings drift, etc.).

[`retrieve_data.tf`](retrieve_data.tf) shows three read-only data sources:

- `data "fabric_connections"` — lists all connections visible to the caller. Useful to audit access on shared service connections.
- `data "fabric_connection"` — retrieves a single connection by ID. Included as a narrower alternative when you already know the ID you care about, and as a workaround for the `fabric_connections` limitation described below.
- `data "fabric_tenant_settings"` — exposes the current tenant settings, so you can detect changes between runs.

After `terraform apply`, both data sources are queryable via the state file (`terraform state show data.fabric_connections.service_connections`, etc.) or as outputs if you wire them into one.

> ℹ️ The `fabric` provider in [`providers.tf`](providers.tf) is configured with `preview = true` because `fabric_connections` and similar data sources currently live behind the preview flag.

> ⚠️ **Known limitation on `fabric_connections` (observed on provider `1.9.1`).** The data source only decodes connections whose `connectivity_type` is `ShareableCloud` or `VirtualNetworkGateway`. If the tenant contains even a single connection of any other type (`PersonalCloud`, `OnPremisesGateway`, `OnPremisesGatewayPersonal`, `Automatic`, …), the read fails with `unexpected connectivity type: unsupported connection classification type` and no filter argument is available to skip it. Workarounds: query a specific connection by ID with the singular [`fabric_connection`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connection) data source, or comment out the `fabric_connections` block until the provider covers the remaining connectivity types.

## How to run

Because the two snippets are independent, you will typically exercise them separately. Start by initializing the root:

```bash
cd tf_sample_cases/03_extras
terraform init
```

### Exercising the import snippet

```bash
# Edit import_existing.tf and set the real workspace ID in the `import` block,
# then apply scoped to the workspace resource.
terraform plan  -target="fabric_workspace.import_existing"
terraform apply -target="fabric_workspace.import_existing"

# Inspect the attributes now stored in state and copy them into import_existing.tf
terraform state show fabric_workspace.import_existing
```

> 💡 Scoping the apply with `-target` is what lets you exercise the import without refreshing the data sources in `retrieve_data.tf`. Terraform only evaluates nodes reachable from the targeted address, so unrelated data sources are pruned from the graph.

### Exercising the data sources snippet

Data sources are refreshed during `plan`/`apply`. To materialize them **without touching the import snippet**, use `-target` to scope the operation to the data blocks only. The example below uses `fabric_tenant_settings`; the same pattern applies to any other data source in [`retrieve_data.tf`](retrieve_data.tf) — just swap the address (and fill in any required arguments, such as the connection ID on `fabric_connection`, before applying).

```bash
terraform apply -target="data.fabric_tenant_settings.current_tenant_settings" -auto-approve

# Inspect the retrieved values
terraform state show data.fabric_tenant_settings.current_tenant_settings
```

You can also dump the results to disk for later processing (diffing between runs, feeding another tool, archiving an audit snapshot, …):

```powershell
# Plain-text dump of a single data source
terraform state show "data.fabric_tenant_settings.current_tenant_settings" > state_output.txt

# Full state as JSON, re-serialized with deep nesting preserved (PowerShell)
terraform show -json | ConvertFrom-Json | ConvertTo-Json -Depth 20 > state_full.json
```

> 💡 `-target` is officially described as an **exceptional tool**, not a day-to-day workflow. It fits perfectly here because the goal is to exercise a single snippet in isolation, but avoid using it as a habit in real deployments.

### Cleaning up

- If you imported a workspace you no longer want Terraform to manage, run `terraform state rm fabric_workspace.import_existing` to **abandon** the adoption without destroying the workspace itself. Prefer this over `terraform destroy` unless you really want the workspace gone.
- Data sources do not create anything, so they leave no resources behind on `destroy`. Deleting the `.terraform/`, `terraform.tfstate*`, `state_output.txt` and `state_full.json` artifacts is enough to reset the folder.
