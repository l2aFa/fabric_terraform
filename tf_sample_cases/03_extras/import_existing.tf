# Sample for adoption of an existing Fabric resource into Terraform state,
# using the declarative `import` block (Terraform 1.5+) instead of the legacy
# `terraform import` CLI command. Advantages: the intent lives in code (so it
# is versionable and reviewable), it runs through the normal plan/apply cycle
# (so `-target` is honored), and it supports `for_each` for bulk imports.
#
# See README.md for the step-by-step workflow.
#
# References:
#   - https://developer.hashicorp.com/terraform/language/import
#   - https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/workspace#required
#
# NOTE: Not all Fabric resources support import. For example, fabric_connection
# does not in provider v1.9; fall back to data sources (retrieve_data.tf).
import {
  to = fabric_workspace.import_existing
  id = "<workspace-id>" # Replace with actual workspace ID before apply
}

resource "fabric_workspace" "import_existing" {
  display_name = "placeholder" # Replace with actual value after import
}