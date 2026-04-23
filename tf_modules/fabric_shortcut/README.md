# Module: `fabric_shortcut`

Reusable child module that wraps the [`fabric_shortcut`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/shortcut) resource for the **OneLake** target type example.

> ⚠️ `fabric_shortcut` is currently a **preview** resource in the `microsoft/fabric` provider. The root module that consumes this child module must configure the provider with `preview = true`. See the [`02_distributed_ftw`](../../tf_sample_cases/02_distributed_ftw) sample for a working setup.

## Usage

```hcl
module "shortcut" {
  source = "../../tf_modules/fabric_shortcut"

  # Source side: where the shortcut will appear
  shortcut_name = "silver"
  workspace_id  = module.workspace["gold"].workspace_id
  item_id       = module.lakehouse["gold"].lakehouse_id
  path          = "Tables"

  # Target side: the data the shortcut points to
  target_workspace_id = module.workspace["silver"].workspace_id
  target_item_id      = module.lakehouse["silver"].lakehouse_id
  target_path         = "Tables"
}
```

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `shortcut_name` | `string` | yes | — | Name for the shortcut. **In schema-enabled lakehouses this name becomes the schema** under which the shortcut appears. |
| `workspace_id` | `string` | yes | — | Fabric workspace ID where the shortcut will be created (the source side). |
| `item_id` | `string` | yes | — | ID of the item (typically a lakehouse) where the shortcut will be created. |
| `path` | `string` | no | `"Tables"` | Path inside the source item where the shortcut will be created. |
| `target_workspace_id` | `string` | yes | — | Fabric workspace ID where the **target** item is located. |
| `target_item_id` | `string` | yes | — | ID of the target item the shortcut points to. |
| `target_path` | `string` | yes | — | Path inside the target item that the shortcut exposes. |

## Outputs

This module **intentionally exposes no outputs**. Same rationale as in [`fabric_warehouse`](../fabric_warehouse): the standard module layout is a convention, not a requirement. Add an `outputs.tf` if your scenario needs to chain shortcut attributes into another resource.

## Notes

- The internal resource is named `onelake` instead of the community-standard `this` to make the OneLake target type explicit at the resource address. The `fabric_shortcut` resource supports several target types (OneLake, ADLS Gen2, S3, …) and each one has a different schema; this module only covers the OneLake case.
- The provider documentation lists the full set of target types: <https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/shortcut#schema>.
