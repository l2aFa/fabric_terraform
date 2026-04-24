# Sample for adoption of an existing Fabric resource into Terraform state,
# using the declarative `import` block (Terraform 1.5+) instead of the legacy
# `terraform import` CLI command.
#
# The recommended workflow pairs this `import` block with
# `terraform plan -generate-config-out=...` so the `resource` block is derived
# from the live resource rather than hand-written with placeholders. See
# README.md for the step-by-step instructions.
#
# IMPORTANT: do NOT add a `resource "fabric_workspace" "import_existing" { ... }`
# block here before running `-generate-config-out` — it only emits configuration
# for resources that are not already declared in code.
#
# References:
#   - https://developer.hashicorp.com/terraform/language/import
#   - https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/workspace#required

# See README.md for the full workflow (edit ID → generate config → curate → apply).
import {
  to = fabric_workspace.import_existing
  id = "<workspace-id>" # Replace with the real workspace ID before running plan
}