module "workspace" {
  source = "../../tf_modules/fabric_workspace"

  workspace_name = var.workspace_name
  description    = var.workspace_description
  capacity_id    = var.capacity_id
}

module "lakehouse" {
  source = "../../tf_modules/fabric_lakehouse"

  for_each = var.lakehouse_list

  workspace_id   = module.workspace.workspace_id
  lakehouse_name = each.value.artifact_name
  description    = each.value.artifact_desc
}