# Sample for retrieval of existing resources in read-only mode through data blocks.
# This can be queried later from the .tfstate file.
#
# Service connections 
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/connections
data "fabric_connections" "service_connections" {}

# Tenant settings
# Reference: https://registry.terraform.io/providers/microsoft/fabric/latest/docs/data-sources/tenant_settings
data "fabric_tenant_settings" "current_tenant_settings" {}