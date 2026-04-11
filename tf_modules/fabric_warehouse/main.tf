# tf_modules/fabric_warehouse/main.tf

terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "1.9.1"
    }
  }
}

resource "fabric_warehouse" "this" {
  workspace_id = var.workspace_id
  display_name = var.warehouse_name
  description  = var.description
}