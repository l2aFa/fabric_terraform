# COMPUTED VALUES
locals {
  # Flattened list of group assignments for workspace access control role assignments.
  # Each assignment includes the layer, group object ID, and role.
  group_assignments = flatten([
    for layer, configs in var.workspace_access_control : [
      for config in configs : {
        layer    = layer
        group_id = data.azuread_group.groups[config.group_name].object_id
        role     = config.role
      }
    ]
  ])
}

# DEPENDENCIES
data "azuread_group" "groups" {
  for_each     = toset(distinct([for g in flatten(values(var.workspace_access_control)) : g.group_name]))
  display_name = each.value
}

# MODULES
module "warehouse" {
  source = "../../tf_modules/fabric_warehouse"

  workspace_id   = module.workspace[var.warehouse_workspace].workspace_id
  warehouse_name = var.warehouse_name
  description    = var.warehouse_desc
}

module "workspace" {
  source = "../../tf_modules/fabric_workspace"

  for_each = var.workspace_list

  workspace_name = each.value.workspace_name
  description    = each.value.workspace_desc
  capacity_id    = var.capacity_id
}

module "shortcut" {
  source = "../../tf_modules/fabric_shortcut"

  # Shortcut name will act as the schema for the shortcut
  shortcut_name = var.shortcut_name
  workspace_id  = module.workspace[var.shortcut_workspace].workspace_id
  item_id       = module.lakehouse[var.shortcut_item].lakehouse_id
  path          = var.shortcut_path

  target_workspace_id = module.workspace[var.shortcut_target_workspace].workspace_id
  target_item_id      = module.lakehouse[var.shortcut_target_item].lakehouse_id
  target_path         = var.shortcut_target_path
}

module "lakehouse" {
  source = "../../tf_modules/fabric_lakehouse"

  for_each = var.lakehouse_list

  workspace_id   = module.workspace[each.key].workspace_id
  lakehouse_name = each.value.artifact_name
  description    = each.value.artifact_desc
  schema_enabled = each.value.schema_enabled
}

# RESOURCES
# Hardcoding values for demonstration purposes, but this could be parameterized as needed.
resource "fabric_spark_custom_pool" "terraform_spark_pool" {
  workspace_id = module.workspace[var.spark_pool_workspace].workspace_id
  name         = "Terraform Spark Pool"
  node_family  = "MemoryOptimized"
  node_size    = "Small"
  type         = "Workspace"

  auto_scale = {
    enabled        = true
    min_node_count = 1
    max_node_count = 3
  }

  dynamic_executor_allocation = {
    enabled       = true
    min_executors = 1
    max_executors = 2
  }
}

resource "fabric_workspace_role_assignment" "group_access" {
  for_each = { for a in local.group_assignments : "${a.layer}-${a.group_id}" => a }

  workspace_id = module.workspace[each.value.layer].workspace_id
  principal = {
    id   = each.value.group_id
    type = "Group"
  }
  role = each.value.role
}