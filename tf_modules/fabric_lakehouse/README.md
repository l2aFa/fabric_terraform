# Module: `fabric_lakehouse`

Reusable child module that wraps the [`fabric_lakehouse`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/lakehouse) resource. Supports toggling **schema management** on the lakehouse, which is required for shortcut targets that should appear under a schema.

## Usage

```hcl
module "lakehouse" {
  source = "../../tf_modules/fabric_lakehouse"

  workspace_id   = module.workspace.workspace_id
  lakehouse_name = "lh_bronze"
  description    = "Bronze layer: raw data"
  schema_enabled = false
}
```

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `workspace_id` | `string` | yes | — | Fabric workspace ID where the lakehouse will be created. |
| `lakehouse_name` | `string` | yes | — | Name for the lakehouse to be created. |
| `description` | `string` | no | `"Lakehouse managed centrally by Terraform"` | Description of the lakehouse's purpose. |
| `schema_enabled` | `bool` | no | `false` | Whether to enable schema management for the lakehouse. Required when this lakehouse is going to host shortcuts that should appear under a schema (the shortcut name then becomes the schema). |

## Outputs

| Name | Description |
|------|-------------|
| `lakehouse_id` | Unique identifier of the created lakehouse. Used as input by the `fabric_shortcut` module and any other consumer that needs to target this lakehouse. |

## Notes

- The internal resource is named `this`, following the common Terraform community convention for the primary resource of a single-resource module.
- Schema enablement is wired through the `configuration` block of `fabric_lakehouse`.
