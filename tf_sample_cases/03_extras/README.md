# 03 — Extras

A collection of **patterns and snippets** that don't fit a single end-to-end scenario. Unlike cases 01 and 02, this folder is **not meant to be applied as-is**: it contains independent examples to copy, adapt and run on demand.

There is no `terraform.tfvars(.example)` and no `variables.tf`, since each snippet is self-contained or relies on placeholders.

## What this case illustrates

Two independent topics, both useful when integrating Terraform with an existing Fabric tenant:

1. **Adopting existing resources** with `terraform import` — see [`import_existing.tf`](import_existing.tf).
2. **Reading existing resources** with data sources — see [`retrieve_data.tf`](retrieve_data.tf).

## 1. Importing existing resources

Use case: a Fabric resource was created outside Terraform (portal, REST API, another tool) and you want Terraform to **adopt and govern it** going forward.

The snippet in [`import_existing.tf`](import_existing.tf) declares a `fabric_workspace` with placeholder values. The workflow is:

```bash
# 1. Bring the existing resource under Terraform's management
terraform import fabric_workspace.import_existing "<workspace-id>"

# 2. Inspect the actual attribute values now stored in state
terraform state show fabric_workspace.import_existing

# 3. Replace the placeholders in import_existing.tf with the real values
#    so the next terraform plan reports "no changes".
```

This pattern is also handy as a **diagnostic tool**: importing a resource is a quick way to discover the real shape of attributes that the provider documentation does not always describe in full detail (especially for nested blocks).

> 💡 Terraform 1.5+ also supports declarative `import { ... }` blocks as an alternative to the CLI command. Either approach works with this snippet.

### Caveats

- Not every Fabric resource supports `terraform import`. For example, `fabric_connection` does **not** in provider `1.9`. When import is unavailable, fall back to data sources (next section).

## 2. Reading existing resources via data sources

Use case: you want to **read** Fabric metadata without managing it — typically for chaining (feed an existing connection ID into a new resource) or for **periodic audits** (access control on connections, tenant settings drift, etc.).

[`retrieve_data.tf`](retrieve_data.tf) shows two read-only data sources:

- `data "fabric_connections"` — lists all connections visible to the caller. Useful to audit access on shared service connections.
- `data "fabric_tenant_settings"` — exposes the current tenant settings, so you can detect changes between runs.

After `terraform apply`, both data sources are queryable via the state file (`terraform state show data.fabric_connections.service_connections`, etc.) or as outputs if you wire them into one.

> ℹ️ The `fabric` provider in [`providers.tf`](providers.tf) is configured with `preview = true` because `fabric_connections` and similar data sources currently live behind the preview flag.

## How to run

Because the two snippets are independent, you will typically exercise them separately. Start by initializing the root:

```bash
cd tf_sample_cases/03_extras
terraform init
```

### Exercising the import snippet

```bash
# Bring an existing workspace under Terraform's management
terraform import fabric_workspace.import_existing "<existing-workspace-id>"

# Inspect the attributes now stored in state and copy them into import_existing.tf
terraform state show fabric_workspace.import_existing
```

### Exercising the data sources snippet

Data sources are refreshed during `plan`/`apply`. To materialize them **without touching the import snippet**, use `-target` to scope the operation to the data blocks only:

```bash
# Apply only the data sources (useful to avoid planning the placeholder workspace in import_existing.tf)
terraform apply `
  -target="data.fabric_connections.service_connections" `
  -target="data.fabric_tenant_settings.current_tenant_settings" `
  -auto-approve

# Inspect the retrieved values
terraform state show data.fabric_connections.service_connections
terraform state show data.fabric_tenant_settings.current_tenant_settings
```

You can also dump the results to disk for later processing (diffing between runs, feeding another tool, archiving an audit snapshot, …):

```powershell
# Plain-text dump of a single data source
terraform state show "data.fabric_connections.service_connections" > state_output.txt

# Full state as JSON, re-serialized with deep nesting preserved (PowerShell)
terraform show -json | ConvertFrom-Json | ConvertTo-Json -Depth 20 > state_full.json
```

> 💡 `-target` is officially described as an **exceptional tool**, not a day-to-day workflow. It fits perfectly here because the goal is to exercise a single snippet in isolation, but avoid using it as a habit in real deployments.

### Cleaning up

- If you imported a workspace you no longer want Terraform to manage, run `terraform state rm fabric_workspace.import_existing` to **abandon** the adoption without destroying the workspace itself. Prefer this over `terraform destroy` unless you really want the workspace gone.
- Data sources do not create anything, so they leave no resources behind on `destroy`. Deleting the `.terraform/`, `terraform.tfstate*`, `state_output.txt` and `state_full.json` artifacts is enough to reset the folder.
