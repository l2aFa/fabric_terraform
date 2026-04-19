terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "~> 1.9"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }
}

provider "azuread" {}
# Enabled the preview mode for the fabric provider to access the fabric_shortcut resource, which is currently in preview.
provider "fabric" {
  preview = true
}