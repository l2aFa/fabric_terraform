# tf_modules/fabric_lakehouse/main.tf

terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "1.9.1"
    }
  }
}

resource "fabric_lakehouse" "this" {
  workspace_id = var.workspace_id
  display_name = var.lakehouse_name
  description  = var.description

  configuration = {
    enable_schemas = var.schema_enabled
  }
}