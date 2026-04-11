# tf_modules/fabric_warehouse/variables.tf

variable "warehouse_name" {
  type        = string
  description = "Name for the warehouse to be created"
}

variable "description" {
  type        = string
  description = "Description of the warehouse's purpose"
  default     = "Warehouse managed centrally by Terraform"
}

variable "workspace_id" {
  type        = string
  description = "Fabric workspace ID where the warehouse will be created"
}