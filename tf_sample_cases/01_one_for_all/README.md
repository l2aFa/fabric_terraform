# 01 — One for all

A minimal, **monolithic** Terraform sample for Microsoft Fabric: a single workspace that hosts every lakehouse defined in the input variables. There is no access control, no warehouse and no shortcut — just the smallest possible end-to-end demo to get familiar with the moving parts.

> Use this case as your **"Hello, Fabric + Terraform" walkthrough**.

## What this case illustrates

- How a root module **composes child modules** from `tf_modules/`.
- How to use `for_each` over a `map(object)` variable to create N resources from a single block.
- The standard Terraform layout for an executable case: `providers.tf`, `variables.tf`, `main.tf`, `terraform.tfvars(.example)`.

## Resources created

| Resource | Module | Count |
|----------|--------|-------|
| `fabric_workspace` | [`fabric_workspace`](../../tf_modules/fabric_workspace) | 1 |
| `fabric_lakehouse` | [`fabric_lakehouse`](../../tf_modules/fabric_lakehouse) | one per entry in `lakehouse_list` |

![Architecture diagram for case 01](../../docs/diagrams/01_one_for_all_diagram.svg)

## Inputs at a glance

See [`variables.tf`](variables.tf) for the full schema. The non-trivial one is:

- `lakehouse_list` — a `map(object({ artifact_name, artifact_desc }))` keyed by a logical name (e.g. `bronze`, `silver`, `gold`). The map key is also used as `for_each` key, which keeps Terraform's resource addresses stable across renames of the underlying artifact.

## How to run

```bash
cd tf_sample_cases/01_one_for_all

cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your capacity_id and names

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

- The lakehouses do **not** enable schemas in this case. Schemas are exercised in [`02_distributed_ftw`](../02_distributed_ftw).
- All three lakehouses live inside the **same workspace**, which is the simplest layout but also the one that scales worst in terms of governance and access control. Case 02 shows the distributed alternative.
- This workspace will only be accessible to the **principal that runs Terraform** (typically the user signed in via `az login`, but the same applies to any Service Principal or Managed Identity used to authenticate the `fabric` provider). Case 02 shows how to grant access to additional Entra ID groups.