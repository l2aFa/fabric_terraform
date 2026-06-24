# Sample for retrieval of existing resources in read-only mode through data blocks.
# This can be queried later from the .tfstate file.
#
# Service connections
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connections
#
# ⚠️ Known limitation on provider 1.11.0: this data source fails with
# "unsupported connection classification type" if the tenant contains any
# connection whose `connectivity_type` is not `ShareableCloud` or
# `VirtualNetworkGateway`. See README.md for workarounds.
data "fabric_connections" "service_connections" {}

# Single service connection (workaround for the limitation above: querying by ID
# bypasses the failing list decoder).
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connection
#
# NOTE: the placeholder below is the all-zero UUID, used only to satisfy the
# provider's UUID-format validator at config-parse time (which runs before
# `-target` prunes the graph). Replace it with the real connection ID before
# materializing this data source.
data "fabric_connection" "single_service_connection" {
  id = "00000000-0000-0000-0000-000000000000" # Replace with the ID of the connection to inspect
}
# Tenant settings
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/tenant_settings
data "fabric_tenant_settings" "current_tenant_settings" {}

# Lakehouse configuration
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/lakehouse
data "fabric_lakehouse" "get_existing_lakehouse_by_id" {
  id           = "00000000-0000-0000-0000-000000000000" # Replace with the ID of the lakehouse to inspect
  workspace_id = "00000000-0000-0000-0000-000000000000" # Replace with the ID of the workspace containing the lakehouse
}

# Data access roles
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/onelake_data_access_securities
data "fabric_onelake_data_access_securities" "lakehouse_data_access_roles" {
  workspace_id = "00000000-0000-0000-0000-000000000000" # Replace with the ID of the workspace containing the lakehouse
  item_id      = "00000000-0000-0000-0000-000000000000" # Replace with the ID of the lakehouse to inspect
}
