# Sample for retrieval of existing resources in read-only mode through data blocks.
# This can be queried later from the .tfstate file.
#
# Service connections
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connections
#
# ⚠️ Known limitation on provider 1.9.1: this data source fails with
# "unsupported connection classification type" if the tenant contains any
# connection whose `connectivity_type` is not `ShareableCloud` or
# `VirtualNetworkGateway`. See README.md for workarounds.
data "fabric_connections" "service_connections" {}

# Single service connection (workaround for the limitation above: querying by ID
# bypasses the failing list decoder).
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connection
data "fabric_connection" "single_service_connection" {
  id = "<connection-id>" # Replace with the ID of the connection to inspect
}

# Tenant settings
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/tenant_settings
data "fabric_tenant_settings" "current_tenant_settings" {}