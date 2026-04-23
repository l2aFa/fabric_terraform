# Module: `fabric_workspace`

Reusable child module that wraps the [`fabric_workspace`](https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/workspace) resource with a small, opinionated interface.

## Usage

```hcl
module "workspace" {
  source = "../../tf_modules/fabric_workspace"

  workspace_name = "my-terraform-workspace"
  description    = "Workspace managed by Terraform"
  capacity_id    = var.capacity_id
}
```

## Inputs

| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| `workspace_name` | `string` | yes | — | Name for the workspace to be created. |
| `description` | `string` | no | `"Workspace managed centrally by Terraform"` | Description of the workspace's purpose. |
| `capacity_id` | `string` | no | `null` | Fabric capacity ID to assign the workspace to. When `null`, the workspace falls back to the tenant's default capacity. |

## Outputs

| Name | Description |
|------|-------------|
| `workspace_id` | Unique identifier of the created workspace. Use it as input for any other module that needs to target this workspace (lakehouses, warehouses, shortcuts, role assignments, …). |

## Notes

- The internal resource is named `this`, following the common Terraform community convention for the primary resource of a single-resource module.
- The module declares `required_providers` with `microsoft/fabric ~> 1.9` but does **not** instantiate a `provider` block — provider configuration is the root module's responsibility.
