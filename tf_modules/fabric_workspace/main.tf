# tf_modules/fabric_workspace/main.tf

terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "1.9.1"
    }
  }
}

resource "fabric_workspace" "this" {
  display_name = var.workspace_name
  description  = var.description
  capacity_id  = var.capacity_id
}