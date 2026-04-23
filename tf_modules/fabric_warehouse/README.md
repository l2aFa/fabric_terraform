# Module: `fabric_warehouse`

Reusable child module that wraps the [`fabric_warehouse`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/warehouse) resource.

## Usage

```hcl
module "warehouse" {
  source = "../../tf_modules/fabric_warehouse"

  workspace_id   = module.workspace["gold"].workspace_id
  warehouse_name = "wh_gold"
  description    = "Gold layer: dimensional models for Power BI"
}
```

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `workspace_id` | `string` | yes | — | Fabric workspace ID where the warehouse will be created. |
| `warehouse_name` | `string` | yes | — | Name for the warehouse to be created. |
| `description` | `string` | no | `"Warehouse managed centrally by Terraform"` | Description of the warehouse's purpose. |

## Outputs

This module **intentionally exposes no outputs**. It is kept this way to illustrate that the standard module layout (`main.tf` / `variables.tf` / `outputs.tf`) is a convention, not a requirement: when no caller needs the resource's attributes, an `outputs.tf` is simply unnecessary. Add one if your scenario needs to chain the warehouse ID into another resource.

## Notes

- The internal resource is named `this`, following the common Terraform community convention for the primary resource of a single-resource module.
