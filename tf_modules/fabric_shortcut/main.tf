# As stated in https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/shortcut, 
# the fabric_shortcut resource is currently in preview and may be subject to change. 
# Please refer to the official documentation for the most up-to-date information on this resource.
# To access it, you must explicitly enable the preview mode in the provider level configuration.
terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "~> 1.9"
    }
  }
}

# This module does not use "this" for the resource name like the rest.
# Shortcut definition changes depending on the target, and we use onelake for our use case.
# You can check the documentation for more details about other targets:
# https://registry.terraform.io/providers/microsoft/fabric/latest/docs/resources/shortcut#schema
resource "fabric_shortcut" "onelake" {
  workspace_id = var.workspace_id
  item_id      = var.item_id
  name         = var.shortcut_name
  path         = var.path
  target = {
    onelake = {
      workspace_id = var.target_workspace_id
      item_id      = var.target_item_id
      path         = var.target_path
    }
  }
}