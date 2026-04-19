# Sample for adoption of an existing Fabric resource into Terraform state.
# The resource block needs at least the required attributes from the schema.
# After import, run `terraform state show` to retrieve the real attribute values
# and replace the placeholders below to avoid drift.
#
# Usage:
#   terraform import fabric_workspace.import_existing "<workspace-id>"
#   terraform state show fabric_workspace.import_existing
#
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/workspace#required
#
# NOTE: Not all resources support import. For example, fabric_connection does not
# support import in provider v1.9. Use data sources (retrieve_data.tf) instead.
resource "fabric_workspace" "import_existing" {
  display_name = "placeholder" # Replace with actual value after import
}