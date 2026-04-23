# 02 — Distributed FTW

A **distributed medallion** Terraform sample for Microsoft Fabric: one workspace per layer (bronze / silver / gold), one lakehouse per layer, plus extras that show how to combine providers, manage access control and wire artifacts together with shortcuts.

> Use this case to learn the **idiomatic Terraform patterns** you will likely need in any non-trivial Fabric project.

## What this case illustrates

- A **distributed** medallion layout where each layer lives in its own workspace.
- **Workspace role assignments** driven by Entra ID groups, combining the `microsoft/fabric` and `hashicorp/azuread` providers.
- A **OneLake shortcut** that exposes silver data inside the gold workspace, including the schema-enabled lakehouse behavior. The gold lakehouse acts as a **bridge**: the shortcut surfaces silver tables under a schema, and the lakehouse's **SQL analytics endpoint** makes them queryable from the gold warehouse via cross-item SQL queries — without physically copying the data.
- A `fabric_warehouse` deployed only on the gold layer (illustrating per-layer specialization).
- A `fabric_spark_custom_pool` resource (intentionally hardcoded for didactic clarity).
- **Defensive inputs**: cross-variable consistency enforced with [`check` blocks](validations.tf) and computed lookups isolated in [`locals.tf`](locals.tf).
- File splitting beyond the basic layout: `locals.tf` and `validations.tf` separated from `main.tf` for readability.

## Resources created

| Resource | Module / type | Count |
|----------|---------------|-------|
| `fabric_workspace` | [`fabric_workspace`](../../tf_modules/fabric_workspace) | one per entry in `workspace_list` |
| `fabric_lakehouse` | [`fabric_lakehouse`](../../tf_modules/fabric_lakehouse) | one per entry in `lakehouse_list` |
| `fabric_warehouse` | [`fabric_warehouse`](../../tf_modules/fabric_warehouse) | 1 (on `warehouse_workspace`) |
| `fabric_shortcut` | [`fabric_shortcut`](../../tf_modules/fabric_shortcut) | 1 (silver → gold) |
| `fabric_spark_custom_pool` | inline resource | 1 (on `spark_pool_workspace`) |
| `fabric_workspace_role_assignment` | inline resource | one per `(layer, group)` pair |
| `azuread_group` (data) | data source | one per distinct group name |

![Architecture diagram for case 02](../../docs/diagrams/02_distributed_ftw_diagram.svg)

## Inputs at a glance

See [`variables.tf`](variables.tf) for the full schema. Notable inputs:

- `workspace_list` — map keyed by a layer name (`bronze`, `silver`, `gold`). All other variables that target a workspace (warehouse, shortcut, spark pool, access control) reference these keys.
- `lakehouse_list` — same key space as `workspace_list`. Each lakehouse is created in the workspace whose key matches.
- `workspace_access_control` — `map(list(object({ group_name, role })))` keyed by layer. Group names are resolved against Entra ID via `data "azuread_group"`.
- `shortcut_*` — define a OneLake shortcut whose **source** is the `gold` workspace's lakehouse and whose **target** is the `silver` workspace's lakehouse. Because the gold lakehouse has schemas enabled, the `shortcut_name` becomes the **schema** under which the shortcut appears.

Cross-variable consistency (e.g. `warehouse_workspace` must be a key of `workspace_list`) is enforced by [`validations.tf`](validations.tf) using `check` blocks. A misconfigured `tfvars` will produce a clear error during `terraform plan` instead of failing later in `apply`.

## How to run

```bash
cd tf_sample_cases/02_distributed_ftw

cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: capacity_id, group names, etc.

terraform init

# (Optional) format and validate before planning
terraform fmt -recursive      # run from the repo root to cover modules and cases
terraform validate            # requires terraform init in the current case

terraform plan
terraform apply

# clean up when finished
terraform destroy
```

## Things worth noticing

- The `fabric` provider is configured with `preview = true` in [`providers.tf`](providers.tf) because `fabric_shortcut` is currently a preview resource.
- The `azuread` provider is declared explicitly in `required_providers`. Authentication piggybacks on the same Azure CLI context used by the `fabric` provider.
- The role assignment block uses a flattened list with a composite key (`"${layer}-${group_id}"`) so that every `(layer, group)` pair becomes a stable Terraform address.
- The Spark pool's sizing is **hardcoded** on purpose to keep the variables surface manageable. In a real project you would parameterize it.
- Each workspace is accessible to the **principal that runs Terraform** (typically the user signed in via `az login`, but the same applies to any Service Principal or Managed Identity used to authenticate the `fabric` provider) **and** to every Entra ID group listed in `workspace_access_control` for that layer, with the role declared there.
