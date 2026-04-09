# tf_sample_cases/01_one_for_all/main.tf

module "workspace_creation" {
  # We tell Terraform where the recipe is (relative path to the current .tf file)
  source = "../../tf_modules/fabric_workspace"

  # We pass the variables defined in the module as arguments, we can use hardcoded values or variables defined in this same repo
  workspace_name = var.workspace_name
  description    = var.workspace_description
  capacity_id    = var.capacity_id
}

module "lakehouse_creation" {
  source = "../../tf_modules/fabric_lakehouse"

  for_each = var.lakehouse_list

  workspace_id   = module.workspace_creation.workspace_id
  lakehouse_name = each.value.artifact_name
  description    = each.value.artifact_desc
}

# # (Opcional) Imprimimos el ID en la terminal cuando termine
# output "id_del_nuevo_workspace" {
#   value = module.workspace_creation.workspace_id
# }