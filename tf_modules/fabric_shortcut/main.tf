# Example of using the fabric_shortcut resource

terraform {
    required_version = ">= 1.8, < 2.0"
    required_providers {
        fabric = {
            source  = "microsoft/fabric"
            version = "1.9.1"
        }
    }
}

provider "fabric" {
  preview = true
}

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