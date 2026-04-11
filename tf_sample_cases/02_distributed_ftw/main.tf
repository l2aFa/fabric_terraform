# tf_sample_cases/02_distributed_ftw/main.tf

module "warehouse_creation" {
  source = "../../tf_modules/fabric_warehouse"

  workspace_id   = module.workspace_creation["gold"].workspace_id
  warehouse_name = var.warehouse_name
  description    = var.warehouse_desc
}

module "workspace_creation" {
  # We tell Terraform where the recipe is (relative path to the current .tf file)
  source = "../../tf_modules/fabric_workspace"

  for_each = var.workspace_list

  workspace_name = each.value.workspace_name
  description    = each.value.workspace_desc
  capacity_id    = var.capacity_id
}

module "shorcut_creation" {
  source = "../../tf_modules/fabric_shortcut"

  # Shortcut name will act as the schema for the shorcut
  shortcut_name = var.shortcut_name
  workspace_id  = module.workspace_creation[var.shortcut_workspace].workspace_id
  item_id       = module.lakehouse_creation[var.shortcut_workspace].lakehouse_id
  path          = var.shortcut_path

  target_workspace_id = module.workspace_creation[var.shortcut_target_workspace].workspace_id
  target_item_id = module.lakehouse_creation[var.shortcut_target_workspace].lakehouse_id
  target_path    = var.shortcut_target_path
}

module "lakehouse_creation" {
  source = "../../tf_modules/fabric_lakehouse"

  for_each = var.lakehouse_list

  workspace_id    = module.workspace_creation[each.key].workspace_id
  lakehouse_name  = each.value.artifact_name
  description     = each.value.artifact_desc
  schema_enabled  = each.value.schema_enabled
}